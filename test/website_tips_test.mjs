import test from 'node:test';
import assert from 'node:assert/strict';
import {readFile} from 'node:fs/promises';
import vm from 'node:vm';

const script = await readFile(new URL('../website/app.js', import.meta.url), 'utf8');

class Element {
  constructor(tag) { this.tag = tag; this.children = []; this.dataset = {}; }
  append(...children) { this.children.push(...children); }
  replaceChildren() { this.children = []; }
  querySelectorAll(selector) {
    if (selector === '[data-link-label]') return this.children.flatMap(card => card.children.filter(child => child.dataset.linkLabel));
    return [];
  }
}

async function render(rows, {homepage = false, fail = false} = {}) {
  const language = {value: 'en', options: [{value: 'en'}, {value: 'ml'}], addEventListener: (_, callback) => { language.change = callback; }};
  const status = {dataset: {en: 'Loading tips…', ml: 'Loading translated'}};
  const grid = new Element('div');
  const year = {};
  let fetches = 0;
  const document = {
    documentElement: {},
    querySelector: selector => ({'.language select': language, '#tips-status': homepage ? null : status, '#tips-grid': homepage ? null : grid, '#year': year})[selector],
    querySelectorAll: () => [],
    createElement: tag => new Element(tag),
  };
  const sessionStorage = {getItem: () => null, setItem: () => {}};
  const fetch = () => { fetches++; return fail ? Promise.reject(new Error('offline')) : Promise.resolve({ok: true, json: () => Promise.resolve(rows)}); };
  vm.runInNewContext(script, {document, sessionStorage, fetch, URL, Date});
  await new Promise(resolve => setImmediate(resolve));
  return {grid, status, language, document, fetches};
}

const tip = (source_url, title = 'Tip') => ({title, body: 'Details', source_url});
const child = (card, tag) => card.children.find(element => element.tag === tag);

test('embeds supported links and preserves normal and unsafe links safely', async () => {
  const {grid, status, language} = await render([
    tip('https://www.instagram.com/reel/abc_123/?igsh=share'),
    tip('https://youtube.com/shorts/dQw4w9WgXcQ?feature=share'),
    tip('https://youtu.be/dQw4w9WgXcQ?t=2'),
    tip('https://www.youtube.com/watch?v=dQw4w9WgXcQ'),
    tip('https://youtube.com.evil.example/shorts/dQw4w9WgXcQ'),
    tip('https://example.com/article'), tip('javascript:alert(1)'), null,
  ]);
  assert.equal(grid.children.length, 7);
  assert.equal(status.hidden, true);
  assert.equal(child(grid.children[0], 'iframe').src, 'https://www.instagram.com/reel/abc_123/embed/');
  for (const card of grid.children.slice(1, 4)) assert.equal(child(card, 'iframe').src, 'https://www.youtube-nocookie.com/embed/dQw4w9WgXcQ?playsinline=1');
  assert.equal(child(grid.children[4], 'iframe'), undefined);
  assert.equal(child(grid.children[5], 'a').href, 'https://example.com/article');
  assert.equal(child(grid.children[6], 'a'), undefined);
  const frame = child(grid.children[0], 'iframe');
  language.value = 'ml'; language.change();
  assert.equal(child(grid.children[0], 'iframe'), frame, 'language changes do not reload playing videos');
  assert.match(child(grid.children[0], 'a').textContent, /Instagram/);
});

test('handles empty and failed responses, and does not fetch on the homepage', async () => {
  assert.match((await render([])).status.textContent, /soon/);
  assert.match((await render([], {fail: true})).status.textContent, /unavailable/);
  assert.equal((await render([], {homepage: true})).fetches, 0);
});
