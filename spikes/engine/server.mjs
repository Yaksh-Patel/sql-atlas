// Tiny static server for dist/: gzip like GitHub Pages, cache-control max-age=600 like GitHub Pages.
import http from 'node:http'; import fs from 'node:fs'; import path from 'node:path'; import zlib from 'node:zlib';
const root = path.resolve('dist');
const types = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.wasm': 'application/wasm', '.data': 'application/octet-stream' };
const gz = new Map();
export function start(port = 4610, { gzipAll = true } = {}) {
  const srv = http.createServer((req, res) => {
    let p = decodeURIComponent(new URL(req.url, 'http://x').pathname); if (p.endsWith('/')) p += 'index.html';
    const f = path.join(root, p);
    if (!f.startsWith(root) || !fs.existsSync(f)) { res.writeHead(404); return res.end(); }
    const ext = path.extname(f); let body = fs.readFileSync(f);
    const headers = { 'content-type': types[ext] || 'application/octet-stream', 'cache-control': 'max-age=600', 'vary': 'Accept-Encoding' };
    if (gzipAll && /gzip/.test(req.headers['accept-encoding'] || '')) {
      if (!gz.has(f)) gz.set(f, zlib.gzipSync(body, { level: 6 }));
      body = gz.get(f); headers['content-encoding'] = 'gzip';
    }
    res.writeHead(200, headers); res.end(body);
  });
  return new Promise((r) => srv.listen(port, () => r(srv)));
}
