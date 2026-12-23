// Keeps the app in the browser, so it opens without a connection.
// `tool/web_build.py` fills in the two folders of this build. Their files never
// change, so what is kept is never asked for again.
const FILES = '__FILES__';
const ENGINE = '__ENGINE__';
const KEPT = 'game-night-files';
const PAGE = 'game-night-page';
const PATIENCE = 2500;

const root = new URL('./', self.location).href;
const isForGood = (url) => ['v/', 'engine/', 'db/'].some((folder) => url.startsWith(root + folder));

// The admin panel and the files of the old web app share the address with the game.
const isGame = (url) => [root, root + 'index.html'].includes(url.split(/[?#]/)[0]);

self.addEventListener('install', () => self.skipWaiting());

self.addEventListener('activate', (event) => event.waitUntil((async () => {
  await self.clients.claim();
  // A page of an older build then knows that there is a new one.
  for (const page of await self.clients.matchAll({ type: 'window' })) page.postMessage({ build: FILES });
})()));

// The files of an older build stay until a page of this one is open and has all
// it needs: a page that is still open may want them, and the server has only
// the newest build.
self.addEventListener('message', (event) => {
  if (event.data?.opened === FILES) event.waitUntil(tidy());
});

async function tidy() {
  const kept = await caches.open(KEPT);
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

// The newest page, or the last one when the connection is slow or gone.
async function page(request) {
  const pages = await caches.open(PAGE);
  const last = await pages.match(root);
  const fresh = fetch(request).then((answer) => {
    if (answer.ok) pages.put(root, answer.clone()).catch(() => {});
    return answer;
  });
  if (!last) return fresh;
  const slow = new Promise((done) => setTimeout(done, PATIENCE, last.clone()));
  return Promise.race([fresh.catch(() => last), slow]);
}
