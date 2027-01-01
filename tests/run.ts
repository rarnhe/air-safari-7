import assert from 'node:assert/strict';
import {readFileSync, mkdtempSync, rmSync} from 'node:fs';
import {join} from 'node:path';
import {tmpdir} from 'node:os';
import {execFileSync} from 'node:child_process';
import {runInNewContext} from 'node:vm';

const file = (name:string) => readFileSync(name,'utf8');
const manifest = JSON.parse(file('app.manifest.json'));
assert.equal(manifest.displayName, 'Air Web');
assert.equal(manifest.bundleId, 'com.local.airweb7');
assert.equal(manifest.daemonName, 'airweb7d');
assert.equal(manifest.runtimeDir, '/var/mobile/Library/AirWeb7');
const plist = readFileSync('src/Info.plist', 'utf8');
assert.match(plist, /CFBundleDisplayName<\/key>\s*<string>Air Web<\/string>/);
assert.match(plist, /CFBundleExecutable<\/key>\s*<string>AirWeb7<\/string>/);
assert.match(plist, /CFBundleIdentifier<\/key>\s*<string>com\.local\.airweb7<\/string>/);
assert.equal(manifest.name, 'AirWeb7');
const tls=file('src/tls/AVHTTPClient.m');
assert(tls.includes('MBEDTLS_SSL_VERIFY_REQUIRED') && tls.includes('mbedtls_ssl_set_hostname'));
assert(tls.includes('if (!AWPublicAddress(rp->ai_addr)) continue;'));
assert(!file('scripts/package-ios.sh').includes('TCC.db'));
assert(file('src/tweak/TweakFilter.plist').includes('com.apple.mobilesafari'));
const source=file('Resources/chat.html').split('<script>')[1].split('</script>')[0];
assert(!/\b(const|let|async|fetch|Promise)\b|=>|innerHTML/.test(source));
const nodes:Record<string,any>={form:{},clear:{},question:{value:'test'},submitBtn:{},log:{appendChild(){}}};
const requests:string[]=[];
class XHR {
  readyState=4;status=200;responseText='answer';onreadystatechange!:()=>void;
  open(method:string,url:string){assert.equal(method,'POST');assert.equal(url,'/api/chat');}
  setRequestHeader(){}
  send(body:string){requests.push(body);this.onreadystatechange();}
}
runInNewContext(source,{document:{getElementById:(id:string)=>nodes[id],createElement:()=>({})},XMLHttpRequest:XHR});
for(let i=0;i<12;i++){
  nodes.question.value='问题'+i;
  nodes.form.onsubmit({preventDefault(){}});
}
assert.equal(JSON.parse(requests[11]).length,15);
nodes.clear.onclick();
nodes.question.value='next';
nodes.form.onsubmit({preventDefault(){}});
assert.equal(JSON.parse(requests[12]).length,1);
if(process.platform !== 'win32'){
  const temp=mkdtempSync(join(tmpdir(),'airweb-'));
  try{
    const exe=join(temp,'address');
    execFileSync('cc',['-Wall','-Werror','-Isrc/shared','tests/address.c','-o',exe]);
    execFileSync(exe);
  }finally{rmSync(temp,{recursive:true,force:true});}
}
console.log('Gateway configuration, local chat and platform checks passed.');
