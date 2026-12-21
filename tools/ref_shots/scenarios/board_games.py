"""Snakes and ladders, Carrom and Kat: the board, each key moment and the results."""
import contextlib

from capture import scenario

RICH = dict(coins=12_480, gems=36, xp=2_350)


async def snk(p, d, wait=None):
    """Roll the Snakes die with a fixed face (the mock reads window.__snk)."""
    await p.evaluate(f'window.__snk=(window.__snk||[]).concat([{d}])')
    await p.wait_for_selector('#hit.go', timeout=15000)
    await p.click('#hit')
    await p.wait_for_timeout(wait if wait is not None else 1000 + 200 * d + 2600)


async def setpos(p, name, pos):
    """Move a player's pawn in the mock (the newest room they are in) and tell every phone."""
    await p.evaluate("""([name,pos])=>{const db=JSON.parse(localStorage.getItem('mockdb'));
      const x=[...db.players].reverse().find(q=>q.name===name);x.state={...x.state,pos};x.score=pos;
      localStorage.setItem('mockdb',JSON.stringify(db));const v=JSON.stringify({changes:[{table:'room_players',event:'UPDATE',row:x}],n:Math.random()});
      localStorage.setItem('mockchg',v);dispatchEvent(new StorageEvent('storage',{key:'mockchg',newValue:v}))}""", [name, pos])
    await p.wait_for_timeout(600)


@scenario('snakes')
async def snakes_match(s):
    a = await s.player('Ali', **RICH)
    _, (b,) = await s.room('snakes', a, ['Sara'], name='Snakes night')
    await a.evaluate('scrollTo(0, document.body.scrollHeight)')
    await s.shot(a, 'lobby-rules', 'Snakes lobby: rules and board level')
    await a.click('#st')
    await a.wait_for_selector('.skboard')
    await b.wait_for_selector('.skboard', timeout=8000)
    await a.wait_for_timeout(2200)
    await s.shot(a, 'board-your-turn', 'Snakes board, your turn: tap the die')
    await s.shot(b, 'board-their-turn', "Snakes board, other player's turn")
    await a.evaluate('window.__snk=(window.__snk||[]).concat([2])')
    await a.wait_for_selector('#hit.go', timeout=15000)
    await a.click('#hit')
    await s.shot(a, 'die-rolling', 'The die tumbling', wait=350)
    await s.shot(b, 'ladder-climb', 'A ladder climb (2 to 23), seen by the other player', wait=1500)
    await a.wait_for_timeout(2500)
    await snk(b, 6)
    await s.shot(b, 'six-roll-again', 'A six: roll again')
    await snk(b, 2)
    await setpos(a, 'Ali', 12)
    await a.evaluate('window.__snk=(window.__snk||[]).concat([5])')
    await a.wait_for_selector('#hit.go', timeout=15000)
    await a.click('#hit')
    await s.shot(a, 'snake-bite', 'Landing on a snake (17 to 7): the slide down', wait=2600)
    await a.wait_for_timeout(2500)
    await setpos(b, 'Sara', 98)
    await s.shot(b, 'close-to-finish', 'On 98: needs an exact 2', wait=300)
    await b.evaluate('window.__snk=(window.__snk||[]).concat([5])')
    await b.wait_for_selector('#hit.go', timeout=15000)
    await b.click('#hit')
    await s.shot(b, 'exact-roll', 'Overshoot: stays on 98', wait=1500)
    await b.wait_for_timeout(3500)
    await snk(a, 1)
    await snk(b, 2, wait=5200)
    await s.results(b)
    await s.results(a)
    await s.shot(b, 'results-victory', 'Snakes results: Victory')
    await s.shot(a, 'results-defeat', 'Snakes results: Defeat')


@scenario('snakes')
async def snakes_levels(s):
    for lv in ('easy', 'medium', 'hard'):
        a = await s.player(f'Ali{lv}', **RICH)
        async def setup(p, lv=lv):
            await p.click('#rcz')
            await p.wait_for_selector('#rsx')
            with contextlib.suppress(Exception):
                await p.click(f'#rsx [data-k="level"][data-v="{lv}"]', timeout=3000)
            await p.click('#rsv')
            await p.wait_for_timeout(300)
        _, (b,) = await s.room('snakes', a, [f'Sam{lv}'], name=f'{lv.title()} board', setup=setup)
        await a.click('#st')
        await a.wait_for_selector('.skboard')
        await a.wait_for_timeout(2200)
        await a.wait_for_function("!/Starting the game/.test(document.querySelector('#app').innerText)", timeout=15000)
        await s.shot(a, f'board-{lv}', f'Snakes {lv} board', wait=1500)
        await b.close()
        await a.close()


async def be(s, p, email, url):
    """Sign this page in as another player (headless Chrome pauses timers in background pages)."""
    await p.evaluate(f"""(()=>{{const db=JSON.parse(localStorage.mockdb);let u=db.users.find(x=>x.email==='{email}');
      if(!u){{u={{id:crypto.randomUUID(),email:'{email}',password:'secret123',name:'{email.split('@')[0].title()}'}};db.users.push(u);localStorage.mockdb=JSON.stringify(db)}}
      sessionStorage.mockuser=JSON.stringify({{id:u.id,email:u.email,user_metadata:{{name:u.name}}}})}})()""")
    await p.goto(s.base + '#/')
    await p.reload()
    await p.wait_for_timeout(1200)
    await p.goto(s.base + url)
    await p.wait_for_timeout(1200)


@scenario('carrom')
async def carrom_match(s):
    a = await s.player('Ali', **RICH)
    _, (b,) = await s.room('carrom', a, ['Sara'], name='Carrom night')
    await a.evaluate('scrollTo(0, document.body.scrollHeight)')
    await s.shot(a, 'lobby-rules', 'Carrom lobby: singles, rules')
    await a.click('#st')
    await b.bring_to_front()
    await b.wait_for_selector('.cmboard', timeout=10000)
    await b.wait_for_timeout(2500)
    await a.bring_to_front()
    await a.wait_for_selector('.cmboard')
    await a.wait_for_function("!/Waiting for/.test(document.querySelector('#app').innerText)", timeout=15000)
    await a.wait_for_timeout(2500)
    await s.shot(a, 'board-your-turn', 'Carrom board, your turn: striker on your line')
    await s.shot(b, 'board-their-turn', "The other player's phone: board turned to their side")
    await a.bring_to_front()
    await a.evaluate("document.querySelector('#cmpos').value=420; document.querySelector('#cmpos').dispatchEvent(new Event('input'))")
    await a.evaluate('window.GAMES.carrom._test.aim(.42,-88,.85)')
    await s.shot(a, 'aiming', 'Aiming: the guide line shows where the striker meets the discs', wait=250)
    box = await a.evaluate("(()=>{const b=document.querySelector('#cmboard').getBoundingClientRect();return [b.left,b.top,b.width]})()")
    u = box[2] / 1116
    sx, sy = box[0] + (58 + 0.42 * 600 + 200) * u, box[1] + (58 + 860) * u
    await a.mouse.move(sx, sy - 300 * u)
    await a.mouse.down()
    await a.mouse.move(sx - 4 * u, sy - 420 * u, steps=6)
    await a.mouse.up()
    pw = await a.evaluate("(()=>{const r=document.querySelector('#cmpow').getBoundingClientRect();return [r.left+r.width/2,r.top+20,r.height]})()")
    await a.mouse.move(pw[0], pw[1])
    await a.mouse.down()
    await a.mouse.move(pw[0], pw[1] + pw[2] * .8, steps=6)
    await s.shot(a, 'power-pull-back', 'Pulling the power bar back before the shot', wait=120)
    await a.mouse.up()
    await s.shot(a, 'break', 'The break: discs scatter', wait=600)
    await a.wait_for_timeout(5000)
    await s.shot(a, 'after-break', 'After the break: discs settled, turn passes', wait=0)


@scenario('kat')
async def kat_match(s):
    a = await s.player('Ali', **RICH)
    _, (b,) = await s.room('kat', a, ['Sara'], name='Kat night')
    await a.click('#st')
    await a.wait_for_selector('#ktap')
    await b.wait_for_selector('#ktap', timeout=8000)
    await s.shot(a, 'your-turn-banner', 'Kat: the Your turn banner at the start', wait=900)
    await a.wait_for_timeout(2500)
    await s.shot(a, 'board-empty-your-turn', 'Kat: empty board, your turn to place')
    await s.shot(b, 'board-their-turn', "Kat: other player's turn")
    for k, (pl, i) in enumerate([(a, 0), (b, 4), (a, 1), (b, 9), (a, 12), (b, 17)]):
        await pl.bring_to_front()
        await pl.wait_for_timeout(700)
        with contextlib.suppress(Exception):
            await pl.click(f'#ktap [data-i="{i}"]', timeout=5000)
        await pl.wait_for_timeout(1300)
    await s.shot(a, 'board-placing', 'Kat: pieces placed, mid-game', wait=2500)
    r = await a.query_selector('#kresign')
    if r:
        await r.click()
        await a.wait_for_timeout(500)
        await s.shot(a, 'resign-confirm', 'Kat: resign confirmation')
