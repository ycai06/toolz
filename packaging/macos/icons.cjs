// mkdir -p target/Toolz.iconset && clang -framework AppKit -framework CoreGraphics packaging/macos/icon.m -o target/make-icon && target/make-icon && node packaging/macos/icons.cjs
const fs = require('node:fs');
const png = n => fs.readFileSync('target/Toolz.iconset/icon_'+n+'x'+n+'.png');
function chunk(id,data) {
  const header=Buffer.alloc(8);
  header.write(id);
  header.writeUInt32BE(8+data.length,4);
  return Buffer.concat([header,data]);
}
const parts=[];
for(const [n,id,retina] of [[16,'icp4','ic11'],[32,'icp5','ic12'],[128,'ic07','ic13'],[256,'ic08','ic14'],[512,'ic09','ic10']]){
  parts.push(chunk(id,png(n)),chunk(retina,fs.readFileSync('target/Toolz.iconset/icon_'+n+'x'+n+'@2x.png')));
}
fs.writeFileSync('packaging/macos/Toolz.icns',chunk('icns',Buffer.concat(parts)));
const ico=Buffer.alloc(22);
ico[2]=ico[4]=ico[10]=1;
ico[12]=32;
ico.writeUInt32LE(png(256).length,14);
ico[18]=22;
fs.writeFileSync('icon.ico',Buffer.concat([ico,png(256)]));
