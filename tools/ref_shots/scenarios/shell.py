"""Sign-in, home, menu, settings, notifications and other app-wide screens."""
from capture import scenario

RICH = dict(coins=12_480, gems=36, xp=2_350)


@scenario('auth')
async def sign_in(s):
    p = await s.page()
    await s.open(p)
    await p.wait_for_selector('#af')
    await s.shot(p, 'email', 'Sign-in: email field, Send me a code, Play as guest')
    await p.fill('#ae', 'not-an-email')
    await p.click('#ab')
    await s.shot(p, 'email-invalid', 'Sign-in: invalid email error')
    await p.fill('#ae', 'ali@example.com')
    await p.click('#ab')
    await p.wait_for_selector('#ac')
    await s.shot(p, 'code', 'Check your email: code entry')
    await p.fill('#ac', '999999')
    await p.press('#ac', 'Enter')
    await p.wait_for_function("/invalid|expired|wrong/i.test(document.querySelector('#cx')?.textContent || '')")
    await s.shot(p, 'code-wrong', 'Wrong or expired code error')
    await p.fill('#ac', '123456')
    await p.wait_for_selector('#nmn')
    await s.shot(p, 'name', 'New player: choose your name')
    await p.click('#nmb')
    await s.shot(p, 'name-empty', 'Name step: empty name error')


@scenario('auth')
async def guest(s):
    p = await s.page()
    await s.open(p)
    await p.wait_for_selector('#gb')
    await p.click('#gb')
    await p.wait_for_timeout(2000)
    await s.shot(p, 'guest-welcome', 'Guest signed in: first screen')
    await s.open(p, 'save')
    await s.shot(p, 'guest-save', 'Guest: save your progress')


@scenario('home')
async def home(s):
    p = await s.player('Ali')
    await s.shot(p, 'new-player', 'Home for a brand-new player (empty wallet, level 1)')
    await s.seed(p, **RICH)
    await p.reload()
    await p.wait_for_timeout(1500)
    await s.shot(p, 'rich-player', 'Home with coins, gems and a higher level')
    await p.click('#mnu')
    await p.wait_for_timeout(700)
    await s.shot(p, 'menu', 'Menu sheet: every place in the game, grouped')
    await s.shot(p, 'menu-full', 'Menu sheet, whole length', full=True)


@scenario('home')
async def settings(s):
    p = await s.player('Ali', **RICH, route='settings')
    await s.shot(p, 'settings', 'Settings')
    await s.shot(p, 'settings-full', 'Settings, whole length', full=True)
    await s.open(p, 'fair')
    await p.wait_for_timeout(800)
    await s.shot(p, 'fair-dice', 'Fair dice check')
    await s.open(p, 'notifications')
    await p.wait_for_timeout(800)
    await s.shot(p, 'notifications-empty', 'Notification center, nothing yet')


@scenario('home')
async def offline(s):
    p = await s.player('Ali', **RICH)
    await s.ctx.set_offline(True)
    await p.evaluate("window.dispatchEvent(new Event('offline'))")
    await p.wait_for_timeout(800)
    await s.shot(p, 'offline-home', 'Home while the phone is offline')
    await s.open(p, 'offline')
    await s.shot(p, 'offline-page', 'Offline game page (pass the phone)')
