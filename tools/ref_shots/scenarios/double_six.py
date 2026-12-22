"""Rooms, lobby and the Double six dice game, from creating a room to the results."""
from capture import scenario


async def three_rolls(p):
    await p.click('#rcz')
    await p.wait_for_selector('#rsx')
    await p.click('#rsx [data-res="3"]')
    await p.click('#rsv')
    await p.wait_for_timeout(300)


async def roll(p, dice, wait=1700):
    """Roll with the dice fixed (the mock takes them from window.__force)."""
    await p.bring_to_front()
    await p.evaluate(f'window.__force.push(...{dice})')
    await p.wait_for_selector('#roll:not([disabled])', timeout=20000)
    await p.click('#roll')
    await p.wait_for_timeout(wait)


@scenario('room')
async def new_room(s):
    a = await s.player('Ali', coins=12_480, gems=36)
    await s.open(a, 'play')
    await a.wait_for_timeout(800)
    await s.shot(a, 'choose-game', 'Choose a game: swipe pager, Double six first')
    await s.open(a, 'new/double_six')
    await a.wait_for_selector('#nf')
    await s.shot(a, 'new-room', 'New room: game, name, who can join, play for')
    await s.shot(a, 'new-room-full', 'New room, whole length', full=True)
    if await a.query_selector('#rcz'):
        await a.click('#rcz')
        await a.wait_for_selector('#rsx')
        await s.shot(a, 'rules-sheet', 'Rules pop-up for Double six')
        await a.keyboard.press('Escape')
        await a.wait_for_timeout(400)
    coin = await a.query_selector('[data-m="coins"], .sum[data-m="coins"]')
    if coin:
        await coin.click()
        await a.wait_for_timeout(600)
        await s.shot(a, 'new-room-coins', 'New room with Coin table picked: entry choices')
    for g in ('snakes', 'carrom', 'kat'):
        await s.open(a, 'new/' + g)
        await a.wait_for_selector('#nf')
        await s.shot(a, f'new-room-{g}', f'New room for {g}')


@scenario('room')
async def lobby(s):
    a = await s.player('Ali', coins=12_480, gems=36)
    code, _ = await s.room('double_six', a)
    await s.shot(a, 'lobby-alone', 'Lobby: host alone, invite code and link')
    await s.shot(a, 'lobby-alone-full', 'Lobby alone, whole length', full=True)
    q = await s.player('Sara')
    await q.goto(s.base + '#/join/' + code)
    await q.wait_for_selector('#jb')
    await s.shot(q, 'join-invite', 'Joining from an invite link: room preview')
    await q.click('#jb')
    await q.wait_for_selector('.codebig')
    await a.wait_for_function("document.querySelectorAll('.plist li:not(.ghost)').length===2", timeout=8000)
    await s.shot(a, 'lobby-two-host', 'Lobby with two players, host view (Start)')
    await s.shot(q, 'lobby-two-guest', 'Lobby with two players, guest view (waiting for host)')
    if await a.query_selector('#lrcz'):
        await a.click('#lrcz')
        await a.wait_for_selector('#rsx')
        await s.shot(a, 'lobby-rules', 'Lobby: change the rules')
        await a.keyboard.press('Escape')


@scenario('double-six')
async def match(s):
    a = await s.player('Ali', coins=12_480, gems=36)
    _, (b,) = await s.room('double_six', a, ['Sara'], setup=three_rolls)
    await a.click('#st')
    await a.wait_for_selector('#roll')
    await b.wait_for_selector('.wait', timeout=8000)
    await a.wait_for_timeout(2300)
    await s.shot(a, 'your-turn', 'Your turn: Roll button live, scores at the top')
    await s.shot(b, 'their-turn', "Other player's turn: watching the roll")
    await roll(a, '[6,6]', wait=0)
    await s.shot(a, 'rolling', 'Dice in the air', wait=300)
    await a.wait_for_timeout(1500)
    await s.shot(a, 'double-six-warning', 'Rolled a double six: chase warning')
    await s.shot(b, 'watching-double-six', 'The other player sees the double six')
    await roll(a, '[6,6]')
    await roll(a, '[6,3]')
    await s.shot(a, 'chained-result', 'A chain of rolls adds up')
    await roll(a, '[6,6]')
    await roll(a, '[6,6]')
    await roll(a, '[6,6]', wait=1500)
    await s.shot(a, 'cancelled', 'Three double sixes: the turn is cancelled (stamp)')
    await s.shot(b, 'cancelled-watching', 'Cancel stamp seen by the other player')
    await a.wait_for_timeout(400)
    await roll(a, '[2,1]')
    await b.wait_for_selector('#roll', timeout=8000)
    await b.wait_for_timeout(2500)
    await s.shot(b, 'turn-switch', 'Turn passes to the next player')
    await roll(b, '[5,4]')
    await roll(b, '[6,6]')
    await roll(b, '[3,3]')
    await roll(b, '[1,1]')
    await s.results(a)
    await s.results(b)
    await s.shot(a, 'results-victory', 'Results: Victory (winner, rewards, level up)')
    await s.shot(b, 'results-defeat', 'Results: Defeat')
    await s.shot(a, 'results-victory-full', 'Results, whole length (rewards, rematch, earlier games)', full=True)
    await s.shot(b, 'results-defeat-full', 'Defeat, whole length', full=True)
    rm = await b.query_selector('#rm, [data-act="rematch"], button:has-text("Rematch")')
    if rm:
        await rm.click()
        await a.wait_for_timeout(1500)
        await s.shot(a, 'rematch-asked', 'The other player asked for a rematch')


@scenario('double-six')
async def emotes_and_chat(s):
    a = await s.player('Ali', coins=12_480, gems=36)
    _, (b,) = await s.room('double_six', a, ['Sara'])
    await a.click('#st')
    await a.wait_for_selector('#roll')
    await a.wait_for_timeout(2300)
    for sel, state, desc in (('#emo, .emob, [data-act="emote"]', 'emote-picker', 'Emote picker open in the game'),
                             ('#chatb, .chatb, [data-act="chat"]', 'chat-sheet', 'Room chat sheet in the game')):
        el = await a.query_selector(sel)
        if el:
            await el.click()
            await a.wait_for_timeout(700)
            await s.shot(a, state, desc)
            await a.keyboard.press('Escape')
            await a.wait_for_timeout(400)
    if await a.query_selector('#gmn'):
        await a.click('#gmn')
        await a.wait_for_timeout(600)
        await s.shot(a, 'game-menu', 'In-game menu')


@scenario('chat')
async def room_chat(s):
    a = await s.player('Ali', coins=12_480, gems=36)
    _, (b,) = await s.room('double_six', a, ['Sara'], setup=three_rolls)

    async def says(page, text):
        await page.fill('#chati', text)
        await page.click('#chatf .btn')
        await page.wait_for_timeout(250)

    for page in (b, a):
        await page.click('[data-a=chat]')
        await page.wait_for_selector('#chatf')
    await s.shot(a, 'chat-empty', 'Room chat with no messages yet')
    await a.click('#stkt')
    await s.shot(a, 'chat-stickers', 'Room chat with the stickers open')
    await a.click('#stkt')
    await says(b, 'Ready when you are')
    await says(b, 'Winner buys the chai, and the loser makes it')
    await says(a, 'Deal!')
    await a.click('.emotes [data-e="🔥"]')
    await b.click('#stkt')
    await b.click('#stks [data-s=lucky]')
    await s.shot(a, 'chat', 'Room chat: texts, an emoji and a sticker', wait=3500)
    await a.keyboard.press('Escape')
    await says(b, 'Good luck')
    await s.shot(a, 'lobby-new-message', 'Lobby: a message in the strip, counted on the chat button', wait=300)
    await a.wait_for_timeout(5000)
    await b.keyboard.press('Escape')
    await a.click('#st')
    await a.wait_for_selector('#gem')
    await b.wait_for_selector('#gem', timeout=8000)
    await a.wait_for_timeout(2500)
    await a.click('#gem')
    await a.wait_for_selector('.emop')
    await s.shot(a, 'emotes', 'Quick emotes during a game')
    await a.click('.emop [data-e=e_fire]')
    await s.shot(a, 'emote-sent', 'Your emote in the room strip', wait=300)
    await s.shot(b, 'emote-got', "Someone's emote in the room strip", wait=0)
