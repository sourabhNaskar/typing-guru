s=open('/home/claude/typing/typing-guru.html').read()
def rep(a,b):
    global s
    assert s.count(a)==1,(a,s.count(a))
    s=s.replace(a,b)
s=s.replace('Progress is saved in this browser.','Progress is saved on this PC.')
rep('<button id="installBtn" hidden></button>','<button id="aiBtn">Connect Gemini (free)</button>')
i=s.index('<div class="sheet"><h3>Use it as a Windows app</h3>'); j=s.index('<div class="row"><button id="reset">')
s=s[:i]+s[j:]
rep('your typing results and mistakes are sent to Claude on your account.','your typing results and mistakes are sent to Google Gemini using your free key.')
# free route for people without a key
rep('<span class="mute" id="adviceWhen"></span></div><div id="reviewOut"></div>',
    '<span class="mute" id="adviceWhen"></span></div><div id="reviewOut"></div><div class="row"><button id="copyReport">Copy my report (free, paste into any AI chat)</button><span class="mute" id="copied" role="status"></span></div><textarea id="report" rows="6" readonly hidden aria-label="Your report"></textarea>')
# AI code: add the key errors, and put it after the connector
rep("const ERR={","const ERR={...window.TG_ERR,")
rep("applySettings();renderToday();show(P.list.length>1","""$('copyReport').onclick=async()=>{if(!hasData()){$('copied').textContent='Do one lesson or test first.';return}
 const t='You are my typing and English teacher. Use simple English. Look at my practice data below, tell me my main faults, how to fix each one, and give me a practice plan.\\n\\n'+JSON.stringify(coachData());
 try{await navigator.clipboard.writeText(t);$('copied').textContent='Copied. Now paste it into any AI chat.'}catch(e){$('report').hidden=false;$('report').value=t;$('report').select();$('copied').textContent='Press Ctrl+C to copy.'}};

applySettings();renderToday();show(P.list.length>1""")
s=s.replace('Feedback from Claude','Feedback from your AI coach').replace('AI coach works when this page is opened on claude.ai while signed in.','Connect Gemini (top button) to use the AI coach, or use the copy button.').replace('Claude usage limit reached for now.','AI limit reached for now.')
i=s.index('<div id="splash"')
s=s[:i]+'\n'+open('connect.html').read()+s[i:]
head='<!doctype html>\n<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><style>:root{color-scheme:light}body{margin:0}</style></head><body>\n'
open('app/index.html','w',encoding='utf-8').write(head+s+'\n'+open('music_files.html').read()+'\n</body></html>\n')
