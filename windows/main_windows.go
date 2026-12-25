// Typing Guru: one exe that installs itself and opens the app in its own window.
package main

import (
	"embed"
	"net/url"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"syscall"
	"unsafe"
)

//go:embed app/index.html
var page []byte

//go:embed app/fox.ico
var icon []byte

//go:embed app/music/*.ogg
var songs embed.FS

const (
	name      = "Typing Guru"
	regKey    = `HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\TypingGuru`
	yesNo     = 0x4
	question  = 0x20
	info      = 0x40
	warning   = 0x30
	defButton = 0x100 // makes "No" the default
	yes       = 6
)

var msgBoxW = syscall.NewLazyDLL("user32.dll").NewProc("MessageBoxW")

func box(text string, flags uintptr) int {
	t, _ := syscall.UTF16PtrFromString(text)
	c, _ := syscall.UTF16PtrFromString(name)
	r, _, _ := msgBoxW.Call(0, uintptr(unsafe.Pointer(t)), uintptr(unsafe.Pointer(c)), flags)
	return int(r)
}

func fail(what string, err error) {
	box(what+"\n\n"+err.Error(), warning)
	os.Exit(1)
}

func dirs() (program, data string) {
	local := os.Getenv("LOCALAPPDATA")
	if local == "" {
		box("Windows did not give a folder for this app.", warning)
		os.Exit(1)
	}
	return filepath.Join(local, "Programs", "TypingGuru"), filepath.Join(local, "TypingGuru")
}

func hidden(cmd *exec.Cmd) *exec.Cmd {
	cmd.SysProcAttr = &syscall.SysProcAttr{HideWindow: true, CreationFlags: 0x08000000}
	return cmd
}

func shortcuts(exe, ico string, remove bool) error {
	script := `$ErrorActionPreference='Stop'
foreach($f in @([Environment]::GetFolderPath('Desktop'),[Environment]::GetFolderPath('Programs'))){
 $p=Join-Path $f 'Typing Guru.lnk'
 if($env:TG_REMOVE){ if(Test-Path -LiteralPath $p){Remove-Item -LiteralPath $p} }
 else{ $s=(New-Object -ComObject WScript.Shell).CreateShortcut($p); $s.TargetPath=$env:TG_EXE; $s.IconLocation=$env:TG_ICO; $s.Save() }
}`
	cmd := hidden(exec.Command("powershell", "-NoProfile", "-NonInteractive", "-Command", script))
	cmd.Env = append(os.Environ(), "TG_EXE="+exe, "TG_ICO="+ico)
	if remove {
		cmd.Env = append(cmd.Env, "TG_REMOVE=1")
	}
	return cmd.Run()
}

func install(self, program string) {
	if box("Install Typing Guru on this PC?\n\nIt adds a shortcut to your Desktop and Start menu.", yesNo|question) != yes {
		return
	}
	if err := os.MkdirAll(program, 0o755); err != nil {
		fail("Could not create the app folder.", err)
	}
	body, err := os.ReadFile(self)
	if err != nil {
		fail("Could not read the setup file.", err)
	}
	exe := filepath.Join(program, "TypingGuru.exe")
	ico := filepath.Join(program, "fox.ico")
	if err := os.WriteFile(exe, body, 0o755); err != nil {
		fail("Could not copy the app. Close Typing Guru and try again.", err)
	}
	if err := os.WriteFile(ico, icon, 0o644); err != nil {
		fail("Could not save the icon.", err)
	}
	// entry in Windows "Installed apps"
	for _, v := range [][3]string{
		{"DisplayName", "REG_SZ", name},
		{"DisplayVersion", "REG_SZ", "4.2.0"},
		{"DisplayIcon", "REG_SZ", ico},
		{"InstallLocation", "REG_SZ", program},
		{"UninstallString", "REG_SZ", `"` + exe + `" --uninstall`},
		{"NoModify", "REG_DWORD", "1"},
		{"NoRepair", "REG_DWORD", "1"},
	} {
		_ = hidden(exec.Command("reg", "add", regKey, "/v", v[0], "/t", v[1], "/d", v[2], "/f")).Run()
	}
	msg := "Typing Guru is installed. Look for the fox icon on your Desktop."
	if err := shortcuts(exe, ico, false); err != nil {
		msg = "Typing Guru is installed, but Windows did not allow the shortcuts.\n\nOpen it from:\n" + exe
	}
	box(msg, info)
	open()
}

func browser() string {
	for _, env := range []string{"ProgramFiles(x86)", "ProgramFiles", "LOCALAPPDATA"} {
		root := os.Getenv(env)
		if root == "" {
			continue
		}
		for _, rel := range []string{`Microsoft\Edge\Application\msedge.exe`, `Google\Chrome\Application\chrome.exe`} {
			p := filepath.Join(root, rel)
			if _, err := os.Stat(p); err == nil {
				return p
			}
		}
	}
	return ""
}

// open writes the app page and shows it in its own window.
// The separate browser profile keeps progress apart from normal browsing.
func open() {
	_, data := dirs()
	if err := os.MkdirAll(data, 0o755); err != nil {
		fail("Could not create the data folder.", err)
	}
	html := filepath.Join(data, "index.html")
	if err := os.WriteFile(html, page, 0o644); err != nil {
		fail("Could not prepare the app.", err)
	}
	// song files: copied once, and again only if a file is missing or a different size
	if list, err := songs.ReadDir("app/music"); err == nil {
		_ = os.MkdirAll(filepath.Join(data, "music"), 0o755)
		for _, f := range list {
			dst := filepath.Join(data, "music", f.Name())
			src, err := songs.ReadFile("app/music/" + f.Name())
			if err != nil {
				continue
			}
			if st, err := os.Stat(dst); err == nil && st.Size() == int64(len(src)) {
				continue
			}
			_ = os.WriteFile(dst, src, 0o644)
		}
	}
	b := browser()
	if b == "" {
		box("Typing Guru needs Microsoft Edge or Google Chrome. Neither was found.", warning)
		return
	}
	link := (&url.URL{Scheme: "file", Path: "/" + filepath.ToSlash(html)}).String()
	cmd := exec.Command(b, "--app="+link, "--user-data-dir="+filepath.Join(data, "profile"),
		"--no-first-run", "--no-default-browser-check", "--start-maximized",
		"--enable-gpu-rasterization", "--ignore-gpu-blocklist")
	if err := cmd.Start(); err != nil {
		fail("Could not open the app window.", err)
	}
}

func uninstall(program, data string) {
	if box("Remove Typing Guru from this PC?", yesNo|question|defButton) != yes {
		return
	}
	keep := box("Also delete all profiles, progress and history?\n\nThis cannot be undone.", yesNo|warning|defButton) != yes
	_ = shortcuts("", "", true)
	_ = hidden(exec.Command("reg", "delete", regKey, "/f")).Run()
	if !keep {
		if err := os.RemoveAll(data); err != nil {
			box("Some progress files are in use. Close Typing Guru and delete this folder yourself:\n"+data, warning)
		}
	}
	box("Typing Guru was removed.", info)
	// a running exe cannot delete itself, so remove our own files a moment later
	cmd := exec.Command("cmd")
	cmd.SysProcAttr = &syscall.SysProcAttr{HideWindow: true, CreationFlags: 0x08000000,
		CmdLine: `cmd /c ping -n 3 127.0.0.1 >nul & del /q "` + filepath.Join(program, "TypingGuru.exe") + `" "` + filepath.Join(program, "fox.ico") + `" & rmdir "` + program + `"`}
	cmd.Dir = os.TempDir()
	_ = cmd.Start()
}

func main() {
	program, data := dirs()
	self, err := os.Executable()
	if err != nil {
		fail("Could not start.", err)
	}
	switch {
	case len(os.Args) > 1 && os.Args[1] == "--uninstall":
		uninstall(program, data)
	case strings.EqualFold(filepath.Dir(self), program):
		open()
	default:
		install(self, program)
	}
}
