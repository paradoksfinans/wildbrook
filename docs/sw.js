// Keeps the game on the device after the first visit, so that it also starts without a connection.
const CACHE = 'wildbrook-202612240809';
const BIG = ['wildbrook-202612240809.js', 'wildbrook-202612240809.wasm', 'wildbrook-202612240809.pck', 'wildbrook-202612240809.audio.worklet.js', 'wildbrook-202612240809.audio.position.worklet.js', 'bild.jpg?v=202612240809', 'icon-180.png'];

self.addEventListener('install', (e) => {
	e.waitUntil(caches.open(CACHE).then((c) => c.addAll(['./', ...BIG])).then(() => self.skipWaiting()));
});

self.addEventListener('activate', (e) => {
	e.waitUntil(caches.keys().then((all) => Promise.all(all.filter((k) => k.startsWith('wildbrook-') && k !== CACHE).map((k) => caches.delete(k)))).then(() => self.clients.claim()));
});

self.addEventListener('fetch', (e) => {
	const url = new URL(e.request.url);
	if (e.request.method !== 'GET' || url.origin !== location.origin) return;
	if (e.request.mode === 'navigate') {
		// the page itself comes fresh when there is a connection, so that a new version is found
		e.respondWith(fetch(e.request).catch(() => caches.match('./')));
		return;
	}
	e.respondWith(caches.match(e.request).then((hit) => hit || fetch(e.request)));
});