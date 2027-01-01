import sys, re
from playwright.sync_api import sync_playwright
O='/tmp/out'; U='https://gamenight.fawadiqbal.dev/'
log=open(O+'/log.txt','w')
def say(*a): print(*a, file=log, flush=True)
with sync_playwright() as p:
    b=p.chromium.launch(channel='chrome'); c=b.new_context(viewport={'width':390,'height':844}, device_scale_factor=2); g=c.new_page()
    g.on('console', lambda m: m.type in ('error','warning') and say('CONSOLE', m.type, m.text[:300]))
    g.on('pageerror', lambda e: say('PAGEERROR', str(e)[:300]))
    g.on('response', lambda r: r.status>=400 and say('HTTP', r.status, r.url.split('?')[0]))
    def semantics():
        g.wait_for_selector('flt-semantics-placeholder', state='attached', timeout=60000); g.wait_for_timeout(2500)
        g.evaluate("document.querySelector('flt-semantics-placeholder').click()"); g.wait_for_timeout(800)
    def labels():
        return g.evaluate("""() => [...document.querySelectorAll('flt-semantics')].map(e => { const r=e.getBoundingClientRect(); return [e.getAttribute('role')||'', (e.getAttribute('aria-label')||(e.children.length?'':e.textContent)||'').slice(0,90), Math.round(r.x+r.width/2), Math.round(r.y+r.height/2), Math.round(r.width), Math.round(r.height)] }).filter(x=>x[1])""")
    def tap(rx):
        for l in labels():
            if re.search(rx, l[1], re.I): g.mouse.click(l[2], l[3]); g.wait_for_timeout(900); say('tap', l); return True
        say('NOT FOUND', rx); return False
    shot=lambda n: g.screenshot(path=f'{O}/{n}.png')
    g.goto(U+'#/offline/tic_tac_toe'); semantics(); shot('1_setup'); say(labels())
    tap('start game'); g.wait_for_timeout(2500); shot('2_board'); L=labels(); say(L)
    bd=[l for l in L if 60<l[4]<160 and abs(l[4]-l[5])<12]
    bd=sorted(bd, key=lambda l:(l[3],l[2])); say('cells', len(bd), bd)
    if len(bd)>=9:
        bd=bd[:9]
        for i,k in enumerate([0,3,1,4,2]):
            g.mouse.click(bd[k][2], bd[k][3]); g.wait_for_timeout(1500)
            if i==3: shot('3_four_marks')
        shot('4_won'); g.wait_for_timeout(4000); shot('5_result'); say(labels())
    g.goto(U+'?b#/offline/ludo'); semantics(); tap('start game'); g.wait_for_timeout(2500); shot('6_ludo'); say(labels()[:15])
    b.close()
say('done')
