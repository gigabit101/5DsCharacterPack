import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
const root=path.resolve(import.meta.dirname,"..");
const read=n=>JSON.parse(fs.readFileSync(path.join(root,n),"utf8"));
const {add:characters}=read("characters.json"),{add:packs}=read("packs.json"),{add:relics}=read("relics.json"),meta=read("character-metadata.json"),opponents=read("opponent-decks.json"),gates=read("relic-metadata.json");
const manifest=read("mod.json");
assert.equal(manifest.id,"five-ds-character-pack");
assert(manifest.separateSave&&manifest.requires.includes("rd-complete-collection"));
assert.equal(characters.length,29);assert.equal(packs.length,29);assert.equal(relics.length,87);
assert.equal(new Set(characters.map(x=>x.key)).size,29);assert.equal(new Set(relics.map(x=>x.key)).size,87);
const achievements=read("achievements.json").add, unlockIds=new Set(achievements.map(r=>r.id));
assert.equal(achievements.length,29);assert.equal(unlockIds.size,29);
for(const c of characters){const a=achievements.find(r=>r.id===c.unlock.achievement);assert(a&&a.description&&a.target===1&&a.image===c.sprite);}
const ids=new Set(relics.map(x=>x.key)),keys=new Set(packs.map(x=>x.id));
const recipes=relics.filter(r=>r.fused_from);
for(const r of relics)assert(r.key.startsWith("five_ds_pack_")&&r.key.length<=40&&r.art&&fs.existsSync(path.join(root,"assets/relics",r.art))&&r.description&&fs.existsSync(path.join(root,"relics",r.key+".lua")));
assert.equal(recipes.length,29);
for(const r of recipes){assert.equal(r.fused_from.length,2);assert(r.fused_from.every(k=>ids.has(k)));}
for(const c of characters){
 const m=meta[c.key];assert(c.playable&&m&&keys.has(c.pack)&&ids.has(c.starting_relic));
 assert(Object.values(m.masks).every(mask=>(mask&3)!==0),c.name+' depends on a disabled era');
 assert.deepEqual(c.cards,m.cards);assert.deepEqual(c.starter_core,m.starter_core);
 assert.equal(c.opponent.decks.length,3);assert.equal(c.starting_packs.length,4);
 assert(fs.existsSync(path.join(root,"assets",c.sprite)));
 assert(fs.existsSync(path.join(root,"assets",c.sprite.replace(/^opponents\//,"opponents-thumb/"))));
 assert(fs.existsSync(path.join(root,"assets/packs",c.pack+".jpg")));
 const owner=Object.values(gates).find(x=>x.starting===c.starting_relic);
 for(const id of owner.base)assert(ids.has(id));
 for(const [k,g] of Object.entries(owner.gates)){let deck=new Set(m.deck),groups=g.any||[g.signature,g.source,...(g.targets?.length?[g.targets]:[])],count=g.signature||[...new Set(groups.flat())];assert(groups.every(gr=>gr.some(id=>deck.has(id)))&&count.filter(id=>deck.has(id)).length>=(g.minDistinct??g.minimumDistinct??2),k);}
 for(const name of c.opponent.decks){
  const row=opponents[name],count=new Map;assert.equal(row.main.length,40);assert(row.extra.length<=15);
  for(const id of row.main.concat(row.extra)){count.set(id,(count.get(id)||0)+1);assert(count.get(id)<=3);}
  const text=fs.readFileSync(path.join(root,"decks",name+".ydk"),"utf8").trim().replace(/\r/g,"");
  assert.equal(text,["#main",...row.main,"#extra",...row.extra,"!side"].join("\n"));
 }
}
assert.equal(Object.keys(opponents).length,87);
console.log("PASS 29 characters, 29 packs, 87 themed relics and 87 opponent decks; exact IDs, recipes, assets and gates");
