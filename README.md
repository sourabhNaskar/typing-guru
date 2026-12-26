# Typing Guru

A free typing tutor for Windows PCs and laptops with an anime fox teacher called Kiko-sensei.
Learn touch typing from first key to master, test your speed, practise writing, play typing games,
and get feedback from an optional AI coach.

## Features
- **Course:** 24 lessons in 4 levels (Beginner, Intermediate, Advanced, Master), 1 to 3 stars each, with ranks.
- **Fingers:** hands diagram, finger chart and a quiz for which finger types which key.
- **Speed test:** timed tests with a live speedometer, WPM and accuracy.
- **Writing:** free writing with an AI check (optional).
- **Games:** Word rain, Boss battle, Letter storm (your weakest keys) and Calm mode.
- **Quests:** XP and levels, three daily missions and 16 medals.
- **Progress and memory:** history, repeated mistakes, "welcome back" resume, separate profiles for each person.
- **Sound:** key sounds in 5 styles and 6 background songs (lo-fi, chiptune, piano, synth, rain, taiko).
- **Made for PC:** scales to your screen, smooth animations, and a Graphics setting (Auto, High, Low) for older computers.
- **Works offline.** The AI coach is optional.

## Install (Windows 10 or 11)
1. Download `TypingGuruSetup.zip` from the **Releases** page and unzip it.
2. Run `TypingGuruSetup.exe` and answer **Yes**.
3. Open **Typing Guru** from the Desktop or Start menu.

Windows may show a blue "protected your PC" screen, because the installer is not code-signed.
Click **More info**, then **Run anyway**.
The app needs Microsoft Edge or Google Chrome, which most PCs already have.

To remove it, use **Settings > Apps > Installed apps > Typing Guru**.

## HD animated backgrounds (v4.0)
- Eight animated 1440p scenes (sakura dusk, neon city, misty mountains, storm dragon, lantern night, autumn, snow village, moon bamboo), one for each group of levels. About 36 MB in total.
- Used only when Graphics is set to **Ultra**. Without the pack, Ultra shows the built-in scenery.
- `TypingGuru-Setup.bat` installs the app together with the HD pack (about 70 MB in total).
- The scenes are drawn by code and rendered to video. They are original artwork.

## Learn without looking (v3.9)
- **Session replay:** watch any of your last 8 runs back, with a list of where you slowed down. Find it on the result card and in the Progress tab.
- **Hide keys (blind mode):** hides the keyboard, hands and key hints.
- **Read words aloud:** says each word out loud as you reach it, using your PC's voice.

## Full course (v3.8)
- 675 lessons in 14 levels: Letter Lab, Pair Power, Word Families, Capitals and Punctuation, Numbers and Symbols, Sentence Flow, Speed Builder, Accuracy Dojo, Office and Finance Pro, Mock Exams.
- Text is generated fresh each time, so no lesson repeats exactly.
- Made for PC and laptop.

## Graphics (v3.7)
- New **Ultra** option in the Graphics setting: moving anime scenery, glass panels, sparkles on combos.
- **Auto** mode tests your PC for under a second and picks Ultra only if it runs smoothly; if it gets slow it drops to High by itself.

## AI coach (optional, free)
1. Open [Google AI Studio](https://aistudio.google.com/apikey), sign in and press **Create API key**.
2. In the app, click **Connect Gemini (free)**, paste the key and press **Connect**.
3. Press **Test AI** if anything seems wrong. It shows the exact reason.

Privacy: your key is stored only on your PC. When you use the AI buttons, your typing results and mistakes
are sent to Google Gemini using your key. On Google's free tier, Google may use that content to improve its products.
You can skip all of this and use the app fully offline.

## Run in a browser
Open `typing-guru.html` in Chrome or Edge. It works without installing anything (the AI buttons need the desktop app).

## Build the Windows installer yourself
You need Go 1.24 or newer and Python 3.

```
cd windows
python build_html.py          # makes app/index.html from ../typing-guru.html
go build -ldflags "-H=windowsgui" -o TypingGuruSetup.exe .
```

To cross-compile from Linux or macOS use:
`GOOS=windows GOARCH=amd64 CGO_ENABLED=0 go build -ldflags "-H=windowsgui" -o TypingGuruSetup.exe .`

`rsrc_windows_amd64.syso` holds the exe icon and version info (made from `app.rc` with `llvm-rc` and `llvm-cvtres`).

### The songs
The songs in `windows/app/music` were made by the app's own music engine and rendered to Opus files.
To make new ones, run `render_music.py` (needs Python, `playwright`, `numpy` and `ffmpeg`) while the page is served on port 8765,
then encode each `.raw` file with ffmpeg: `ffmpeg -f s16le -ar 48000 -ac 2 -i name.raw -c:a libopus -b:a 112k name.ogg`.

## Folder map
- `typing-guru.html`: the whole app in one file.
- `windows/`: the Windows installer (Go), the AI connect layer (`connect.html`), the song player (`music_files.html`) and build script.

## Download
[Download TypingGuruSetup.zip (Windows, v4.3.0)](https://github.com/sourabhNaskar/typing-guru/raw/main/downloads/TypingGuruSetup.zip). Unzip it and run `TypingGuruSetup.exe`. If Windows warns, click "More info" then "Run anyway".

## Testing
Tested on a real Windows PC by the author (v3.1); v3.2 adds the live finger guide and a no-scroll laptop layout: install, start page, lessons, music and the app all work. If something breaks on your PC, please open an issue with the message you see.

## Small installer (.bat)

- `downloads/TypingGuru-Setup.bat` is only a few KB. It downloads the app from this repo when you run it, so the file size never matters.
- Double-click it, wait for **Done**, and a Desktop and Start menu shortcut appear. Windows 10 or 11 with Edge or Chrome is needed, plus internet for the first run.
- To update, run the same file again. To remove, use Windows Settings > Apps, or run `TypingGuru.bat --uninstall` from the install folder.
- If Windows shows a blue warning, press **More info** then **Run anyway**.

## Train tab

- **Daily warm-up:** 3 minutes of home row, your weak keys and common words, then an optional 1-minute test. It builds your streak.
- **Key heatmap:** a keyboard coloured by your mistakes or your speed, with weak key drills of 1, 2 or 3 minutes.
- **Race mode:** race a Tortoise, Fox or Hawk (set from your own pace) or your best run.
- **Boss fights:** five bosses. Every right letter hurts the boss, every 3 mistakes cost a heart.
- **Weekly plan and AI passages** are in the AI Coach tab. The plan also works without AI.
- A streak counter in the header and 8 new badges.

## Exam practice

- Open the **Exam** tab. It has typing tests that follow the speed rules of real government exams: SSC CHSL (LDC/JSA 35 WPM, DEO 8,000 and DEO Grade A 15,000 key depressions an hour) and WBPSC Clerkship (20 WPM English, 10 WPM Bengali).
- Each test ends with PASS or NOT YET, shows your speed and accuracy, and remembers your tries. The pass rule also needs 95% accuracy.
- Rules change between notifications, so check the one for your exam.

## Bengali typing (Avro)

- Open the **Bengali** tab. It has 8 lessons: vowels, consonants, vowel signs, joint letters, everyday words, sentences, office words and numbers.
- You type with the English keys, the way Avro Phonetic works (for example `ami banglay gan gai` gives আমি বাংলায় গান গাই). The app shows the Bengali you are making.
- A playground lets you try any word and copy the Bengali text.
- Real Avro has word suggestions, so a few words may differ from this app.

## Finger guide
Hands are drawn over the on-screen keyboard. The fingers rest on the home row, and the finger you need next slides to its key and taps. Shift lights the opposite little finger, and space uses the thumbs. You can turn the guide off.

## Start page
The app opens on an animated start page with the Euro4k logo and two theme songs: the TypingGuru theme and the Euro4k theme. Tick "Skip this intro next time" to hide it.

## License
MIT, copyright Euro4k. See `LICENSE`.

`logo.svg` is the Euro4k logo.

### v4.3: time left in timed tests
- Timed tests show a big countdown in the title row while the rest is hidden; it turns red in the last 10 seconds.

### v4.2: focus mode while typing
- After your first key, the speed meter, tabs and toggles hide so only the passage, typing box, progress bar and keyboard show. Speed, accuracy and the result card come back when you finish.

### v4.1: bigger, clearer typing screen
- Default text size 34 (choose 22 to 48), single-column typing window, Letter style: Standard (default), Typewriter or Anime.

