import { spawn, spawnSync } from 'node:child_process';
import { closeSync, existsSync, openSync, statSync } from 'node:fs';
import { delimiter, join } from 'node:path';
import { setTimeout as delay } from 'node:timers/promises';

const dir = import.meta.dirname;
const tools = process.env.LIBIMOBILEDEVICE_DIR || join(process.env.LOCALAPPDATA ?? '', 'Programs', 'libimobiledevice.1.2.1-r1122-win-x64');
function exe(name: string): string {
  const bin = process.platform === 'win32' ? name + '.exe' : name;
  const paths = [process.env.LIBIMOBILEDEVICE_DIR || (process.env.LOCALAPPDATA ? tools : ""), ...(process.env.PATH || '').split(delimiter)];
  const found = paths.filter(Boolean).map(p => join(p, bin)).find(p => existsSync(p));
  if (!found) throw new Error('找不到 ' + bin + '，请检查 PATH 或 LIBIMOBILEDEVICE_DIR');
  return found;
}
const ipa = join(dir, 'AirWeb7.ipa');
const deb = join(dir, 'com.local.airweb7_1.0.0_iphoneos-arm.deb');

function output(file: string, args: string[]): string {
  const r = spawnSync(file, args, { encoding: 'utf8' });
  if (r.error) throw r.error;
  if (r.status !== 0) throw new Error(r.stderr || r.stdout || file + ' failed');
  return r.stdout + r.stderr;
}

async function main(): Promise<void> {
  const mode = process.argv[2] ?? 'both';
  if (mode === '--help') {
    console.log(`& "${process.execPath}" ".\\install-ipa-deb.ts" [both|ipa|deb]\n默认通过 USB 先安装 AirWeb7.ipa，再安装 DEB 并检查后台服务。`);
    return;
  }
  if (!['both', 'ipa', 'deb'].includes(mode)) throw new Error('模式必须为 both、ipa 或 deb');
  const files = [exe('idevice_id')];
  if (mode !== 'deb') files.push(ipa, exe('ideviceinstaller'));
  if (mode !== 'ipa') files.push(deb, exe('iproxy'), exe('ssh'));
  for (const file of files) if (!existsSync(file) || !statSync(file).isFile() || !statSync(file).size) throw new Error('缺少文件 ' + file);
  const devices = output(exe('idevice_id'), ['-l']).trim().split(/\s+/).filter(Boolean);
  if (devices.length !== 1) throw new Error('请通过 USB 只连接一台已信任此电脑的 iPad');
  const [id] = devices;
  if (!/^[a-zA-Z0-9-]+$/.test(id)) throw new Error('无效设备编号');
  if (mode !== 'deb') {
    console.log('正在通过 USB 安装 AirWeb7.ipa…');
    const log = output(exe('ideviceinstaller'), ['-u', id, '-i', ipa]);
    console.log(log);
    if (!/Install:\s*Complete/i.test(log)) throw new Error('未收到 IPA 安装完成确认');
  }
  if (mode === 'ipa') return;
  console.log('正在通过 USB 安装 DEB。如出现 SSH 密码提示，请在此终端输入 iPad 的 root 密码。');

  const port = '49228';
  const proxy = spawn(exe('iproxy'), [port, '22', id], { stdio: 'inherit' });
  try {
    await new Promise<void>((resolve, reject) => {
      proxy.once('spawn', resolve);
      proxy.once('error', reject);
    });
    await delay(500);
    if (proxy.exitCode !== null || proxy.signalCode !== null) throw new Error('USB 端口转发启动失败');
    // SSH reads authentication prompts from the console and package bytes from stdin.
    const remoteSteps = [
      'set -e', 'umask 077', 'pkg=$(mktemp /tmp/airweb7.XXXXXX)',
      'trap \'rm -f "$pkg"\' EXIT', 'cat > "$pkg"', 'dpkg -i "$pkg"',
      'dpkg-query -W -f=\'${Status}\\n\' com.local.airweb7 | grep -Fx "install ok installed"'
    ];

    remoteSteps.push('launchctl list | grep -F com.airweb7.daemon');
    const remote = remoteSteps.join('; ');
    const fd = openSync(deb, 'r');
    try {
      const result = spawnSync(exe('ssh'), ['-T', '-p', port, '-o', 'HostKeyAlgorithms=+ssh-rsa',
        '-o', 'HostKeyAlias=ipad-' + id, '-o', 'ConnectTimeout=10', 'root@127.0.0.1', remote],
        { stdio: [fd, 'inherit', 'inherit'] });
      if (result.error) throw result.error;
      if (result.status !== 0) throw new Error('SSH、DEB 安装或后台服务检查失败，请查看上方输出');
      console.log('DEB 已安装，launchctl 已列出后台服务。');
    } finally { closeSync(fd); }
  } finally { proxy.kill(); }
}

main().catch((error: unknown) => {
  console.error(error instanceof Error ? error.message : String(error));
  process.exitCode = 1;
});
