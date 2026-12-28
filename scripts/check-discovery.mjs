import fs from 'node:fs';
import assert from 'node:assert/strict';
const m=JSON.parse(fs.readFileSync('raptor.json','utf8'));
for(const [key,value] of Object.entries({schemaVersion:'1.0',id:'raptor-luncher',name:'Raptor Luncher',author:'RaptorZenith',publisher:'RAPTOR',repository:'raptorzenith/Raptor-Luncher',category:'gaming',type:'desktop',sourceEntry:'Demarrer.cmd',license:'LicenseRef-RAPTOR',platforms:['windows-x64'],languages:['fr'],website:'https://www.raptordev.eu'})) assert.deepEqual(m[key],value,key);
for(const s of [m.description.fr,m.description.en])assert.ok(s.trim() && s.length<2048);
const match=/^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(?:-(alpha|beta|nightly)\.(0|[1-9]\d*))?$/.exec(m.version);
assert.ok(match);
assert.equal(m.channel,match[4]||'stable');
assert.equal(m.status,match[4]?'development':'stable');
const tag='v'+m.version;
assert.equal(m.distribution.releaseTag,tag);
if(process.env.GITHUB_REF_TYPE==='tag')assert.equal(process.env.GITHUB_REF_NAME,tag);
assert.equal(m.distribution.provider,'github-releases');
assert.equal(m.distribution.packages.length,3);
for(const [i,p] of m.distribution.packages.entries()){
 const ext=i?'exe':'zip';
 const filename='RaptorLuncher-'+(i===2?'Setup':'Portable')+'-x64-'+tag+'.'+ext;
 assert.deepEqual(p,{platform:'windows-x64',format:ext,kind:i===2?'installer':'portable',filename,executable:i?filename:'RaptorLuncher.exe'});
}
for(const k of ['portable','installable','launchable','updatable','repairable','uninstallable','offline'])assert.equal(m.capabilities[k],true);
assert.equal(m.capabilities.requiresAdmin,false);
assert.equal(m.links.documentation,'docs/RAPTOR_HUB.md');
assert.equal(m.links.changelog,'CHANGELOG.md');
for(const f of [m.sourceEntry,m.links.documentation,'LICENSE','README.md','README.fr.md','RAPTOR_HUB_STATUS.md'])assert.ok(fs.statSync(f).isFile());
assert.ok(fs.readFileSync(m.links.changelog,'utf8').replaceAll('\r','').startsWith('# Changelog\n\n## '+tag+'\n'));
for(const [file,w,h] of [[m.assets.icon,512,512],[m.assets.banner,1920,600],[m.assets.cover,600,800],[m.assets.screenshots[0],1920,0]]){
 assert.match(file,/^assets\/raptor\/(screenshots\/)?[\w-]+\.png$/);
 const buf=fs.readFileSync(file);
 assert.equal(buf.readUInt32BE(),0x89504e47);
 assert.equal(buf.readUInt32BE(16),w);
 if(h)assert.equal(buf.readUInt32BE(20),h);
}
console.log(m.id,tag,'OK');
