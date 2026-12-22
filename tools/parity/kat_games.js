// Plays random games of Kat with the web app's rules and writes them down, for
// packages/game_engines/test/kat/kat_web_test.dart to play again.
//
//   node tools/parity/kat_games.js ../ludo-game \
//     > packages/game_engines/test/kat/web_games.json
//
// A game is its rules, its moves ("from.to.taken") with the number of moves
// that were possible before each, and the last board.
const path = require('path');

global.window = global;
require(path.resolve(process.argv[2], 'js/games/kat.js'));
const engine = window.GAMES.kat.engine;

let seed = 11;
const random = () => (seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648;
const pick = (all) => all[Math.floor(random() * all.length)];

const games = [];
for (const v of [3, 6, 9, 12]) {
  for (const take of ['protect', 'always', 'strict']) {
    for (const dbl of [1, 2]) {
      for (const fly of [true, false]) {
        const rules = engine.clean({ v, take, dbl, fly, quiet: pick([0, 30, 50]), timer: 30 });
        const seen = {};
        const moves = [];
        let at = engine.start(rules);
        let played;
        for (let turn = 0; turn < 300; turn++) {
          const all = engine.moves(rules, at);
          const move = pick(all);
          played = engine.play(rules, at, move, seen);
          moves.push(`${[move.f, move.t, ...(move.x || [])].join('.')}/${all.length}`);
          if (played.key) seen[played.key] = (seen[played.key] || 0) + 1;
          at = played.p;
          if (played.end) break;
        }
        games.push({
          rules,
          moves: moves.join(' '),
          last: at,
          end: played.end || null,
          win: played.win || 0,
        });
      }
    }
  }
}
process.stdout.write(`[\n${games.map((game) => JSON.stringify(game)).join(',\n')}\n]\n`);
