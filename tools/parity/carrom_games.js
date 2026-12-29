// Plays Carrom by the laws as ludo-game's tests have them (tests/carrom-laws.js, which the server is held against too)
// with the physics of the web app, and writes it down for packages/game_engines/test/carrom/carrom_web_test.dart to
// compare.
//
//   node tools/parity/carrom_games.js ../ludo-game \
//     > packages/game_engines/test/carrom/web_games.json
//
// `judged` are games of made up strokes, which reach the rare rules. A stroke
// is "seat p.p.p flags", then what the rules said.
// `shots` are games of real shots, with everything they did on the board.
const path = require('path');

const [web, judgedGames = 40, shotGames = 6] = process.argv.slice(2);
global.window = global;
global.document = { querySelector: () => null, addEventListener() {} };
global.matchMedia = () => ({ matches: false });
require(path.resolve(web, 'js/games/carrom-rules.js'));
require(path.resolve(web, 'js/games/carrom.js'));
const laws = require(path.resolve(web, 'tests/carrom-laws.js'));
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
  const round = 1 + upTo(4);
  let state = laws.init(seats, { to: target }, round);
  let seat = state.bk;
  const strokes = [];
  for (let turn = 0; turn < 600; turn++) {
    const isPass = random() < 0.06;
    const touched = random() > 0.1;
    // Mostly their own pieces, as people play, so that boards come to their end.
    const mine = laws.myColor(state, laws.teamOf(state, seat));
    const own = state.b.filter((id) => laws.colorOf(id) === mine);
    const count = touched ? [0, 1, 1, 1, 2, 3][upTo(6)] : 0;
    const p = [];
    for (let i = 0; i < count; i++) {
      const from = random() < 0.6 ? own : state.b;
      const id = from[upTo(from.length)];
      if (!p.includes(id)) p.push(id);
    }
    const st = { p, t: touched, sk: random() < 0.15 };
    const out = isPass ? laws.pass(state, seat, seats) : laws.stroke(state, seat, st, seats);
    const flags = isPass ? 'x' : `${+st.t}${+st.sk}`;
    strokes.push(`${seat} ${p.join('.')} ${flags} ${said(out)}`);
    state = out.s;
    seat = out.next;
    if (out.over) break;
  }
  judged.push({ seats: seats.length, target, round, strokes, last: state });
}

const shots = [];
for (let game = 0; game < +shotGames; game++) {
  const seats = game % 3 === 2 ? [0, 1, 2, 3] : [0, 1];
  let state = laws.init(seats, {}, 1 + game);
  let seat = state.bk;
  let board = laws.RACK.map((piece) => [...piece]);
  const strokes = [];
  for (let turn = 0; turn < 60; turn++) {
    const side = +state.sd[seat];
    let shot;
    while (!shot) {
      const [x, y] = sim.spotFor(random(), side);
      const speed = 300 + random() * 2300;
      // Now and then back toward the shooter.
      const turnBy = (random() - 0.5) * (random() < 0.2 ? 6.2 : 2.6);
      const [dx, dy] = sim.rot(500 + Math.sin(turnBy) * speed, 500 - Math.cos(turnBy) * speed, side);
      if (sim.overlaps(board, x, y)) continue;
      shot = { x, y, vx: Math.round((dx - 500) * 100) / 100, vy: Math.round((dy - 500) * 100) / 100 };
    }
    const run = sim.simulate(board, shot, false);
    const st = { p: run.potted, sk: run.foul, t: run.first != null };
    const out = laws.stroke(state, seat, st, seats);
    const stay = run.board.filter((piece) => out.left.includes(piece[0]));
    board = sim.placeBack(stay, out.left.filter((id) => !stay.some((piece) => piece[0] === id)));
    strokes.push([
      [shot.x, shot.y, shot.vx, shot.vy].join(','), st.p.join('.'), `${+st.t}${+st.sk}`,
      board.map((piece) => piece.join(',')).join(' '), said(out),
    ].join(' / '));
    if (out.newb) board = laws.RACK.map((piece) => [...piece]);
    state = out.s;
    seat = out.next;
    if (out.over) break;
  }
  shots.push({ seats: seats.length, round: 1 + game, strokes });
}
const list = (all) => `[\n${all.map((one) => JSON.stringify(one)).join(',\n')}\n]`;
process.stdout.write(`{"judged": ${list(judged)},\n"shots": ${list(shots)}}\n`);
