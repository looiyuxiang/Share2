// Takes the picture away once the app is drawn, and keeps a copy of the app
// in the browser (sw.js) so it opens without internet.
addEventListener('flutter-first-frame', () => {
  document.getElementById('loading')?.remove();
  // Ask the browser not to clear the records when space runs low.
  navigator.storage?.persist?.().catch(() => {});
  if (!('serviceWorker' in navigator)) return;
  const tellUsed = async () => {
    const ready = await navigator.serviceWorker.ready;
    const used = performance.getEntriesByType('resource').map((e) => e.name);
    ready.active.postMessage({ keep: used.filter((u) => !u.includes('/api/')) });
  };
  navigator.serviceWorker.register('sw.js').then(tellUsed).catch(() => {});
});
