// Keeps the app in the browser, so it opens at once and without a connection.
// A newer build is downloaded while the last one is played, and opens the next
// time. `tool/web_build.py` fills in what this build has. Its files never change,
// so what is kept is never asked for again.
const FILES = '__FILES__';
const ENGINE = '__ENGINE__';
const KEPT = 'game-night-files';
const PAGE = 'game-night-page';
// A build that isn't complete yet. The worker of the last one tidies `KEPT`.
const NEXT = 'game-night-next';
// The print of every file in `FILES`, by its name there, and the names of those
// that everybody needs.
const PRINTS = __PRINTS__;
const NEEDED = __NEEDED__;

const root = new URL('./', self.location).href;
const ownPage = `${root}?${FILES}`;
const ownPrints = `${root}?prints`;
const isForGood = (url) => ['v/', 'engine/', 'db/'].some((folder) => url.startsWith(root + folder));

// The admin panel and the files of the old web app share the address with the game.
const isGame = (url) => [root, root + 'index.html'].includes(url.split(/[?#]/)[0]);

self.addEventListener('install', (event) => event.waitUntil((async () => {
  // First, so a server that has moved on again costs nothing more.
  const page = await fetch(root, { cache: 'no-store' });
  if (!page.ok || !(await page.clone().text()).includes(FILES)) throw new Error('Another build');
  await prepare();
  await (await caches.open(PAGE)).put(ownPage, page);
  await self.skipWaiting();
})()));

// Gets what this browser used of the last build, and what is new for everybody.
// A file that is still the same is copied.
async function prepare() {
  const [kept, next, pages] = await Promise.all([KEPT, NEXT, PAGE].map((name) => caches.open(name)));
  for (const { url } of await next.keys()) if (!url.startsWith(root + FILES)) await next.delete(url);
  const last = await pages.match(ownPrints).then((answer) => answer?.json());
  const urls = (await kept.keys()).map(({ url }) => url).filter((url) => url.startsWith(`${root}v/`));
  const used = new Set(urls.map((url) => url.slice(root.length).split('/').slice(2).join('/')));
  // The first visit: the page is getting everything itself.
  if (!urls.some((url) => !url.startsWith(root + FILES))) return;
  const same = Object.fromEntries(Object.entries(last?.prints ?? {}).map(([name, print]) => [print, last.files + name]));
  for (const [name, print] of Object.entries(PRINTS)) {
    const url = root + FILES + name;
    if (!used.has(name) && !NEEDED.includes(name)) continue;
    // Without the last prints the page knows better which pictures are new.
    if (!last && isHeavy(name)) continue;
    if (await next.match(url) || await kept.match(url)) continue;
    const old = same[print] && await kept.match(root + same[print]);
    const answer = old || await fetch(url, { priority: 'low' });
    if (!answer.ok) throw new Error(`${answer.status} ${url}`);
    await next.put(url, answer);
  }
}

const isHeavy = (name) => /\.(webp|wav)$/.test(name);

self.addEventListener('activate', (event) => event.waitUntil((async () => {
  const [kept, next, pages] = await Promise.all([KEPT, NEXT, PAGE].map((name) => caches.open(name)));
  for (const { url } of await next.keys()) await kept.put(url, await next.match(url));
  await caches.delete(NEXT);
  await pages.put(ownPrints, Response.json({ files: FILES, prints: PRINTS }));
  await self.clients.claim();
  // A page of an older build then knows that there is a new one.
  for (const page of await self.clients.matchAll({ type: 'window' })) page.postMessage({ build: FILES });
})()));

// The files of an older build stay until a page of this one is open and has all
// it needs: a page that is still open may want them, and the server has only
// the newest build.
self.addEventListener('message', (event) => {
  if (event.data?.opened === FILES) event.waitUntil(tidy(event.data.used));
});

async function tidy(used) {
  const kept = await caches.open(KEPT);
  // The first page was there before this worker, so it got them by itself.
  for (const url of used) {
    if (isForGood(url) && !await kept.match(url)) await file(new Request(url)).catch(() => {});
  }
  const pages = await caches.open(PAGE);
  for (const { url } of await pages.keys()) if (![ownPage, ownPrints].includes(url)) await pages.delete(url);
  for (const request of await kept.keys()) {
    const isCurrent = [FILES, ENGINE, 'db/'].some((folder) => request.url.startsWith(root + folder));
    if (!isCurrent) await kept.delete(request);
  }
}

// The web app that was at this address before kept its files under these names.
self.addEventListener('activate', (event) => event.waitUntil((async () => {
  for (const name of await caches.keys()) if (/^gn-v\d+$/.test(name)) await caches.delete(name);
})()));

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET' || request.headers.has('range')) return;
  if (request.mode === 'navigate' && isGame(request.url)) {
    event.respondWith(page(request));
  } else if (isForGood(request.url)) {
    event.respondWith(file(request));
  }
});

// What Firebase brings from `send-push` of the server: a title, a body, an address
// in the game and a tag, so a newer one takes the place of the last about the
// same thing.
self.addEventListener('push', (event) => event.waitUntil((async () => {
  let said = {};
  try {
    const { notification, data } = event.data.json();
    said = { ...notification, ...data };
  } catch { /* Something must show anyway. */ }
  const tag = said.tag || 'gn';
  const open = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
  // Whoever has the game open sees that it is their turn.
  if (tag.startsWith('turn:') && open.some((page) => page.visibilityState === 'visible')) return;
  await self.registration.showNotification(said.title || 'Game Night', {
    body: said.body || '',
    tag,
    renotify: true,
    icon: 'icons/icon-192.png',
    // Android colours it in itself: a picture with a background would be a white square.
    badge: 'icons/badge-96.png',
    data: { go: said.url || '#/' },
  });
})()));

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  // One from the old web app has its whole address.
  const { url = '', go = url.slice(url.indexOf('#')) || '#/' } = event.notification.data ?? {};
  event.waitUntil((async () => {
    const open = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
    const page = open.find((one) => one.url.startsWith(root));
    if (!page) return self.clients.openWindow(new URL(go, root).href);
    page.postMessage({ go });
    return page.focus();
  })());
});

async function file(request) {
  const kept = await caches.open(KEPT);
  const found = await kept.match(request.url);
  if (found) return found;
  let answer = await fetch(request);
  // Refused for a moment, or an answer like that which the browser kept.
  if (!answer.ok) answer = await fetch(request.url, { cache: 'reload' });
  if (answer.status === 200) {
    // A full disk must not stop the game.
    kept.put(request.url, answer.clone()).catch(() => {});
  }
  return answer;
}

// The page of this build, whose files are here. The browser looks for a newer
// worker each time a page opens. A page that couldn't open throws the kept one
// away, and then the server's is next.
async function page(request) {
  const pages = await caches.open(PAGE);
  const kept = await pages.match(ownPage);
  if (kept) return kept;
  const answer = await fetch(request);
  if (answer.ok && (await answer.clone().text()).includes(FILES)) {
    pages.put(ownPage, answer.clone()).catch(() => {});
  }
  return answer;
}
