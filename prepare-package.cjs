const fs=require("fs"),path=require("path");
const root=__dirname,characters=JSON.parse(fs.readFileSync(root+"/characters.json")).add,meta=JSON.parse(fs.readFileSync(root+"/relic-metadata.json")),relics=new Map(JSON.parse(fs.readFileSync(root+"/relics.json")).add.map(x=>[x.key,x])),decks=JSON.parse(fs.readFileSync(root+"/starter-decks.json")).duelists;
const achievements=new Map(JSON.parse(fs.readFileSync(root+"/achievements.json")).add.map(x=>[x.id,x]));
let md = "# 5D's Character Pack\n\nAdds **"+characters.length+" playable duelists**, "+characters.length+" themed booster packs, "+characters.length*3+" CPU decks and **"+relics.size+" relics (including "+characters.length+" fusions)** to Yu-Gi-Oh! Rogue Duelist. Supports Solo and Tag Duels.\n\n## Installation\n\n1. Install [Rogue Duelist - Complete Collection](https://github.com/tKwNw/Rogue-Duelist-All-In-One) with GX and 5D's enabled.\n2. Download the latest ZIP from [GitHub Releases](https://github.com/gigabit101/5DsCharacterPack/releases).\n3. Import it in Mods, enable both mods and restart using Start modded.\n\n**Auto-updates:** The game checks GitHub for new versions and shows the changelog. Both Tag players must use matching mods, versions and settings.\n\n## Characters\n\n| Character | Unlock requirement |\n| --- | --- |\n";
for (const c of characters) md += "| " + c.name + " | " + achievements.get(c.unlock.achievement).description + " |\n";
md += "\n[Full deck lists and relic effects](https://github.com/gigabit101/5DsCharacterPack/blob/main/docs/CHARACTERS.md)\n\n## Development\n\nRun `pwsh ./build.ps1` to build the ZIP; matching version tags trigger GitHub Actions.\n\nArtwork credits: [portraits and pack covers](PORTRAIT-CREDITS.md) | [relic artwork](RELIC-ART-CREDITS.md). Third-party artwork belongs to its respective rights holders; redistribution permission is not established.\n";
let details="# Character decks and relics\n\nEach duelist has an editable 20-card starter Main Deck, signature cards, three AI deck tiers and two base relics that combine into a fusion. Relic eligibility is based on either player's selected deck, and recruitment requirements appear on locked character panels.\n\n";
for(let i=0;i<characters.length;i++){
 const c=characters[i],d=decks[i],m=Object.values(meta).find(r=>r.starting===c.starting_relic);
 const fmt=rows=>rows.map(r=>r.count+"× "+r.name).join(", ");
 details+="### "+c.name+" — "+d.theme+"\n\n**Unlock:** "+achievements.get(c.unlock.achievement).description+"\n\n**Signature cards:** "+c.cards.join(", ")+".\n\n**Main Deck:** "+fmt(d.main)+".\n\n**Extra Deck:** "+(d.extra.length?fmt(d.extra):"None")+".\n\n";
 for(const id of [...m.base,m.fusion]){
  const row=relics.get(id),mark=id===m.starting?" (starting relic)":id===m.fusion?" (fusion)":"";
  details+="**"+row.name+mark+"** — "+row.description.replace(/\n/g," ")+"\n\n";
 }
 details+="[Character inspiration]("+d.source+"). "+d.note+"\n\n";
}
fs.mkdirSync(path.join(root,"docs"),{recursive:true});
fs.writeFileSync(path.join(root,"docs/CHARACTERS.md"),details.trimEnd()+"\n");
fs.writeFileSync(path.join(root,"README.md"),md);
const fixed=["mod.json","achievements.json","characters.json","packs.json","relics.json","weights.json","run.json","README.md","PORTRAIT-CREDITS.md","RELIC-ART-CREDITS.md","code/main.js","code/python/hooks.py","code/python/deckdata.py","rules/starter.py"];
const dirs=["decks","relics","assets/opponents/five-ds-pack","assets/opponents-thumb/five-ds-pack","assets/packs","assets/relics"];
const list=fixed.concat(dirs.flatMap(dir=>fs.readdirSync(path.join(root,dir),{withFileTypes:true}).filter(x=>x.isFile()).map(x=>dir+"/"+x.name).sort()));
if(list.length!==fixed.length+characters.length*12)throw Error("Unexpected package count "+list.length);
fs.writeFileSync(root+"/package-files.txt",list.join("\n")+"\n");
console.log("Package allowlist:",list.length,"entries");
