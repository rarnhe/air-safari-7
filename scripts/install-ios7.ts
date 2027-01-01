// Requires an existing OpenSSH connection or USB tunnel. No passwords are stored.
import {execFileSync} from 'node:child_process';
import {statSync} from 'node:fs';
const host = process.env.IOS_HOST || '127.0.0.1';
const port = Number(process.env.IOS_SSH_PORT || '2222');
if (!/^[a-zA-Z0-9][a-zA-Z0-9.-]*$/.test(host) || !Number.isInteger(port) || port<1 || port>65535) {
  throw new Error('Invalid IOS_HOST or IOS_SSH_PORT');
}
const deb = 'dist/com.local.airweb7_1.0.0_iphoneos-arm.deb';
if (!statSync(deb).size) throw new Error('Run npm run build:ios7 first');
const remote = 'root@'+host;
const path = '/var/root/AirWeb7.deb';
execFileSync('scp',['-O','-P',String(port),deb,remote+':'+path],{stdio:'inherit'});
execFileSync('ssh',['-p',String(port),remote,'dpkg -i '+path+' && rm -f '+path],{stdio:'inherit'});
