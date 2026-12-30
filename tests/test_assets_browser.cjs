const fs=require("node:fs"),path=require("node:path"),os=require("node:os"),{spawn}=require("node:child_process"),{pathToFileURL}=require("node:url");
const root=path.resolve(__dirname,".."),characters=JSON.parse(fs.readFileSync(path.join(root,"characters.json"))).add,relics=JSON.parse(fs.readFileSync(path.join(root,"relics.json"))).add,packs=JSON.parse(fs.readFileSync(path.join(root,"packs.json"))).add;
const browser=[process.env.BROWSER_PATH,process.platform==="win32"&&path.join(process.env["ProgramFiles(x86)"]||"C:/Program Files (x86)","Microsoft/Edge/Application/msedge.exe"),"/usr/bin/chromium","/usr/bin/chromium-browser","/usr/bin/google-chrome","/usr/bin/microsoft-edge"].filter(Boolean).find(x=>fs.existsSync(x));if(!browser)throw Error("Chromium or Edge required");
const dir=fs.mkdtempSync(path.join(os.tmpdir(),"5ds-assets-")),file=path.join(dir,"index.html");
const urls=[...characters.map(d=>({src:"assets/"+d.sprite,w:384,h:384})),...relics.map(r=>({src:"assets/relics/"+r.art,w:320,h:320})),...packs.map(p=>({src:"assets/packs/"+p.id+".jpg",w:480,h:720}))];
for(const u of urls)if(!fs.existsSync(path.join(root,u.src)))throw Error("Missing native URI "+u.src);
const html='<!doctype html><html><head><meta charset="utf-8"><base href="'+pathToFileURL(root+path.sep).href+'"></head><body>'+urls.map(u=>'<img src="'+u.src+'" data-width="'+u.w+'" data-height="'+u.h+'">').join("")+'</body></html>';
fs.writeFileSync(file,html);
(async()=>{
 const profile=path.join(dir,"profile"),proc=spawn(browser,["--headless","--disable-gpu","--no-first-run","--no-default-browser-check","--disable-extensions","--disable-background-networking","--no-sandbox","--allow-file-access-from-files","--user-data-dir="+profile,"--remote-debugging-port=0","about:blank"],{windowsHide:true,stdio:"ignore"});
 const wait=ms=>new Promise(r=>setTimeout(r,ms));let socket;
 try{
  const portFile=path.join(profile,"DevToolsActivePort");
  for(let i=0;i<100&&!fs.existsSync(portFile);i++)await wait(100);
  const port=fs.readFileSync(portFile,"utf8").trim().split(/\r?\n/)[0];
  const tabs=await(await fetch("http://127.0.0.1:"+port+"/json/list")).json(),tab=tabs.find(t=>t.type==="page");
  socket=new WebSocket(tab.webSocketDebuggerUrl);
  await new Promise((resolve,reject)=>{socket.onopen=resolve;socket.onerror=reject});
  let id=0;const pending=new Map();socket.onmessage=e=>{const m=JSON.parse(e.data);if(pending.has(m.id)){pending.get(m.id)(m);pending.delete(m.id)}};
  async function call(method,params){const k=++id,p=new Promise(r=>pending.set(k,r));socket.send(JSON.stringify({id:k,method,params}));return await p;}
  await call("Page.navigate",{url:pathToFileURL(file).href});
  let state;
  for(let i=0;i<80;i++){
   const m=await call("Runtime.evaluate",{expression:'({url:location.href,count:document.images.length,ready:[...document.images].filter(x=>x.complete&&x.naturalWidth===+x.dataset.width&&x.naturalHeight===+x.dataset.height).length})',returnByValue:true});
   state=m.result?.result?.value;if(state?.count===urls.length&&state.ready===urls.length)break;await wait(200);
  }
  if(state?.count!==urls.length||state.ready!==urls.length)throw Error("Images did not decode: "+JSON.stringify(state));
  console.log("PASS "+urls.length+"/"+urls.length+" native portrait, pack and relic art paths load in headless browser");
 }finally{socket?.close();proc.kill();}
})().catch(e=>{console.error(e);process.exitCode=1});
