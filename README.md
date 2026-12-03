# Steep Carrom 🎯🎧

Carrom you play with your head. Your AirPods track your head: turn to place and aim, tilt to curve, nod to lock and strike, then **lean to tilt the board** and steer the coins into the pockets. The centre of the board spins and carries the rack around.

**Play:** https://steep-carrom.vercel.app (works with mouse and keyboard anywhere; AirPods need the 2-minute setup below)

## How to play

| Step | Head | Keyboard |
|---|---|---|
| 1 · Place | Turn head to slide the striker, **nod** to lock | ← → · Space |
| 2 · Aim | Turn head, **nod** to lock | mouse · Space |
| 3 · Curve | Tilt head sideways to bend the shot, **nod** to lock | Q E · Space |
| 4 · Power | **Nod** when the bar is where you want | Space |
| 5 · Steer | Lean to tilt the board | WASD |

⚪ 20 · ⚫ 10 · 🔴 Queen 50 · +5 per combo. Pocket a coin and you keep your strike. Pocket the striker and you lose 10.
`C` reset head angle · `M` music · `P` pause · `I` flip sideways tilt.

## Play with AirPods (Mac, ~2 minutes)

Browsers can't read AirPods motion, so a tiny Mac app reads it and hands it to the page over `localhost`.

**You need:** a Mac on macOS 14+, AirPods Pro / AirPods Max / AirPods (3rd gen or later), Node.js, Xcode Command Line Tools (`xcode-select --install`), and Chrome.

```sh
git clone https://github.com/saurabhkhante/steep-carrom
cd steep-carrom
npm install
npm run bridge     # builds and opens HeadBridge.app; allow "Motion & Fitness" when macOS asks
npm start          # starts the relay on localhost:3000
```

Then put in your AirPods and open https://steep-carrom.vercel.app (or http://localhost:3000). If Chrome asks to let the site access your local network, click **Allow**. The status in the page turns green when your head is connected.

## How it works

```
AirPods ─▶ macOS Core Motion (CMHeadphoneMotionManager)
        ─▶ bridge/HeadBridge.app   (Swift, ~80 lines, sends JSON over UDP :41234)
        ─▶ server.js               (Node relay, UDP ➜ WebSocket :3000)
        ─▶ index.html              (the game: canvas + Web Audio, no frameworks)
```

- **Physics:** hand-written in `index.html` (`step()`): friction, elastic disc collisions, a spinning centre that carries coins, spin that curves the striker, and a head-controlled slope kept below friction so coins never slide away on their own.
- **Nod detection:** a quick dip below your resting head pitch, not a fixed angle, so posture changes don't trigger it.
- **Music:** generated live with Web Audio (tanpura-style drone, tabla-style beat, a melody in Raag Bhupali).

## Troubleshooting

- **Status stuck on "connecting":** check `npm start` is running, HeadBridge is open, and you allowed Chrome's local network prompt. Safari blocks this connection, so use Chrome.
- **"Motion unavailable":** your AirPods model doesn't support head tracking, or they aren't connected to the Mac.
- **Aim drifts:** press `C` while looking straight at the screen.

MIT licensed.
