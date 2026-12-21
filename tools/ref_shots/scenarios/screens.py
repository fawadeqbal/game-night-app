"""Every other screen, with real data behind it: economy, social, competitive, history, modes,
plus loading and error states. Tabs on a screen are found and shot one by one."""
import contextlib
import re

from capture import scenario

RICH = dict(coins=12_480, gems=36, xp=2_350)


def slug(t):
    return re.sub(r'[^a-z]+', '-', t.lower()).strip('-')[:24] or 'tab'


async def sweep(s, p, route, state, desc, *, tabs=True, full=True):
    """Shoot a screen, its whole length, and each of its tabs."""
    await s.open(p, route)
    await p.wait_for_timeout(900)
    await s.shot(p, state, desc)
    if full:
        await s.shot(p, state + '-full', desc + ', whole length', full=True, wait=0)
    if not tabs:
        return
    names = await p.eval_on_selector_all(
        '#app [role="tab"]', 'els => els.filter(e => e.offsetParent).map(e => e.textContent.trim())')
    for k, name in enumerate(names[1:], start=1):  # the first tab is the screen as opened
        with contextlib.suppress(Exception):
            await p.locator('#app [role="tab"]').nth(k).click(timeout=3000)
            await p.wait_for_timeout(800)
            await s.shot(p, f'{state}-{slug(name)}', f'{desc}: {name} tab', wait=0)


async def veteran(s):
    """Ali after a real game against Sara, friends with her, a pending request from Zara."""
    from scenarios.double_six import roll
    a = await s.player('Ali', **RICH)
    zara = await s.player('Zara')

    async def one_roll(p):
        await p.click('#rcz')
        await p.wait_for_selector('#rsx')
        await p.click('#rsx [data-res="1"]')
        await p.click('#rsv')
        await p.wait_for_timeout(300)
    _, (b,) = await s.room('double_six', a, ['Sara'], setup=one_roll)
    await a.click('#st')
    await roll(a, '[6,5]')
    await b.wait_for_selector('#roll', timeout=10000)
    await roll(b, '[3,2]')
    await s.results(a)
    await s.db(a, """(db, me) => {
      const id = n => db.users.find(u => u.name === n).id, at = new Date().toISOString();
      db.friendships.push({id: crypto.randomUUID(), requester_id: me.id, addressee_id: id('Sara'), status: 'accepted', created_at: at, responded_at: at});
      db.friendships.push({id: crypto.randomUUID(), requester_id: id('Zara'), addressee_id: me.id, status: 'pending', created_at: at});
    }""")
    await zara.close()
    return a, b


@scenario('economy')
async def economy(s):
    a = await s.player('Ali', **RICH)
    await sweep(s, a, 'shop', 'shop', 'Locker: Dice tab', tabs=False)
    for t, n in (('theme', 'Boards'), ('frame', 'Frames'), ('title', 'Titles'), ('sound', 'Sounds'),
                 ('stickers', 'Stickers'), ('items', 'Items')):
        await sweep(s, a, 'shop/' + t, 'shop-' + t, 'Shop: ' + n, tabs=False, full=False)
    await sweep(s, a, 'store', 'store', 'Store: coins and gems offers')
    await sweep(s, a, 'stash', 'stash', 'Stash: rewards waiting to be claimed')
    await sweep(s, a, 'activities', 'activities', 'Activities')
    await sweep(s, a, 'calendar', 'calendar', 'Monthly rewards calendar')
    await sweep(s, a, 'lucky', 'lucky', 'Lucky dice')
    await sweep(s, a, 'wallet', 'wallet', 'Wallet and history')
    await sweep(s, a, 'inventory', 'inventory', 'Inventory')
    await sweep(s, a, 'invite', 'invite', 'Invite friends (referrals)')


@scenario('economy')
async def economy_empty(s):
    a = await s.player('Ali')
    for r in ('shop', 'store', 'stash', 'wallet', 'inventory'):
        await sweep(s, a, r, r + '-empty', f'{r.title()} for a new player with no coins', tabs=False, full=False)


@scenario('social')
async def social(s):
    a, b = await veteran(s)
    await a.bring_to_front()
    await sweep(s, a, 'friends', 'friends', 'Friends: list, request waiting, suggestions')
    await sweep(s, a, 'profile', 'profile', 'Your profile')
    sara = await a.evaluate("JSON.parse(localStorage.mockdb).users.find(u=>u.name==='Sara').id")
    await sweep(s, a, 'u/' + sara, 'player-profile', "A friend's profile")
    await sweep(s, a, 'history', 'history', 'Your games (match history)')
    first = await a.query_selector('#app .gitem, #app a[href^="#/game/"]')
    if first:
        await first.click()
        await a.wait_for_timeout(1200)
        await s.shot(a, 'scorecard', 'Scorecard of one game')
        await s.shot(a, 'scorecard-full', 'Scorecard, whole length', full=True, wait=0)
    await sweep(s, a, 'notifications', 'notifications', 'Notification center with items')
    await s.open(a)
    await a.wait_for_timeout(1200)
    await s.shot(a, 'home-after-games', 'Home after playing: continue card, friend request dot')


@scenario('competitive')
async def competitive(s):
    a, _ = await veteran(s)
    await a.bring_to_front()
    await sweep(s, a, 'leaderboard', 'leaderboard', 'Leaderboard')
    await sweep(s, a, 'season', 'season', 'Season and ranked tiers')
    await sweep(s, a, 'clubs', 'clubs', 'Clubs')
    await sweep(s, a, 'tournaments', 'tournaments', 'Tournaments list')
    await sweep(s, a, 'tnew/double_six', 'tournament-new', 'New tournament form', tabs=False)
    await sweep(s, a, 'rooms', 'rooms', 'Your rooms')
    await sweep(s, a, 'open', 'open-rooms', 'Open public rooms')
    await sweep(s, a, 'ranked', 'ranked-setup', 'Ranked match setup', tabs=False)


@scenario('modes')
async def quick_match(s):
    a = await s.player('Ali', **RICH)
    await s.open(a, 'quick')
    await a.wait_for_timeout(900)
    await s.shot(a, 'quick-pick', 'Quick match: pick a game (swipe deck)')
    await s.open(a, 'quick/double_six')
    await a.wait_for_timeout(900)
    await s.shot(a, 'quick-setup', 'Quick match: how to play and the table')
    await s.shot(a, 'quick-setup-full', 'Quick match setup, whole length', full=True, wait=0)
    for m, n in (('coins', 'Coin table'), ('ranked', 'Ranked')):
        with contextlib.suppress(Exception):
            await a.click(f'#sumodes [data-m="{m}"]', timeout=3000)
            await a.wait_for_timeout(700)
            await s.shot(a, f'quick-{m}', f'Quick match with {n} picked')
            await s.shot(a, f'quick-{m}-full', f'Quick match with {n}, whole length', full=True, wait=0)
    with contextlib.suppress(Exception):
        await a.click('#sumodes [data-m="friendly"]', timeout=3000)
    btn = await a.query_selector('#qf')
    if btn:
        await btn.click()
        await a.wait_for_timeout(1500)
        await s.shot(a, 'searching', 'Looking for a player')
        await a.wait_for_timeout(4000)
        await s.shot(a, 'searching-longer', 'Still looking, timer running')


@scenario('modes')
async def vs_computer(s):
    a = await s.player('Ali', **RICH)
    await s.open(a, 'cpu')
    await s.shot(a, 'cpu-pick', 'Vs computer: pick a game (swipe deck)')
    for g in ('double_six', 'snakes', 'carrom', 'kat'):
        await s.open(a, 'cpu/' + g)
        await a.wait_for_selector('#cs')
        await a.wait_for_timeout(700)
        await s.shot(a, f'cpu-setup-{g}', f'Vs computer setup: {g}')
        await a.click('#cs')
        await a.wait_for_timeout(3500)
        await s.shot(a, f'cpu-game-{g}', f'Vs computer: {g} in play')
        await s.open(a)
        with contextlib.suppress(Exception):
            await a.click('text=Leave', timeout=1500)
        await a.wait_for_timeout(600)


@scenario('modes')
async def offline_pass_the_phone(s):
    a = await s.player('Ali', **RICH)
    await s.open(a, 'offline')
    await a.wait_for_timeout(900)
    await s.shot(a, 'offline-setup', 'Offline (one phone passed around): setup')
    await s.shot(a, 'offline-setup-full', 'Offline setup, whole length', full=True, wait=0)


@scenario('states')
async def loading_and_errors(s):
    a = await s.player('Ali', **RICH)
    for route, rx in (('friends', 'friends_list|friend'), ('shop', 'my_progress|profile_cosmetics|shop'),
                      ('history', 'player_games|my_rooms'), ('leaderboard', 'leaderboard'),
                      ('tournaments', 'public_tournaments|tournament'), ('activities', 'activity_list')):
        await a.evaluate(f"sessionStorage.setItem('mockhang', '{rx}')")
        await s.open(a, route)
        await a.wait_for_timeout(700)
        if await a.query_selector('#app .skel, #app .loading, #app [aria-busy="true"]'):
            await s.shot(a, f'{route}-loading', f'{route.title()} while loading (server slow)', wait=0)
        await a.evaluate("sessionStorage.removeItem('mockhang')")
        await a.evaluate(f"sessionStorage.setItem('mockfail', '{rx}')")
        await s.open(a, route)
        await a.wait_for_timeout(1500)
        if await a.evaluate("/try again|couldn.t|went wrong|network|failed/i.test(document.querySelector('#app').innerText)"):
            await s.shot(a, f'{route}-error', f'{route.title()} when the server call fails', wait=0)
        await a.evaluate("sessionStorage.removeItem('mockfail')")
