import sys,base64,time,subprocess,numpy as np
from playwright.sync_api import sync_playwright
import os; S=os.path.dirname(os.path.abspath(__file__))
tracks=sys.argv[1].split(','); secs=int(sys.argv[2])
JS="""async ({track,secs})=>{
 const SR=48000; class OAC extends OfflineAudioContext{constructor(){super(2,SR*secs,SR)}}
 window.AudioContext=OAC; ac=null; ensure();
 let now=0; Object.defineProperty(ac,'state',{get:()=>'running'}); Object.defineProperty(ac,'currentTime',{get:()=>now});
 A.music=true;A.mvol=75;A.track=track;cur=track;stepN=0;mel=3;nextT=.1;setVols();
 while(nextT<secs-5){now=nextT;musicTick()}
 const buf=await ac.startRendering();
 const L=buf.getChannelData(0),R=buf.getChannelData(1),n=L.length,out=new Int16Array(n*2);
 for(let i=0;i<n;i++){out[2*i]=Math.max(-1,Math.min(1,L[i]))*32767;out[2*i+1]=Math.max(-1,Math.min(1,R[i]))*32767}
 const u=new Uint8Array(out.buffer);let s='';const CH=0x8000;for(let i=0;i<u.length;i+=CH)s+=String.fromCharCode.apply(null,u.subarray(i,i+CH));return btoa(s)}"""
with sync_playwright() as p:
    b=p.chromium.launch(); 
    for t in tracks:
        g=b.new_context().new_page(); g.set_default_timeout(600000)
        g.route('**/fonts.googleapis.com/**',lambda r:r.abort()); g.goto('http://localhost:8765/typing-guru.html')
        t0=time.time(); d=g.evaluate(JS,{'track':t,'secs':secs}); raw=base64.b64decode(d)
        a=np.frombuffer(raw,dtype=np.int16); pk=np.abs(a).max()/32767; rms=np.sqrt(np.mean((a/32767.0)**2))
        os.makedirs(S+'/music_raw',exist_ok=True) or open(f'{S}/music_raw/{t}.raw','wb').write(raw)
        print(t,f'{time.time()-t0:.0f}s render, peak={pk:.2f} rms={rms:.3f} nan={np.isnan(a.astype(float)).any()}',flush=True)
        g.context.close()
    b.close()
