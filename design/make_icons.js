// Tạo mọi icon từ design/logo.svg: NODE_PATH=$(npm root -g) node design/make_icons.js
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const root = path.join(__dirname, '..');
const svg = fs.readFileSync(path.join(__dirname, 'logo.svg'), 'utf8');
const bgRect = '<rect width="512" height="512" fill="url(#bg)"/>';
// Adaptive icon: vùng nhìn thấy là 72/108 khung → thu nhỏ hình về 2/3.
const fg = svg.replace(bgRect, '').replace('viewBox="0 0 512 512"', 'viewBox="-128 -128 768 768"');
const bg = svg.slice(0, svg.indexOf(bgRect) + bgRect.length) + '</svg>';
const out = [];
const add = (file, size, src = svg, radius = 0) => out.push({ file, size, src, radius });
const res = 'android/app/src/main/res/';
for (const [d, k] of [['mdpi', 1], ['hdpi', 1.5], ['xhdpi', 2], ['xxhdpi', 3], ['xxxhdpi', 4]]) {
  add(`${res}mipmap-${d}/ic_launcher.png`, 48 * k, svg, 0.22);
  add(`${res}mipmap-${d}/ic_launcher_foreground.png`, 108 * k, fg);
  add(`${res}mipmap-${d}/ic_launcher_background.png`, 108 * k, bg);
}
const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset/';
for (const i of JSON.parse(fs.readFileSync(path.join(root, ios, 'Contents.json'))).images)
  if (i.filename) add(ios + i.filename, Math.round(parseFloat(i.size) * parseFloat(i.scale)));
for (const s of [192, 512]) { add(`web/icons/Icon-${s}.png`, s, svg, 0.22); add(`web/icons/Icon-maskable-${s}.png`, s); }
add('web/favicon.png', 32, svg, 0.22);
(async () => {
  const b = await chromium.launch();
  for (const o of out) {
    const p = await b.newPage({ viewport: { width: o.size, height: o.size } });
    const uri = 'data:image/svg+xml;base64,' + Buffer.from(o.src).toString('base64');
    await p.setContent(`<body style="margin:0"><img src="${uri}" style="display:block;width:${o.size}px;height:${o.size}px;border-radius:${o.radius * o.size}px">`);
    await p.screenshot({ path: path.join(root, o.file), omitBackground: true });
    await p.close();
  }
  await b.close();
  console.log(out.length, 'icons');
})();
