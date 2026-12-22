// Plays Carrom with the web app's rules, physics and computer and writes it
// down, for packages/game_engines/test/carrom/carrom_web_test.dart to compare.
//
//   node tools/parity/carrom_games.js ../ludo-game \
//     > packages/game_engines/test/carrom/web_games.json
//
// `judged` are games of made up strokes, which reach the rare rules. A stroke
// is "seat p.p.p flags", then what the rules said.
// `shots` are games of real shots, with everything they did on the board.
// `computer` are boards with the shot the computer wants there.
const path = require('path');

const [web, judgedGames = 40, shotGames = 6] = process.argv.slice(2);
global.window = global;
global.document = { querySelector: () => null, addEventListener() {} };
global.matchMedia = () => ({ matches: false });
global.setTimeout = (done) => { done(); return 0; };
require(path.resolve(web, 'js/games/carrom-rules.js'));
require(path.resolve(web, 'js/games/carrom.js'));
const rules = window.CARROM_RULES;
const { sim } = window.GAMES.carrom;

let seed = 7;
const random = () => (seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648;
const upTo = (n) => Math.floor(random() * n);

const said = (o) => [
  o.ret.join('.'), o.foul, o.ill, o.q, o.pen, o.due, o.paid.join('.'), +o.again,
  +o.nobreak, o.win, o.pts, o.qpts, +o.over, +o.newb, o.next,
].join('|');

const judged = [];
for (let game = 0; game < +judgedGames; game++) {
  const seats = game % 3 === 2 ? [0, 1, 2, 3] : [0, 1];
  const target = [0, 12, 25][upTo(3)];
  let state = rules.init(seats, { to: target });
  let seat = state.bk;
  const strokes = [];
  for (let turn = 0; turn < 600; turn++) {
    const isPass = random() < 0.06;
    const touched = random() > 0.1;
    const count = touched ? [0, 0, 1, 1, 2, 3][upTo(6)] : 0;
    const p = [];
    for (let i = 0; i < count; i++) {
      const id = state.b[upTo(state.b.length)];
      if (!p.includes(id)) p.push(id);
    }
    const st = { p, t: touched, sk: random() < 0.12, bh: touched && random() < 0.05 };
    const out = isPass ? rules.pass(state, seat, seats) : rules.stroke(state, seat, st, seats);
    const flags = isPass ? 'x' : `${+st.t}${+st.sk}${+st.bh}`;
    strokes.push(`${seat} ${p.join('.')} ${flags} ${said(out)}`);
    state = out.s;
    seat = out.next;
    if (out.over) break;
  }
  judged.push({ seats: seats.length, target, strokes, last: state });
}

(async () => {
  const shots = [];
  const computer = [];
  for (let game = 0; game < +shotGames; game++) {
    const seats = game % 3 === 2 ? [0, 1, 2, 3] : [0, 1];
    let state = rules.init(seats, {});
    let seat = state.bk;
    let board = sim.RACK.map((piece) => [...piece]);
    const strokes = [];
    for (let turn = 0; turn < 60; turn++) {
      const side = +state.sd[seat];
      let shot;
      if (turn % 4 === 0) {
        shot = await sim.bestShot(board, side, 1, { S: state, seat, seats });
        if (turn % 12 === 0) computer.push({ state, seat, seats: seats.length, board, shot });
      }
      while (!shot) {
        const [x, y] = sim.spotFor(random(), side);
        const speed = 300 + random() * 2300;
        const turnBy = (random() - 0.5) * 2.6;
        const [dx, dy] = sim.rot(500 + Math.sin(turnBy) * speed, 500 - Math.cos(turnBy) * speed, side);
        const vx = Math.round((dx - 500) * 100) / 100;
        const vy = Math.round((dy - 500) * 100) / 100;
        if (sim.overlaps(board, x, y) || !sim.forward(vx, vy, side)) {
          if (random() < 0.02) break;
          continue;
        }
        shot = { x, y, vx, vy };
      }
      if (!shot) break;
      const run = sim.simulate(board, shot, false);
      const done = sim.settle(state, seat, seats, board, run, side);
      const { st, out } = done;
      board = out.newb ? sim.RACK.map((piece) => [...piece]) : done.board;
      strokes.push([
        [shot.x, shot.y, shot.vx, shot.vy].join(','), st.p.join('.'), `${+st.t}${+st.sk}${+st.bh}`,
        done.board.map((piece) => piece.join(',')).join(' '), said(out),
      ].join(' / '));
      state = out.s;
      seat = out.next;
      if (out.over) break;
    }
    shots.push({ seats: seats.length, strokes });
  }
  const list = (all) => `[\n${all.map((one) => JSON.stringify(one)).join(',\n')}\n]`;
  process.stdout.write(`{"judged": ${list(judged)},\n"shots": ${list(shots)},\n"computer": ${list(computer)}}\n`);
})();
