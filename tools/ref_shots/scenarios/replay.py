"""Games played back on their board, and the clip mode. The games themselves are written next to the pictures
(`replay_games.json`), so the Flutter tests play back exactly what the web did."""
import json, os

from capture import scenario

RICH = dict(coins=12_480, gems=36, xp=2_350)
RULES = {
    'double_six': {'dice': 2, 'results': 3, 'timer': 0},
    'snakes': {'level': 'easy', 'timer': 0},
    'kat': {'v': 6, 'timer': 0},
    'carrom': {'players': 2, 'to': 0, 'timer': 0},
}
# How far in to stop for the picture.
PAUSE_AT = {'double_six': 4, 'snakes': 9, 'kat': 10, 'carrom': 5}

# Both players' calls to the stand-in backend, with chance that is the same every time.
PLAY = r"""async ([game, rules]) => {
  let seed = 7; const chance = Math.random;
  Math.random = () => { seed = (seed * 16807) % 2147483647; return seed / 2147483647; };
  const c = window.supabase.createClient(), db = () => JSON.parse(localStorage.getItem('mockdb'));
  const me = JSON.parse(sessionStorage.getItem('mockuser'));
  const U = ['Ali', 'Sara'].map(n => db().users.find(u => u.name === n)).map(u => ({id: u.id, email: u.email, user_metadata: {name: u.name}}));
  const as = u => sessionStorage.setItem('mockuser', JSON.stringify(u));
  const rpc = async (u, n, a) => { as(u); const r = await c.rpc(n, a); if (r.error) throw new Error(n + ': ' + r.error.message); return r.data; };
  const code = await rpc(U[0], 'room_create', {p_game: game, p_name: 'Friday night', p_rules: rules});
  await rpc(U[1], 'room_join', {p_code: code});
  const id = db().rooms.find(r => r.code === code).id;
  await rpc(U[0], 'room_start', {p_room: id});
  for (const u of U) await rpc(u, 'room_loaded', {p_room: id});
  const room = () => db().rooms.find(r => r.id === id), who = () => U.find(u => u.id === db().players.find(p => p.room_id === id && p.seat === room().turn_seat).user_id);
  for (let n = 0; n < 900 && room().status === 'playing'; n++) {
    const u = who(), r = room();
    if (game === 'kat') {
      const K = GAMES.kat, last = db().events.filter(e => e.room_id === id && e.round === r.round && e.kind === 'roll').pop();
      const pos = K.posOf({room: r, last: last || null}), ms = K.engine.moves(K.clean(r.rules), pos);
      await rpc(u, 'kat_move', {p_room: id, p_move: ms[Math.floor(Math.random() * ms.length)]});
    } else if (game === 'carrom') {
      const C = GAMES.carrom, S = C.sim, st = r.state, seats = db().players.filter(p => p.room_id === id).map(p => p.seat), seat = r.turn_seat;
      const shot = await C.local.botShot(r, db().players.filter(p => p.room_id === id), {seat}, .8);
      const res = S.simulate(st.pos, shot, false), out = S.settle(st, seat, seats, st.pos, res, +st.sd[seat]);
      await rpc(u, 'carrom_shot', {p_room: id, p_shot: {...shot, from: st.f || 0, p: out.st.p, sk: out.st.sk, t: out.st.t, bh: out.st.bh, board: out.board}});
    } else await rpc(u, game === 'snakes' ? 'snakes_roll' : 'dice_roll', {p_room: id});
  }
  as(me); Math.random = chance;
  if (room().status !== 'finished') throw new Error('the game did not finish');
  const saved = db().results.filter(g => g.room_id === id).pop();
  return (await c.rpc('game_card', {p_id: saved.id})).data;
}"""


async def _wait(p, js, timeout=60000):
    await p.wait_for_function(js, timeout=timeout)


def _replay(game):
    async def run(s):
        await s.player('Sara')
        a = await s.player('Ali', **RICH)
        saved = await a.evaluate(PLAY, [game, RULES[game]])
        if s.v.name == 'base':
            path = os.path.join(s.out, 'replay_games.json')
            os.makedirs(s.out, exist_ok=True)
            games = json.load(open(path)) if os.path.exists(path) else {}
            games[game] = saved
            json.dump(games, open(path, 'w'), separators=(',', ':'), sort_keys=True)
        await s.open(a, 'replay/' + saved['id'])
        await _wait(a, "!!document.querySelector('#rpbar [data-sp=fast]')")
        await a.click('#rpbar [data-sp="fast"]')
        await _wait(a, f"parseInt(document.querySelector('#rpbar .rpn').textContent) >= {PAUSE_AT[game]}")
        await a.click('#rpbar [data-rp="toggle"]')
        name = game.replace('_', '-')
        await s.shot(a, f'{name}-paused', f'Replay of {game}, paused after some moves', wait=6000)
        if game != 'double_six':
            return
        await a.click('#rpbar [data-rp="toggle"]')
        await _wait(a, "!!document.querySelector('#rpbar .rpend')", 240000)
        await s.shot(a, 'over', 'Replay, at its end', wait=2500)
        await s.open(a, 'clip/' + saved['id'])
        await _wait(a, "!!document.querySelector('#clgo')")
        await a.click('.rpspc [data-sp="fast"]')
        await s.shot(a, 'clip-setup', 'Share a clip: speed and how to record the screen')
        await a.click('#clgo')
        await _wait(a, "document.querySelector('.clipcd')?.textContent === '2'")
        await s.shot(a, 'clip-countdown', 'Clip: counting down before it plays', wait=600)
        await _wait(a, "!document.querySelector('.clipcd')")
        await s.shot(a, 'clip-playing', 'Clip: the first rolls, with nothing to press', wait=2600)
        await _wait(a, "!!document.querySelector('.clipdone')", 120000)
        await s.shot(a, 'clip-done', 'Clip: over, stop the recording', wait=600)
        await s.db(a, "db => db.results.forEach(g => { g.moves = null; g.game = 'carrom'; })")
        await s.open(a, 'replay/' + saved['id'])
        await s.shot(a, 'not-available', 'A game that has no saved moves', wait=900)
    run.__name__ = f'replay_{game}'
    return run


for _game in RULES:
    scenario('replay')(_replay(_game))
