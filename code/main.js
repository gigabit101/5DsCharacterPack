function isPackRelic(id) { return typeof id === 'string' && id.startsWith('five_ds_pack_'); }
export function relicArtRegistryBinding(source) {
  for (const m of String(source).matchAll(/import\s*\{([^}]+)\}\s*from\s*["']\.\/(client-mod-loader-[A-Za-z0-9_-]+\.js)["']/g)) {
    const binding=m[1].match(/(?:^|,)\s*([\w$]+)\s+as\s+cardImages\s*(?:,|$)/);
    if (binding) return {file:m[2],name:binding[1]};
  }
  if (/from\s*["']\.\/card-assets\.js["']/.test(source)) return {file:"card-assets.js",name:"cardImages"};
  return null;
}
export async function loadRelicArtRegistry(doc,fetchImpl=globalThis.fetch,importImpl=url=>import(url)) {
  try {
    const entry=new URL("mobile.js",doc.baseURI),response=await fetchImpl(entry.href);
    if (!response.ok) return null;
    const binding=relicArtRegistryBinding(await response.text());
    if (!binding) return null;
    const url=new URL(binding.file,entry);
    if (url.origin!==entry.origin) return null;
    const registry=(await importImpl(url.href))[binding.name];
    return registry instanceof Map ? registry : null;
  } catch { return null; }
}
const RELIC_IMAGE = "img.relic-artwork, .fusion-hint img";
const NO_ART = "data:image/svg+xml;charset=utf-8,"+encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120"><rect width="120" height="120" rx="12" fill="#0b2836"/><path d="M60 12 104 60 60 108 16 60Z" fill="#17394b" stroke="#69d6ee" stroke-width="3"/><path d="M60 25 70 50 95 60 70 70 60 95 50 70 25 60 50 50Z" fill="#a9ecff"/><circle cx="60" cy="60" r="9" fill="#17394b"/></svg>');

// The native asset observer may already have rewritten /relics/ to /cards/.
// Check numeric asset identity against the 5D's pack catalogue, not tooltip text.
export function relicArtworkCardId(api,img) {
  if (!img?.matches?.(RELIC_IMAGE)) return null;
  const info=api.content?.()?.artifactInfo;
  if (!info) return null;
  const match=String(img.getAttribute("src")||"").match(/(?:^|\/)assets\/(?:relics|cards|cards-thumb)\/(\d+)\.(?:jpe?g|png|webp)(?:[?#]|$)/i);
  let id=match ? Number(match[1]) : 0;
  if (!id && !img.closest(".fusion-hint")) {
    const holder=img.closest("[data-relic-card],[data-relic-pick],[data-relic],[data-enemy-relic],[data-relic-show]");
    const key=holder?.getAttribute("data-relic-card") ?? holder?.getAttribute("data-relic-pick") ??
      holder?.getAttribute("data-relic") ?? holder?.getAttribute("data-enemy-relic") ?? holder?.getAttribute("data-relic-show");
    if (isPackRelic(key)) id=Number(info[key]?.art);
  }
  if (!Number.isSafeInteger(id) || id<=0) return null;
  return Object.entries(info).some(([key,row])=>isPackRelic(key)&&Number(row?.art)===id) ? id : null;
}
async function croppedRelicArt(doc,src) {
  const img=new doc.defaultView.Image();img.src=src;await img.decode();
  if (!img.naturalWidth || !img.naturalHeight) throw Error("Card artwork unavailable");
  const w=img.naturalWidth,h=img.naturalHeight,left=Math.round(w*.12),top=Math.round(h*.192);
  const cw=Math.round(w*.88)-left,ch=Math.round(h*.7)-top,scale=Math.min(1,512/Math.max(cw,ch));
  if (cw<1||ch<1) return src;
  const canvas=doc.createElement("canvas");canvas.width=Math.max(1,Math.round(cw*scale));canvas.height=Math.max(1,Math.round(ch*scale));
  try {
    canvas.getContext("2d").drawImage(img,left,top,cw,ch,0,0,canvas.width,canvas.height);
    return canvas.toDataURL("image/jpeg",.9);
  } catch { return src; }
}
export function installRelicArtRepair(api,doc=document,getRegistry=()=>loadRelicArtRegistry(doc),{
  delays=[0,200,700,1500],crop=src=>croppedRelicArt(doc,src)
}={}) {
  let disposed=false,registry=null,registryRequest=null;
  const attempts=new WeakMap(),inFlight=new Map(),cache=new Map();
  const wait=ms=>new Promise(resolve=>setTimeout(resolve,ms));
  async function getImages() {
    if (registry) return registry;
    if (!registryRequest) registryRequest=Promise.resolve().then(getRegistry).catch(()=>null).then(value=>{
      if (value instanceof Map) registry=value;
      registryRequest=null;return registry;
    });
    return registryRequest;
  }
  function resolveArt(id) {
    if (cache.has(id)) return Promise.resolve(cache.get(id));
    if (inFlight.has(id)) return inFlight.get(id);
    const task=(async()=>{
      for (const delay of delays) {
        if (delay) await wait(delay);
        if (disposed) return null;
        const images=await getImages();let src;
        try { src=images?.get(id);if(typeof src==="function")src=src(); } catch {}
        if (typeof src==="string" && src) {
          try {
            const art=await crop(src);
            if (art) {
              cache.set(id,art);
              if(cache.size>128)cache.delete(cache.keys().next().value);
              return art;
            }
          } catch {}
        }
      }
      try { return await crop(new URL("assets/cards/"+id+".jpg",doc.baseURI).href); } catch {}
      return null;
    })().finally(()=>inFlight.delete(id));
    inFlight.set(id,task);return task;
  }
  function repair(img) {
    if (disposed || !img?.isConnected || !img.complete || img.naturalWidth>0) return;
    const original=img.getAttribute("src");
    if (!original || attempts.get(img)?.src===original) return;
    const id=relicArtworkCardId(api,img);if (!id) return;
    const attempt={src:original};attempts.set(img,attempt);
    void resolveArt(id).then(art=>{
      if (disposed||!img.isConnected||attempts.get(img)!==attempt||
          img.getAttribute("src")!==original||img.naturalWidth>0) return;
      const source=art||NO_ART;
      attempts.set(img,{src:source});img.setAttribute("src",source);
    }).catch(()=>{});
  }
  const onError=event=>repair(event.target);
  doc.addEventListener("error",onError,true);
  const scan=node=>{
    if (node.nodeType!==1) return;
    if (node.matches?.(RELIC_IMAGE)) repair(node);
    for (const img of node.querySelectorAll?.(RELIC_IMAGE)||[]) repair(img);
  };
  const Observer=doc.defaultView?.MutationObserver;
  const observer=Observer?new Observer(records=>{
    for (const record of records) for (const node of record.addedNodes) scan(node);
  }):null;
  observer?.observe(doc.body||doc.documentElement,{childList:true,subtree:true});
  scan(doc.body||doc.documentElement);
  return ()=>{disposed=true;observer?.disconnect();doc.removeEventListener("error",onError,true);cache.clear();inFlight.clear();};
}


export function characterSourceBinding(source) {
  for (const m of String(source).matchAll(/import\s*\{([^}]+)\}\s*from\s*["']\.\/(client-mod-loader-[A-Za-z0-9_-]+\.js)["']/g)) {
    const binding=m[1].match(/(?:^|,)\s*([\w$]+)\s+as\s+modFiles\s*(?:,|$)/);
    if (binding) return {file:m[2],name:binding[1]};
  }
  return null;
}
export async function loadCharacterSources(doc,fetchImpl=globalThis.fetch,importImpl=url=>import(url)) {
  try {
    const entry=new URL("mobile.js",doc.baseURI),response=await fetchImpl(entry.href);
    if (!response.ok) return new Map();
    const binding=characterSourceBinding(await response.text());
    if (!binding) return new Map();
    const url=new URL(binding.file,entry);
    if (url.origin!==entry.origin) return new Map();
    const modFiles=(await importImpl(url.href))[binding.name];
    if (typeof modFiles!=="function") return new Map();
    const owners=new Map();
    for (const {mod,data} of modFiles("characters.json")) {
      const name=mod?.manifest?.name;
      if (typeof name!=="string"||!name) continue;
      for (const row of data?.add||[]) {
        if (typeof row?.key==="string"&&row.key&&!owners.has(row.key)) owners.set(row.key,name);
      }
    }
    return owners;
  } catch {return new Map();}
}
const SOURCE_BADGE="five-ds-character-source";
const SOURCE_LAYOUT=".char-layout";
const RECRUIT_BUTTON=':scope > .duelist-selection > button.start-run[data-do="new"]';
function restoreRecruitmentButton(button,patched) {
  const original=patched.get(button);
  if(!original)return;
  if(button.textContent===original.label)button.textContent=original.text;
  button.classList.remove("start-run-unlock");
  patched.delete(button);
}
// The game only looks for character:<numeric ID> achievement rows when
// rendering a locked start button. Named mod achievements instead use the
// native profile's mod_locks map; keep the native disabled state intact.
function updateRecruitmentButton(api,layout,raw,key,patched) {
  const button=layout.querySelector(RECRUIT_BUTTON);
  if(!button)return;
  const lock=api.state?.()?.profile?.mod_locks?.["duelist:"+raw];
  const expected="mod:"+(api.mod?.name||"5D's Character Pack")+":recruit-"+key;
  const label=typeof key==="string"&&key.startsWith("five-ds-pack-")&&
    button.disabled&&lock?.id===expected&&!lock.done&&typeof lock.text==="string"&&lock.text.trim()?lock.text:null;
  if(!label){restoreRecruitmentButton(button,patched);return;}
  if(button.classList.contains("start-run-unlock")&&!patched.has(button))return;
  const original=patched.get(button)||{text:button.textContent};
  original.label=label;
  patched.set(button,original);
  if(button.textContent!==label)button.textContent=label;
  if(!button.classList.contains("start-run-unlock"))button.classList.add("start-run-unlock");
}

export function installCharacterSourceBadges(api,doc=document,getSources=()=>loadCharacterSources(doc)) {
  let disposed=false,owners=new Map(),queued=false;
  const patched=new WeakMap();
  const style=doc.createElement("style");
  style.textContent=`
  .duelist-hero > .five-ds-character-source {
    position:absolute;z-index:2;top:7px;left:50%;transform:translateX(-50%);
    max-width:calc(100% - 100px);box-sizing:border-box;padding:4px 9px;
    border:1px solid #5bb5ce;border-radius:5px;background:rgba(9,30,43,.92);
    color:#d3f4ff;font:600 clamp(10px,1.15vw,14px)/1.25 Arial,sans-serif;
    text-align:center;text-transform:none;letter-spacing:0;overflow-wrap:anywhere;
    box-shadow:0 1px 6px #0008;pointer-events:none;
  }`;
  (doc.head||doc.documentElement).append(style);
  const scan=()=>{
    if(disposed)return;
    const characters=api.content?.()?.characters;
    for(const layout of doc.querySelectorAll(SOURCE_LAYOUT)) {
      const hero=layout.querySelector(":scope > .duelist-selection > .char-details > .duelist-hero");
      if(!hero)continue;
      const selected=layout.querySelector(":scope > .roster > .portrait.selected");
      const raw=selected?.getAttribute("data-character")??(selected?.matches('[data-tag="character"]')?selected.getAttribute("data-id"):null);
      const key=raw!=null&&/^\d+$/.test(raw)?characters?.[Number(raw)]?.mod_key:null;
      updateRecruitmentButton(api,layout,raw,key,patched);
      const name=key&&(owners.get(key)||(key.startsWith("five-ds-pack-")?api.mod?.name||"5D's Character Pack":null));
      let badge=hero.querySelector(":scope > ."+SOURCE_BADGE);
      if(!name){badge?.remove();continue;}
      if(!badge){badge=doc.createElement("span");badge.className=SOURCE_BADGE;hero.append(badge);}
      const label="◆ "+name;
      if(badge.textContent!==label)badge.textContent=label;
      badge.setAttribute("aria-label","Added by "+name);
    }
  };
  const schedule=()=>{if(!queued&&!disposed){queued=true;queueMicrotask(()=>{queued=false;scan();});}};
  const observer=new doc.defaultView.MutationObserver(records=>{
    for(const r of records) {
      if(r.type==="attributes"){
        if(r.target.matches?.('.roster > .portrait, .duelist-selection > button.start-run[data-do="new"]')){schedule();break;}
      }else if(r.target.closest?.(SOURCE_LAYOUT)||[...r.addedNodes].some(n=>n.nodeType===1&&(n.matches?.(SOURCE_LAYOUT)||n.querySelector?.(SOURCE_LAYOUT)))){
        schedule();break;
      }
    }
  });
  observer.observe(doc.body||doc.documentElement,{childList:true,subtree:true,attributes:true,attributeFilter:["class","disabled"]});
  scan();
  Promise.resolve().then(getSources).then(map=>{if(!disposed&&map instanceof Map){owners=map;schedule();}}).catch(()=>{});
  return ()=>{disposed=true;observer.disconnect();style.remove();for(const layout of doc.querySelectorAll(SOURCE_LAYOUT)){const button=layout.querySelector(RECRUIT_BUTTON);if(button)restoreRecruitmentButton(button,patched);}for(const badge of doc.querySelectorAll("."+SOURCE_BADGE))badge.remove();};
}
export default function install(api) {
  installGithubReleaseLink(globalThis.document);
  const stopArt=installRelicArtRepair(api),stopSources=installCharacterSourceBadges(api);
  addEventListener('pagehide',()=>{stopArt();stopSources();},{once:true});
}
/* Mod-menu share link (UI only; no automatic clipboard or network access). */
export function installGithubReleaseLink(doc=globalThis.document) {
  const id="five-ds-character-pack", repository="https://github.com/gigabit101/5DsCharacterPack";
  const link=repository.replace(/\/+$/,"")+"/releases/latest";
  const noop=()=>{};
  if(!doc?.body||!doc.querySelectorAll||!doc.createElement)return noop;
  const view=doc.defaultView||globalThis;
  const Observer=view.MutationObserver;
  if(typeof Observer!=="function")return noop;
  const toggleSelector='.mod-manager [data-mod-do="auto-update"][data-mod="'+id+'"]';
  const controlSelector='[data-gigabit-copy-release="'+id+'"]';
  let stopped=false;
  function add(toggle){
    const row=toggle.closest(".mod-update");
    if(!row||row.querySelector(controlSelector))return;
    const group=doc.createElement("span");
    group.setAttribute("data-gigabit-copy-release",id);
    group.setAttribute("data-no-i18n","");
    group.style.cssText="display:inline-flex;flex-wrap:wrap;align-items:center;gap:4px;max-width:100%;margin-inline-start:6px;vertical-align:middle";
    const button=doc.createElement("button");
    button.type="button";
    button.textContent="Copy GitHub link";
    button.title=link;
    button.setAttribute("aria-label","Copy GitHub link for "+"5D's Character Pack");
    button.style.cssText="max-width:100%;white-space:normal;overflow-wrap:anywhere";
    const status=doc.createElement("span");
    status.className="mod-update-note";
    status.setAttribute("role","status");
    status.hidden=true;
    const manual=doc.createElement("input");
    manual.type="text";
    manual.readOnly=true;
    manual.value=link;
    manual.hidden=true;
    manual.setAttribute("aria-label","GitHub release link");
    manual.style.cssText="flex:1 0 100%;max-width:100%;min-width:0;box-sizing:border-box";
    manual.addEventListener("click",()=>manual.select());
    button.addEventListener("click",async event=>{
      event.preventDefault();
      event.stopPropagation();
      manual.hidden=true;
      status.hidden=true;
      try {
        await view.navigator.clipboard.writeText(link);
        if(stopped||!group.isConnected)return;
        status.textContent="Copied!";
      } catch {
        if(stopped||!group.isConnected)return;
        status.textContent="Copy this link:";
        manual.hidden=false;
        manual.focus();
        manual.select();
      }
      status.hidden=false;
    });
    group.append(button,status,manual);
    toggle.after(group);
  }
  function inspect(node){
    if(stopped||!node||!node.querySelectorAll)return;
    if(node.matches?.(toggleSelector))add(node);
    for(const toggle of node.querySelectorAll(toggleSelector))add(toggle);
  }
  const observer=new Observer(records=>{
    for(const record of records){
      // Native menu rerenders replace the row or button. Ignore unrelated
      // game mutations and never scan the full duel/shop on each update.
      if(record.target.nodeType===1&&record.target.closest?.(".mod-update")){
        inspect(record.target.closest(".mod-update"));
      }
      for(const node of record.addedNodes)if(node.nodeType===1)inspect(node);
    }
  });
  const host=doc.getElementById?.("modal")||doc.body;
  observer.observe(host,{childList:true,subtree:true});
  inspect(host);
  function cleanup(){
    if(stopped)return;
    stopped=true;
    observer.disconnect();
    view.removeEventListener?.("pagehide",cleanup);
    for(const node of doc.querySelectorAll(controlSelector))node.remove();
  }
  view.addEventListener?.("pagehide",cleanup,{once:true});
  return cleanup;
}
