import json, os, struct, time, urllib.request, uuid, zlib
from playwright.sync_api import sync_playwright, expect

URL, ANON, KEY = os.environ['API_URL'], os.environ['ANON_KEY'], os.environ['SERVICE_ROLE_KEY']
ADMIN = 'http://localhost:8123/admin'

def call(method, path, body=None, token=None, raw=None, kind='application/json'):
    r = urllib.request.Request(URL + path, method=method, data=raw if raw is not None else json.dumps(body).encode() if body is not None else None)
    r.add_header('apikey', ANON if token else KEY)
    r.add_header('authorization', 'Bearer ' + (token or KEY))
    r.add_header('content-type', kind)
    try:
        t = urllib.request.urlopen(r).read()
    except urllib.error.HTTPError as e:
        raise RuntimeError(f'{method} {path}: {e.code} {e.read()[:300]}')
    return json.loads(t) if t else None

def person(name):
    mail, pw = uuid.uuid4().hex[:12] + '@example.com', uuid.uuid4().hex
    call('POST', '/auth/v1/admin/users', {'email': mail, 'password': pw, 'email_confirm': True, 'user_metadata': {'name': name}})
    s = call('POST', '/auth/v1/token?grant_type=password', {'email': mail, 'password': pw})
    rpc(s, 'claim_profile', soft=True)
    return s

def rpc(s, fn, args=None, soft=False):
    try:
        return call('POST', '/rest/v1/rpc/' + fn, args or {}, s['access_token'])
    except RuntimeError as e:
        if soft: return None
        raise

def hire(s, role):
    r = call('GET', '/rest/v1/admin_roles?key=eq.' + role)[0]['id']
    call('POST', '/rest/v1/admin_staff', {'user_id': s['user']['id'], 'role_id': r})

def png(w, h, f):
    rows = b''.join(b'\0' + b''.join(bytes(f(x, y)) for x in range(w)) for y in range(h))
    c = lambda t, d: struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d))
    return b'\x89PNG\r\n\x1a\n' + c(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0)) + c(b'IDAT', zlib.compress(rows)) + c(b'IEND', b'')

ali, zara, bilal = person('Ali Raza'), person('Zara Khan'), person('Bilal Ahmed')
sara, omar, vera = person('Sara Malik'), person('Omar Sheikh'), person('Vera Noor')
hire(sara, 'support'); hire(omar, 'moderator'); hire(vera, 'viewer')

def opened(s, topic, subject, body, files=()):
    return rpc(s, 'support_open', {'p_topic': topic, 'p_subject': subject, 'p_body': body, 'p_files': list(files), 'p_request': str(uuid.uuid4())})
def wrote(s, id, body):
    rpc(s, 'support_reply', {'p_id': id, 'p_body': body, 'p_files': [], 'p_request': str(uuid.uuid4())})

pic = f"{ali['user']['id']}/{uuid.uuid4()}.png"
call('POST', '/storage/v1/object/support/' + pic, token=ali['access_token'], kind='image/png',
     raw=png(180, 320, lambda x, y: (240, 190, 60) if (x // 30 + y // 40) % 2 and 60 < y < 260 else (24, 60, 92)))
t2 = opened(bilal, 'bug', 'Carrom board stays black', 'After the update the board is black, only the coins show.')
t3 = opened(zara, 'account', 'میرا نام بدلنا ہے', 'میں اپنا نام بدلنا چاہتی ہوں، کیسے کروں؟')
t1 = opened(ali, 'coins', 'Coins missing after a game', 'I won a Snakes game but my 500 coins are not there.', [pic])

problems = []
with sync_playwright() as p:
    b = p.chromium.launch(executable_path=os.environ['CHROME'])
    def sit(s, **kw):
        c = b.new_context(viewport=kw.get('size', {'width': 1360, 'height': 900}), color_scheme=kw.get('scheme', 'light'), device_scale_factor=2)
        session = json.dumps({k: s[k] for k in ('access_token', 'refresh_token', 'expires_in', 'expires_at', 'token_type', 'user')})
        c.add_init_script(f"localStorage.getItem('gn-admin-auth') || localStorage.setItem('gn-admin-auth', {json.dumps(session)})")
        page = c.new_page()
        page.on('pageerror', lambda e: problems.append(str(e)))
        page.on('console', lambda m: problems.append(m.text) if m.type == 'error' else None)
        return page
    shot = lambda page, name: page.screenshot(path=f'shots/{name}.png')
    ok = lambda what: print('ok:', what, flush=True)
    last = None
    try:
        page = last = sit(sara)
        page.goto(ADMIN + '/support/')
        expect(page.get_by_text('Coins missing after a game')).to_be_visible(timeout=20000)
        page.wait_for_timeout(2500)
        shot(page, 'staff-1-list')
        t4 = opened(zara, 'game', 'Room closed by itself', 'We were playing Ludo and the room closed.')
        expect(page.get_by_text('Room closed by itself')).to_be_visible(timeout=8000); ok('a new ticket shows by itself')
        page.get_by_text('Coins missing after a game').click()
        expect(page.get_by_text('I won a Snakes game')).to_be_visible(timeout=10000)
        expect(page.locator('img[src*="/sign/support/"]')).to_be_visible(timeout=10000); ok('the picture opens')
        rpc(ali, 'support_ticket', {'p_id': t1})
        page.get_by_role('button', name='Take this ticket').click()
        expect(page.get_by_text('Sara Malik took this ticket')).to_be_visible(timeout=8000); ok('take it')
        page.get_by_label('Your answer').fill('Sorry about that! Do you remember about what time you played?')
        page.get_by_role('button', name='Send', exact=True).click()
        expect(page.get_by_role('log').get_by_text('about what time you played')).to_be_visible(timeout=8000); ok('answer')
        wrote(ali, t1, 'Around 9 last night, with Zara.')
        expect(page.get_by_text('Around 9 last night')).to_be_visible(timeout=8000); ok('the player\'s answer comes in live')
        page.get_by_text('Note for the team', exact=True).click()
        page.get_by_label('Note for the team').fill('The game ended at 21:04. The reward never arrived.')
        page.locator('input[type=file]').set_input_files({'name': 'a.png', 'mimeType': 'image/png', 'buffer': png(200, 120, lambda x, y: (200, 220, 240) if y % 20 < 14 else (90, 110, 140))})
        page.wait_for_timeout(500)
        page.get_by_role('button', name='Save note').click()
        expect(page.get_by_text('wrote a note')).to_be_visible(timeout=10000); ok('a note with a picture')
        assert 'reward never arrived' not in json.dumps(rpc(ali, 'support_ticket', {'p_id': t1})); ok('the player does not get the note')
        page.get_by_label('Priority').select_option('high')
        expect(page.get_by_text('High priority')).to_be_visible(timeout=8000)
        page.get_by_label('Assigned to').select_option(label='Omar Sheikh (Moderator)')
        expect(page.get_by_text('Given to Omar Sheikh by Sara Malik')).to_be_visible(timeout=8000); ok('give it to someone')
        page.get_by_text('Answer the player', exact=True).click()
        page.get_by_label('Your answer').fill('Found it. The 500 coins are back in your wallet. Can you check?')
        page.wait_for_timeout(700)
        shot(page, 'staff-2-ticket')
        page.get_by_role('button', name='Send', exact=True).click()
        expect(page.get_by_role('log').get_by_text('500 coins are back')).to_be_visible(timeout=8000)
        rpc(ali, 'support_ticket', {'p_id': t1})
        expect(page.get_by_text('Seen by the player')).to_be_visible(timeout=8000); ok('seen by the player')

        # Someone who sees and answers, but assigns and closes nothing.
        mod = last = sit(omar)
        mod.goto(ADMIN + f'/support/view/?id={t2}')
        expect(mod.get_by_role('button', name='Take this ticket')).to_be_visible(timeout=20000)
        assert mod.get_by_role('button', name='Resolve').count() == 0 and mod.locator('select').count() == 0; ok('a moderator has no resolve, assign or priority')
        mod.wait_for_timeout(1000); shot(mod, 'staff-3-moderator')
        look = last = sit(vera)
        look.goto(ADMIN + f'/support/view/?id={t2}')
        expect(look.get_by_text('Your role can read tickets')).to_be_visible(timeout=20000)
        assert look.locator('textarea').count() == 0; ok('a viewer only reads')
        look.wait_for_timeout(500); shot(look, 'staff-4-viewer')

        last = page
        page.get_by_role('button', name='Resolve', exact=True).click()
        page.wait_for_timeout(500); shot(page, 'staff-5-resolve')
        page.get_by_role('dialog').get_by_role('button', name='Resolve').click()
        expect(page.get_by_text('Marked as solved by Sara Malik')).to_be_visible(timeout=8000); ok('resolve')
        assert rpc(ali, 'support_ticket', {'p_id': t1})['status'] == 'resolved'
        wrote(ali, t1, 'Thank you! One more thing.')
        expect(page.get_by_text('Opened again by the player')).to_be_visible(timeout=8000); ok('writing again opens it')
        page.get_by_role('button', name='Close', exact=True).click()
        page.get_by_role('dialog').get_by_role('button', name='Close', exact=True).last.click()
        expect(page.get_by_text('This ticket is closed')).to_be_visible(timeout=8000); ok('close')

        dark = last = sit(sara, scheme='dark', size={'width': 390, 'height': 844})
        dark.goto(ADMIN + f'/support/view/?id={t3}')
        expect(dark.get_by_text('میں اپنا نام')).to_be_visible(timeout=20000)
        dark.wait_for_timeout(800); shot(dark, 'staff-6-phone')
        assert dark.evaluate('document.documentElement.scrollWidth') <= 390, 'too wide on a phone'
        dark.goto(ADMIN + '/support/'); expect(dark.get_by_text('Carrom board stays black')).to_be_visible(timeout=20000)
        dark.wait_for_timeout(800); shot(dark, 'staff-7-phone-list')
        roles = last = sit(sara)
        ok('done')
    except BaseException as e:
        print('FAILED', e)
        if last: shot(last, 'failed')
        raise
    finally:
        print('problems:', *problems[:20], sep='\n  ')

