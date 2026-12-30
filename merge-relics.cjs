const fs=require("fs"),path=require("path"),assert=require("assert/strict");
const root=__dirname,defs=JSON.parse(fs.readFileSync(root+"/character-metadata.json")),characters=JSON.parse(fs.readFileSync(root+"/characters.json"));
const add=[],gates={},fusions={},combined={};
const artSource=path.join(root,"relic-art-sources.json");const artwork=fs.existsSync(artSource)?new Map(JSON.parse(fs.readFileSync(artSource)).map(r=>[r.key,r.asset])):new Map();
for(const dir of process.argv.slice(2)){
 const m=JSON.parse(fs.readFileSync(dir+"/metadata.json")),r=JSON.parse(fs.readFileSync(dir+"/relics.json"));
 for(const [name,d] of Object.entries(m)){
  assert(!combined[name]);combined[name]=d;
  fusions[d.fusion]=d.base;
  for(const [key,g]of Object.entries(d.gates)){
   const groups=g.any || [g.signature,g.source,...(g.targets?.length?[g.targets]:[])];
   const count=g.signature||[...new Set(groups.flat())];
   gates[key]={groups,count,minimum:g.minDistinct??g.minimumDistinct??2};
  }
 }
 for(const row of r.add){
  assert(!add.some(x=>x.key===row.key));assert(row.key.length<=40);
  if(artwork.has(row.key))row.art=artwork.get(row.key);add.push(row);fs.copyFileSync(path.join(dir,"relics",row.key+".lua"),path.join(root,"relics",row.key+".lua"));
 }
}
assert.equal(add.length,30);assert.equal(Object.keys(gates).length,20);assert.equal(Object.keys(fusions).length,10);
for(const c of characters.add){const row=Object.values(combined).find(d=>d.starting===c.starting_relic);assert(row,c.name);const char=defs[c.key];for(const k of row.base){const g=gates[k],d=new Set(char.deck);assert(g.groups.every(group=>group.some(id=>d.has(id)))&&g.count.filter(id=>d.has(id)).length>=g.minimum,c.key+" "+k);}}
fs.writeFileSync(root+"/relics.json",JSON.stringify({add},null,2)+"\n");
fs.writeFileSync(root+"/relic-metadata.json",JSON.stringify(combined,null,2)+"\n");
fs.writeFileSync(root+"/code/python/deckdata.py","import json\n\nDECKS = json.loads(r'''"+JSON.stringify(defs)+"''')\nGATES = json.loads(r'''"+JSON.stringify(gates)+"''')\nFUSIONS = json.loads(r'''"+JSON.stringify(fusions)+"''')\n");
const base=Object.keys(gates);fs.writeFileSync(root+"/weights.json",JSON.stringify({categories:{five_ds_pack_priority:{name:"5D's Character Pack: deck-relevant archetypes",multiplier:250,relics:base}},relics:Object.fromEntries(base.map(key=>[key,{weight:.6,deck:false}]))},null,2)+"\n");
console.log("Integrated",add.length,"relics, all 20 base gates qualify with their designed deck.");
