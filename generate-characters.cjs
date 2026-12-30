const fs=require("fs"),path=require("path"),assert=require("assert/strict");
const root=__dirname,game=process.argv[2],aio=process.argv[3];
const base=JSON.parse(fs.readFileSync(game+"/content.json","utf8")),raw=JSON.parse(fs.readFileSync(aio+"/cards.json","utf8")).add,masks=JSON.parse(fs.readFileSync(aio+"/map.json","utf8")).masks["cards/cards.add"];
const byName=new Map([...base.cards.map(c=>[c.name,{...c,mask:0}]),...raw.map((c,i)=>({...c,mask:masks[i]})).filter(c=>c.mask&3).map(c=>[c.name,c])]);
const byId=new Map([...byName.values()].map(x=>[x.id,x])),defs=JSON.parse(fs.readFileSync(root+"/starter-decks.json","utf8")).duelists,supports=JSON.parse(fs.readFileSync(root+"/support-draft.json","utf8"));
const slugs=["misty","devack","hunter","rally","tanner","andre","breo","jean","dragan","broder"];
const colors=["#ad5cac","#6944a1","#ca6438","#60aed8","#aa7243","#3469ac","#337d56","#b84a43","#487da7","#7355a4"];
const races=["Reptile","Beast","Zombie","Machine","Fiend","Beast","Beast","Beast","Beast","Spellcaster"];
const attrs=["DARK","DARK","FIRE","WIND","DARK","LIGHT","DARK","EARTH","EARTH","DARK"];
const names=["Dark Signer Misty Tredwell","Dark Signer Devack","Hunter Pace","Rally Dawson","Bolt Tanner","Andre","Breo","Jean","Dragan","Broder"];
const characters=[],packs=[],metadata={},opponents={};
const extraBit=0x40|0x2000|0x800000|0x4000000;
const expand=rows=>rows.flatMap(r=>Array(r.count).fill(r.id));
const counts=ids=>{const m=new Map;for(const id of ids)m.set(id,(m.get(id)||0)+1);return m;};
const validate=(main,extra)=>{assert.equal(main.length,40);assert(extra.length<=15);for(const [id,n] of counts(main.concat(extra))){assert(n<=3&&byId.has(id));}assert(main.every(id=>!(byId.get(id).data.type&extraBit)));assert(extra.every(id=>byId.get(id).data.type&extraBit));};
function makeOpponent(d,support,tier){
 const main=expand(d.main), core=[...new Set(main)], count=counts(main);
 const prefer=new Set(d.signature.map(x=>x.id));
 const sup=support.map(n=>byName.get(n).id).filter(id=>!(byId.get(id).data.type&extraBit));
 const append=id=>{if(main.length>=40||(count.get(id)||0)>=3)return;main.push(id);count.set(id,(count.get(id)||0)+1)};
 // Tiers preserve the same theme, but higher-tier opponents draw key
 // engines more consistently rather than having a larger deck.
 for(const id of sup.slice(0,tier===1?8:tier===2?6:5))append(id);
 if(tier===1)for(const id of [...sup].reverse())append(id);
 const rank=id=>{
  const c=byId.get(id),low=(c.data.type&1)&&c.level<=4&&!/cannot be normal summoned/i.test(c.desc||"");
  return (low?4:0)+(prefer.has(id)?3:0)+(c.data.type&4096?2:0)+(d.main.find(v=>v.id===id)?.count||0);
 };
 const ordered=tier===1?core.slice().reverse():tier===2?core:core.slice().sort((a,b)=>rank(b)-rank(a));
 if(tier===3)for(const id of ordered.slice(0,6)){append(id);append(id);}
 for(const id of ordered)append(id);
 for(let pass=0;pass<3&&main.length<40;pass++)for(const id of ordered.concat(sup))append(id);
 const extra=tier===1?[...new Set(expand(d.extra))]:expand(d.extra);
 if(tier===3&&extra.length&&extra.length<15&&extra.filter(id=>id===extra[0]).length<3)extra.push(extra[0]);
 validate(main,extra);return {main,extra};
}
for(let i=0;i<defs.length;i++){
 const d=defs[i],slug=slugs[i],key="five-ds-pack-"+slug,pack="FIVE-DS-PACK-"+slug.toUpperCase(),signature=d.signature.map(r=>r.id);
 const deck=expand(d.main).concat(expand(d.extra)),remaining=[...deck];
 for(const id of signature){const pos=remaining.indexOf(id);assert(pos>=0);remaining.splice(pos,1);}
 const required=new Set(deck),tiers=[];
 for(let tier=1;tier<=3;tier++){
  const t=makeOpponent(d,supports[i],tier);for(const id of t.main.concat(t.extra))required.add(id);
  const name=key+"-t"+tier;
  fs.writeFileSync(path.join(root,"decks",name+".ydk"),["#main",...t.main,"#extra",...t.extra,"!side",""].join("\n"));
  tiers.push(name);opponents[name]=t;
 }
 const commons=[...new Set([...d.main.map(c=>c.id),...supports[i].map(x=>byName.get(x).id)])].filter(id=>!signature.includes(id));
 const rares=[...new Set([...signature,...d.extra.map(c=>c.id)])];
 for(const id of commons.concat(rares))required.add(id);
 assert(commons.length>=7&&rares.length>=1);
 const rarityWeights={};for(const id of commons)rarityWeights[id]=d.main.some(x=>x.id===id)?2:1;for(const id of rares)rarityWeights[id]=2;
 const pk={id:pack,code:pack,region:"EN",name:names[i]+" - "+d.theme,draft_only:true,common:commons,rare:rares,rare_display:rares,rarities:Object.fromEntries(commons.map(id=>[id,["Common"]]).concat(rares.map(id=>[id,["Rare"]]))),rarity_weights:rarityWeights,size:9,cards_per_pack:9,slots:[{count:2,from:"rare"},{count:7,from:"common"}],characters:[key],price:35, image:"assets/packs/"+pack+".jpg",date:"2011-01-01"};
 packs.push(pk);
 characters.push({key,unlock:{achievement:"recruit-"+key},name:names[i],pack,sprite:"opponents/five-ds-pack/"+slug+".png",playable:true,opponent_only:false,opponent:{decks:tiers},theme:d.theme,race:races[i],attribute:attrs[i],color:colors[i],cards:d.signature.map(x=>x.name),starter_core:remaining.map(id=>byId.get(id).name),starting_packs:[pack,pack,pack,pack],starting_relic:"five_ds_pack_"+slug+"_a",loadout_name:d.theme,background_card:d.ace});
 metadata[key]={name:names[i],slug,pack,deck,signature,required:[...required],masks:Object.fromEntries([...required].filter(id=>byId.get(id).mask).map(id=>[id,byId.get(id).mask])),cards:d.signature.map(x=>x.name),starter_core:remaining.map(id=>byId.get(id).name)};
}
const write=(file,data)=>fs.writeFileSync(path.join(root,file),JSON.stringify(data,null,2)+"\n");
write("characters.json",{add:characters});write("packs.json",{add:packs});write("character-metadata.json",metadata);write("opponent-decks.json",opponents);
console.log("Generated",characters.length,"characters,",packs.length,"packs,",Object.keys(opponents).length,"40-card tiered AI decks.");
