// Capture les slides HTML en PNG 1920x1080 via CDP (attente reelle des
// polices embarquees). Usage : node capture_slides.mjs [1..8 ...]
// Defaut : les 8 plans. Les PNG sont ecrits dans slides/sceneN.png.
import { spawn } from 'node:child_process';
import { writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
const DIR = dirname(fileURLToPath(import.meta.url));
const SLIDES = join(DIR, 'slides');
const nums = process.argv.slice(2).map(Number);
const list = nums.length ? nums : [1,2,3,4,5,6,7,8];
const port = 9444;
const chrome = spawn('chromium', ['--headless=new','--no-sandbox','--disable-dev-shm-usage','--allow-file-access-from-files',`--remote-debugging-port=${port}`,'--window-size=1920,1080','about:blank'], { stdio:'ignore' });
const sleep = ms => new Promise(r=>setTimeout(r,ms));
let target;
for (let i=0;i<40;i++){ try{ const j=await (await fetch(`http://127.0.0.1:${port}/json/list`)).json(); target=j.find(t=>t.type==='page'); if(target) break; }catch{} await sleep(400); }
if(!target){ console.error('no chromium target'); chrome.kill('SIGKILL'); process.exit(1); }
const ws = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((res,rej)=>{ ws.onopen=res; ws.onerror=rej; });
let id=0; const pend=new Map();
ws.onmessage = ev => { const m=JSON.parse(ev.data); if(m.id && pend.has(m.id)){ const p=pend.get(m.id); pend.delete(m.id); m.error?p.rej(new Error(JSON.stringify(m.error))):p.res(m.result); } };
const send=(method,params={})=>new Promise((res,rej)=>{ const mid=++id; pend.set(mid,{res,rej}); ws.send(JSON.stringify({id:mid,method,params})); });
await send('Page.enable'); await send('Runtime.enable');
await send('Emulation.setDeviceMetricsOverride',{width:1920,height:1080,deviceScaleFactor:1,mobile:false});
for (const n of list) {
  const base = join(SLIDES, `scene${n}`);
  await send('Page.navigate',{url:`file://${base}.html`});
  await sleep(1500);
  for (let a=0;a<20;a++){
    const st = await send('Runtime.evaluate',{expression:`document.fonts.ready.then(()=>{let s='';document.fonts.forEach(f=>{s+=f.family+':'+f.status+' '});return s})`,awaitPromise:true,returnByValue:true});
    const v = st?.result?.value || '';
    if (v.includes('loaded') && !v.includes('loading')) break;
    await sleep(600);
  }
  await sleep(800);
  const r = await send('Page.captureScreenshot',{format:'png',captureBeyondViewport:false});
  writeFileSync(`${base}.png`, Buffer.from(r.data,'base64'));
  console.log('captured', `${base}.png`);
}
ws.close(); chrome.kill('SIGKILL'); process.exit(0);
