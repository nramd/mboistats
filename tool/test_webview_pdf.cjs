// Exercise the PDF viewer's page navigation without a device or CDN requests.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const path = require('node:path');
const html = fs.readFileSync(path.join(__dirname, '../assets/webview/pdf_viewer.html'), 'utf8');
const script = html.match(/<script>([\s\S]*?)<\/script>/)[1];
const elements = new Map();
const messages = [];
const requested = [];
let loader;
const context = {
  document: {
    getElementById(id) {
      if (!elements.has(id)) elements.set(id, {value: '1', getContext: () => ({})});
      return elements.get(id);
    },
    createElement: () => ({}),
    head: {appendChild: element => { loader = element; }},
  },
  ContentStatus: {postMessage: message => messages.push(message)},
  pdfjsLib: {
    GlobalWorkerOptions: {},
    getDocument: () => ({promise: Promise.resolve({
      numPages: 146,
      async getPage(number) {
        requested.push(number);
        return {
          getViewport: () => ({width: 595, height: 842}),
          render: () => ({promise: Promise.resolve()}),
          cleanup() {},
        };
      },
    })}),
  },
};
(async () => {
  vm.runInNewContext(script, context);
  await loader.onload();
  assert.deepEqual(requested, [1]);
  assert.deepEqual(messages, ['ready']);
  assert.equal(elements.get('previous').disabled, true);
  elements.get('page').value = '146';
  await elements.get('page').onchange();
  assert.equal(requested.at(-1), 146);
  assert.equal(elements.get('next').disabled, true);
  await elements.get('previous').onclick();
  assert.equal(requested.at(-1), 145);
  for (const value of ['0', '147', '1.5', 'invalid']) {
    const before = requested.length;
    elements.get('page').value = value;
    await elements.get('page').onchange();
    assert.equal(requested.length, before);
    assert.equal(elements.get('page').value, 145);
  }
  assert.deepEqual(messages, ['ready']);
  loader.onerror();
  assert.match(messages.at(-1), /^error:/);
  console.log('PASS: first/last/previous page, invalid input, readiness and CDN failure');
})().catch(error => { console.error(error); process.exitCode = 1; });
