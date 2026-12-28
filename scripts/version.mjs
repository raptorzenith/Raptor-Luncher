import fs from 'node:fs';
const m=JSON.parse(fs.readFileSync('raptor.json'));
const v=process.argv[2]||m.version;
const match=/^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(?:-(alpha|beta|nightly)\.(0|[1-9]\d*))?$/.exec(v);
if(!match) throw Error('Invalid release version');
m.version=v;
m.channel=match[4]||'stable';
m.status=match[4]?'development':'stable';
m.distribution={provider:'github-releases',releaseTag:'v'+v,packages:['zip','exe','setup'].map(kind=>{
 const filename='RaptorLuncher-'+(kind==='setup'?'Setup':'Portable')+'-x64-v'+v+(kind==='zip'?'.zip':'.exe');
 return {platform:'windows-x64',format:kind==='zip'?'zip':'exe',kind:kind==='setup'?'installer':'portable',filename,executable:kind==='zip'?'RaptorLuncher.exe':filename};
})};
fs.writeFileSync('raptor.json',JSON.stringify(m,null,2)+'\n');
