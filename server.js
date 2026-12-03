// Local relay: AirPods head motion (UDP from HeadBridge.app) -> browser (WebSocket on :3000).
// Also serves the game at http://localhost:3000 so you can play fully offline.
const http = require('http');
const fs = require('fs');
const path = require('path');
const dgram = require('dgram');
const { WebSocketServer } = require('ws');

const PORT = 3000, UDP_PORT = 41234;

const server = http.createServer((req, res) => {
  const url = req.url.split('?')[0];
  if (url !== '/' && url !== '/index.html') { res.writeHead(404); return res.end('not found'); }
  fs.readFile(path.join(__dirname, 'index.html'), (err, data) => {
    if (err) { res.writeHead(500); return res.end('missing index.html'); }
    res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
    res.end(data);
  });
});

const wss = new WebSocketServer({ server });
let samples = 0;
dgram.createSocket('udp4')
  .on('message', msg => {
    const s = msg.toString();
    if (s.includes('status')) console.log('[bridge]', s); else samples++;
    for (const c of wss.clients) if (c.readyState === 1) c.send(s);
  })
  .bind(UDP_PORT, '127.0.0.1');

setInterval(() => { if (samples) { console.log(`[bridge] ${samples} head samples in last 5s`); samples = 0; } }, 5000);
server.listen(PORT, () => console.log(`Relay up. Play at http://localhost:${PORT} or https://steep-carrom.vercel.app`));
