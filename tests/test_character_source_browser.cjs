const fs=require("node:fs"),path=require("node:path"),os=require("node:os"),{spawnSync}=require("node:child_process"),{pathToFileURL}=require("node:url");
const root=path.resolve(__dirname,"..");
const browser=[process.env.BROWSER_PATH,process.platform==="win32"&&path.join(process.env["ProgramFiles(x86)"]||"C:/Program Files (x86)","Microsoft/Edge/Application/msedge.exe"),"/usr/bin/chromium","/usr/bin/chromium-browser","/usr/bin/google-chrome"].filter(Boolean).find(p=>fs.existsSync(p));
if(!browser)throw Error("Chromium/Edge required");
const uri="data:text/javascript;base64,"+Buffer.from(fs.readFileSync(path.join(root,"code/main.js"))).toString("base64");
const game=process.env.GAME_PATH,source=game?fs.readFileSync(path.join(game,"mobile.js"),"utf8").split(";").slice(0,5).join(";"):'import{l as modFiles}from"./client-mod-loader-test.js";';
const css=game?fs.readFileSync(path.join(game,"mobile.css"),"utf8"):"";
const goals=JSON.parse(fs.readFileSync(path.join(root,'achievements.json'),'utf8')).add;
async function run(A,source,goals) {
 const ok=(x,msg)=>{if(!x)throw Error(msg)},pause=()=>new Promise(r=>setTimeout(r,15));
 const binding=A.characterSourceBinding(source);
 ok(binding?.file.startsWith("client-mod-loader-")&&binding?.name,"native binding not found");
 const mods=[{mod:{manifest:{name:"Rogue Duelist - Complete Collection"}},data:{add:[{key:"rd-5ds-01"},{key:"duplicate"}]}},{mod:{manifest:{name:"5D's Character Pack"}},data:{add:[{key:"five-ds-pack-broder"},{key:"five-ds-pack-devack"},{key:"duplicate"}]}}];
 const owners=await A.loadCharacterSources(document,async()=>({ok:true,text:async()=>source}),async url=>{ok(url.endsWith(binding.file),"wrong module");return {[binding.name]:p=>{ok(p==="characters.json","wrong manifest");return mods;}}});
 ok(owners.get("duplicate")==="Rogue Duelist - Complete Collection","first owner not preserved");
 const content={characters:[{name:"Yugi"},{mod_key:"five-ds-pack-broder",name:"Broder"},{mod_key:"rd-5ds-01",name:"Broder"},{mod_key:"five-ds-pack-devack",name:"Devack"},{mod_key:"unknown",name:"Unknown"}]};
 const api={mod:{name:"5D's Character Pack"},content:()=>content};
 const hero=()=>'<div class="duelist-selection"><aside class="char-details"><div class="duelist-hero"><img alt=""><h2>Broder</h2><button class="char-settings-gear">⚙</button><button class="level-badge">LVL</button></div></aside></div>';
 const layout=(tag,id)=>'<div class="char-layout"><div class="roster">'+content.characters.map((c,i)=>'<button class="portrait '+(i===id?'selected':'')+'" '+(tag?'data-tag="character" data-id="'+i+'"':'data-character="'+i+'"')+'>'+c.name+'</button>').join("")+'</div>'+hero()+'</div>';
 const host=document.createElement("div");host.className="page character-select-page";document.body.append(host);host.innerHTML=layout(false,1);
 const stop=A.installCharacterSourceBadges(api,document,async()=>owners);
 await pause();
 const badge=()=>host.querySelector(".five-ds-character-source"),label=()=>badge()?.textContent;
 ok(label()==="◆ 5D's Character Pack","own badge");
 const select=async i=>{const rows=host.querySelectorAll(".portrait");rows.forEach((r,n)=>r.classList.toggle("selected",n===i));await pause();};
 await select(2);ok(label()==="◆ Rogue Duelist - Complete Collection","mod with duplicate display name");
 await select(0);ok(!badge(),"vanilla should not be labelled");
 await select(4);ok(!badge(),"unknown should not be misattributed");
 await select(3);ok(label()==="◆ 5D's Character Pack","selection update failed");
 host.querySelector(".duelist-selection").outerHTML=hero();await pause();
 ok(label()==="◆ 5D's Character Pack"&&host.querySelectorAll(".five-ds-character-source").length===1,"panel replacement/duplicate");
 host.innerHTML=layout(true,2);await pause();ok(label()==="◆ Rogue Duelist - Complete Collection","Tag layout");
 const panel=host.querySelector(".duelist-hero");panel.style.cssText+=";width:300px;height:175px;position:relative;flex:none";
 for(const [cls,left] of [["char-settings-gear",true],["level-badge",false]]){const button=panel.querySelector("."+cls);button.style.cssText="position:absolute;top:5px;"+(left?"left":"right")+":5px;width:38px;height:38px"}
 const bounds=badge().getBoundingClientRect(),gear=panel.querySelector(".char-settings-gear").getBoundingClientRect(),level=panel.querySelector(".level-badge").getBoundingClientRect();
 ok(bounds.left>=gear.right&&bounds.right<=level.left,"badge overlaps controls");
 ok(getComputedStyle(badge()).pointerEvents==="none","badge intercepts clicks");
 host.innerHTML='<div class="shop"><div class="duelist-hero"></div></div>';await pause();ok(!badge(),"unrelated screen labelled");
 host.innerHTML=layout(false,1);await pause();ok(!!badge(),"re-enter");
 stop();ok(!badge(),"cleanup");
 host.innerHTML=layout(false,1);await pause();ok(!badge(),"observer retained");

 // Exercise all ten real recruitment definitions through the same native
 // selector used by renderCharacters. This includes actual disabled buttons.
 const roster=goals.map(g=>({mod_key:g.id.slice("recruit-".length)}));
 roster.push({name:"Yugi"},{mod_key:"rd-5ds-62"});
 const profile={mod_locks:Object.fromEntries(goals.map((g,i)=>["duelist:"+i,{id:"mod:5D's Character Pack:"+g.id,text:g.description,done:false}]))};
 profile.mod_locks["duelist:"+(goals.length+1)]={id:"mod:Rogue Duelist - Complete Collection:recruit-rd-5ds-62",text:"AIO native text",done:false};
 const a={mod:{name:"5D's Character Pack"},state:()=>({profile}),content:()=>({characters:roster})};
 const mount=(i,native=false,enabled=false)=>{host.innerHTML='<div class="char-layout"><div class="roster">'+roster.map((_,j)=>'<button class="portrait '+(i===j?'selected':'')+'" data-character="'+j+'"></button>').join("")+'</div>'+hero().replace("</aside></div>",'</aside><button class="start-run'+(native?' start-run-unlock':'')+'" data-do="new" '+(enabled?'':'disabled')+'>'+(native?'AIO native text':enabled?'START RUN':'LOCKED')+'</button></div>')+'</div>'};
 const start=()=>host.querySelector("button.start-run");
 mount(0);
 const stop2=A.installCharacterSourceBadges(a,document,async()=>owners);
 await pause();
 for(let i=0;i<goals.length;i++){
   mount(i);await pause();ok(start().textContent===goals[i].description,"missing lock text "+goals[i].id);
   ok(start().disabled&&start().classList.contains("start-run-unlock"),"lock state/style changed");
 }
 // Reuse a button while changing selection to ensure a stale label is never shown.
 host.querySelectorAll(".portrait").forEach((r,j)=>r.classList.toggle("selected",j===goals.length));await pause();
 ok(start().textContent==="LOCKED"&&!start().classList.contains("start-run-unlock"),"stale native character label");
 mount(goals.length+1,true);await pause();ok(start().textContent==="AIO native text"&&start().classList.contains("start-run-unlock"),"AIO label overwritten");
 mount(0,false,true);await pause();ok(start().textContent==="START RUN"&&!start().disabled,"unlocked start changed");
 profile.mod_locks["duelist:0"].done=true;mount(0);await pause();ok(start().textContent==="LOCKED","completed stale lock used");
 profile.mod_locks["duelist:0"].done=false;mount(0);await pause();ok(start().textContent===goals[0].description,"lock label not restored");
 stop2();ok(start().textContent==="LOCKED"&&start().disabled&&!start().classList.contains("start-run-unlock"),"cleanup did not restore native button");
 document.body.dataset.result="PASS";
}
const dir=fs.mkdtempSync(path.join(os.tmpdir(),"5ds-source-")),file=path.join(dir,"index.html");
const html='<!doctype html><html><head><meta charset="utf-8"><style>'+css+'</style></head><body><script type="module">const A=await import('+JSON.stringify(uri)+');try{await ('+run.toString()+')(A,'+JSON.stringify(source)+','+JSON.stringify(goals)+')}catch(e){document.body.dataset.result="FAIL: "+e.message}</script></body></html>';
fs.writeFileSync(file,html);
const res=spawnSync(browser,["--headless","--disable-gpu","--no-first-run","--no-default-browser-check","--disable-extensions","--disable-background-networking","--no-sandbox","--user-data-dir="+path.join(dir,"profile"),"--virtual-time-budget=15000","--dump-dom",pathToFileURL(file).href],{encoding:"utf8",timeout:45000,maxBuffer:16*1024*1024,windowsHide:true});
if(res.error)throw res.error;const status=res.stdout?.match(/<body[^>]*data-result="([^"]+)"/)?.[1];if(res.status!==0||status!=="PASS")throw Error(status||"Browser test did not complete");
console.log("PASS character source metadata, Solo/Tag selection, native/base separation, panel replacement, narrow layout, all locked start buttons, enabled/vanilla/AIO isolation and cleanup");
