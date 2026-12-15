const fs = require('node:fs');
const path = require('node:path');
const [source, destination] = process.argv.slice(2);
if (!source || !destination) throw Error('Usage: node extract-asar.cjs archive destination');
const fd = fs.openSync(source, 'r');
const prefix = Buffer.alloc(16);
fs.readSync(fd, prefix, 0, 16, 0);
const header = Buffer.alloc(prefix.readUInt32LE(12));
fs.readSync(fd, header, 0, header.length, 16);
const base = 8 + prefix.readUInt32LE(4);
const root = path.resolve(destination);
function extract(files, parent = '') {
  for (const [name, entry] of Object.entries(files)) {
    const relative = path.join(parent, name);
    const target = path.resolve(root, relative);
    if (!target.startsWith(root + path.sep)) throw Error('Unsafe archive path');
    if (entry.files) { fs.mkdirSync(target, {recursive:true}); extract(entry.files, relative); }
    else if (entry.link) throw Error('Unsupported archive link');
    else {
      fs.mkdirSync(path.dirname(target), {recursive:true});
      if (entry.unpacked) fs.copyFileSync(source + '.unpacked/' + relative, target);
      else {
        const data = Buffer.alloc(entry.size);
        fs.readSync(fd, data, 0, data.length, base + Number(entry.offset));
        fs.writeFileSync(target, data);
      }
    }
  }
}
extract(JSON.parse(header).files);
fs.closeSync(fd);
