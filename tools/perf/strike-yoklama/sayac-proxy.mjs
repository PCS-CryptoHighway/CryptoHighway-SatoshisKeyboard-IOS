// Sayaçlı TCP proxy: 127.0.0.1:3009 → 127.0.0.1:3000. HTTP istek satırlarını
// ve strike yanıtlarını zaman damgasıyla JSONL'e yazar. Gövde/başlık YAZMAZ
// (Authorization dahil hiçbir başlık kaydedilmez) — yalnız yöntem + yol + durum
// + yanıtta "live"/"won" alanı var mı.
import net from 'node:net';
import fs from 'node:fs';

const [, , cikti = 'sayac.jsonl', port = '3009'] = process.argv;
const log = fs.createWriteStream(cikti, { flags: 'a' });
const yaz = o => log.write(JSON.stringify({ t: Date.now(), ...o }) + '\n');

net.createServer(c => {
  const s = net.connect(3000, '127.0.0.1');
  const bekleyen = [];
  c.on('data', b => {
    const m = b.toString('latin1').matchAll(/(GET|POST|PUT|DELETE|PATCH) (\/[^ ?]*)[^ ]* HTTP\/1\.1/g);
    for (const x of m) {
      const yol = x[2].replace(/\/strike\/[^/]+/, '/strike/:id');
      yaz({ yon: 'istek', yontem: x[1], yol });
      bekleyen.push(yol);
    }
    s.write(b);
  });
  s.on('data', b => {
    const t = b.toString('latin1');
    const d = t.match(/^HTTP\/1\.1 (\d{3})/m);
    if (d && bekleyen.length) {
      const yol = bekleyen.shift();
      if (yol.includes('/strike')) {
        yaz({ yon: 'yanit', yol, durum: +d[1], canli: /"live":/.test(t), sonuc: /"won":/.test(t),
              kalanMs: +(t.match(/"remainingMs":(-?\d+)/)?.[1] ?? NaN) });
      }
    }
    c.write(b);
  });
  const kapat = () => { c.destroy(); s.destroy(); };
  c.on('error', kapat); s.on('error', kapat); c.on('close', kapat); s.on('close', kapat);
}).listen(+port, '127.0.0.1', () => console.log('proxy :' + port + ' → :3000'));
