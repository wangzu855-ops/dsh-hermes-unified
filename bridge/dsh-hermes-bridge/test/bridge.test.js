import test from 'node:test'
import assert from 'node:assert/strict'
import { getHeader, requestPath, safeFileName, textFromContent, extractText, json } from '../index.js'

test('getHeader handles Headers and plain objects', () => {
  assert.equal(getHeader(new Headers({ 'x-hermes-token': 'a' }), 'x-hermes-token'), 'a')
  assert.equal(getHeader({ 'x-hermes-token': ['b'] }, 'x-hermes-token'), 'b')
})

test('requestPath parses a URL path', () => {
  assert.equal(requestPath({ url: '/hermes/tasks?x=1' }), '/hermes/tasks')
  assert.equal(requestPath({ url: 'bad' }), '/bad')
})

test('safeFileName strips unsafe characters', () => {
  assert.equal(safeFileName('../task 001'), '.._task_001')
  assert.equal(safeFileName(''), 'task')
})

test('text extraction supports string and block content', () => {
  assert.equal(textFromContent('hello'), 'hello')
  assert.equal(textFromContent([{ type: 'text', text: 'a' }, { type: 'x' }]), 'a')
  assert.equal(extractText({ content: [{ type: 'text', text: 'ok' }] }), 'ok')
})

test('json writes status and body', () => {
  const headers = {}
  let body = ''
  const res = {
    setHeader(k, v) { headers[k] = v },
    end(v) { body = v },
  }
  json(res, 201, { ok: true })
  assert.equal(res.statusCode, 201)
  assert.equal(JSON.parse(body).ok, true)
  assert.equal(headers['cache-control'], 'no-store')
})
