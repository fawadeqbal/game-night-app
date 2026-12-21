# Reference screenshots of the web app (plan task F0.3)

`capture.py` drives the real web app in Chrome against its in-browser mock backend
(`ludo-game/tests/mock-supabase.js`), steps through every screen and state, and saves a
screenshot of each in 6 variants: 3 phone sizes, light and dark, and 3 boards.
The Flutter app is checked against these shots (golden tests, at most 1% difference).

## Run

Needs Python 3, `pip install playwright pillow`, and Google Chrome.

```
git clone https://github.com/fawadeqbal/ludo-game ../ludo-game
python3 tools/ref_shots/capture.py --web ../ludo-game            # all states, all variants (about 8 min)
python3 tools/ref_shots/capture.py --web ../ludo-game --only snakes --variants base,dark
```

Output goes to `test/reference/<variant>/<area>/<state>.png`, with `test/reference/INDEX.md`
listing every state and what it shows. The browser clock is fixed (Fri 18 Dec 2026, 20:30 PKT),
so dates and countdowns are the same on every run.

## Adding a state

Scenarios live in `scenarios/`, one module per area. A scenario is an `async def` decorated
with `@scenario('<area>')` that drives the app through `s` (a `Session`):

- `s.player(name, coins=, gems=, xp=, route=)`: a signed-up player on a new page, wallet seeded.
- `s.room(game, host, ['Sara'])`: host creates a room and the guests join by code.
- `s.shot(page, 'state-name', 'What it shows')`: saves the shot and adds it to the index.
- `s.db(page, js)`: change the mock database directly, for states that are slow to reach.
- `s.results(page)`: wait for the results screen.

Each state name is unique within its area. Keep shots deterministic: fixed dice
(`window.__force`, `window.__snk`), seeded data and fixed waits.

## Known gaps

- Tournament brackets, match lobbies, super over and champion screens: need a seeded tournament.
- Clubs with members, a season with standings, the monthly calendar (the mock has no data or RPC for them yet).
- Error states: most screens show a toast rather than an error page, so only loading placeholders are captured.
- The Carrom and Kat results screens (games are long to play through; the Double six and Snakes results cover the shared layout).
