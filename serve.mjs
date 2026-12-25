import {readFileSync} from 'node:fs';
import {createServer} from 'node:http';

const files = new Map([
  ['/extended', ['text/html', 'index.html']],
  ['/extended.js', ['application/javascript', 'extended.js']],
  ['/', ['text/html', 'index.html']],
  ['/flow.js', ['application/javascript', 'flow.js']],
]);

createServer((req, res) => {
  const file = files.get(req.url.split('?')[0]);
  if (!file) {
    res.writeHead(404).end();
    return;
  }
  const [type, name] = file;
  res.writeHead(200, {
    'Content-Type': type + '; charset=utf-8',
    'Cache-Control': 'no-store',
  });
  res.end(readFileSync(new URL('./site/' + name, import.meta.url)));
}).listen(18764, '127.0.0.1', () => {
  console.log('Roam is available at http://127.0.0.1:18764/');
});
