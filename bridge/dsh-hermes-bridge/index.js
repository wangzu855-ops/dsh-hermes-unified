import { mkdir, readFile, writeFile } from 'node:fs/promises'
import path from 'node:path'

export const inject = ['webServer', 'schedule']

export function getHeader(headers, name) {
  if (!headers) return undefined
  if (typeof headers.get === 'function') return headers.get(name)
  const value = headers[name] ?? headers[name.toLowerCase()]
  if (Array.isArray(value)) return value[0]
  return value
}

export function requestPath(request) {
  try {
    return new URL(request.url || '/', 'http://local').pathname
  } catch {
    return '/'
  }
}

export function safeFileName(value) {
  const text = String(value || 'task')
  const cleaned = text.replace(/[^A-Za-z0-9_.-]+/g, '_').replace(/^_+|_+$/g, '')
  return cleaned.slice(0, 120) || 'task'
}

export function json(res, status, value) {
  res.statusCode = status
  res.setHeader('content-type', 'application/json; charset=utf-8')
  res.setHeader('cache-control', 'no-store')
  res.end(JSON.stringify(value))
}

export async function readJson(req, maxBytes = 262144) {
  let size = 0
  const chunks = []
  for await (const chunk of req) {
    size += chunk.length
    if (size > maxBytes) throw new Error('payload_too_large')
    chunks.push(chunk)
  }
  const text = Buffer.concat(chunks).toString('utf8')
  if (!text) return {}
  return JSON.parse(text)
}

export function textFromContent(content) {
  if (typeof content === 'string') return content
  if (!Array.isArray(content)) return ''
  return content
    .filter((block) => block && (block.type === 'text' || typeof block.text === 'string'))
    .map((block) => String(block.text || ''))
    .join('\n')
}

export function extractText(message) {
  if (!message) return ''
  return textFromContent(message.content ?? message.blocks ?? message.text)
}

function normalizeConfig(config) {
  return {
    routePrefix: String(config?.routePrefix || '/hermes').replace(/\/$/, ''),
    token: String(config?.token || ''),
    outboxDir: String(config?.outboxDir || '/root/bridge/outbox'),
    defaultCwd: String(config?.defaultCwd || '/root/workspace'),
    defaultPreset: String(config?.defaultPreset || 'standard'),
    maxPromptChars: Number(config?.maxPromptChars || 200000),
  }
}

function statusOfReason(reason) {
  const kind = reason && typeof reason === 'object' ? reason.kind : reason
  if (kind === 'completed') return 'done'
  if (kind === 'aborted') return 'canceled'
  return 'failed'
}

export function apply(ctx, config) {
  const cfg = normalizeConfig(config)
  const tasks = new Map()
  const bySession = new Map()

  async function writeResult(entry) {
    await mkdir(cfg.outboxDir, { recursive: true })
    const file = path.join(cfg.outboxDir, `${safeFileName(entry.id)}.json`)
    const payload = {
      taskId: entry.id,
      sessionId: entry.sessionId,
      status: entry.status,
      reason: entry.reason || null,
      summary: entry.summary || '',
      prompt: entry.prompt,
      cwd: entry.cwd,
      createdAt: entry.createdAt,
      finishedAt: new Date().toISOString(),
    }
    await writeFile(file, JSON.stringify(payload, null, 2), 'utf8')
  }

  async function handle(req, res) {
    const pathname = requestPath(req)
    const method = String(req.method || 'GET').toUpperCase()

    if (pathname === `${cfg.routePrefix}/health` && method === 'GET') {
      json(res, 200, { ok: true, tasks: tasks.size })
      return
    }

    if (pathname === `${cfg.routePrefix}/tasks` && method === 'POST') {
      let body
      try {
        body = await readJson(req)
      } catch (error) {
        json(res, 400, { error: error.message === 'payload_too_large' ? 'payload_too_large' : 'invalid_json' })
        return
      }

      const id = String(body.id || `task_${Date.now()}`).slice(0, 120)
      const prompt = String(body.prompt || '').trim()
      if (!prompt) {
        json(res, 400, { error: 'prompt_required' })
        return
      }
      if (prompt.length > cfg.maxPromptChars) {
        json(res, 400, { error: 'prompt_too_large' })
        return
      }

      if (tasks.has(id)) {
        json(res, 200, tasks.get(id))
        return
      }

      const cwd = String(body.cwd || cfg.defaultCwd)
      const preset = String(body.preset || cfg.defaultPreset)
      const title = String(body.title || `Hermes: ${id}`)

      try {
        const created = await ctx.schedule.create({
          title,
          prompt,
          timing: { kind: 'after', after_seconds: 0 },
          target: {
            kind: 'new_once',
            create: { cwd, agentPreset: preset },
          },
        })

        const sessionId = created?.target?.sessionId
        const entry = {
          id,
          title,
          prompt,
          cwd,
          preset,
          taskId: created?.id,
          sessionId,
          status: 'queued',
          summary: '',
          createdAt: new Date().toISOString(),
        }
        tasks.set(id, entry)
        if (sessionId) bySession.set(sessionId, id)

        await ctx.schedule.run({ id: created.id })
        entry.status = 'running'

        json(res, 201, {
          id,
          taskId: created.id,
          sessionId,
          status: entry.status,
        })
      } catch (error) {
        json(res, 500, { error: error?.message || 'schedule_failed' })
      }
      return
    }

    const taskMatch = pathname.match(new RegExp(`^${cfg.routePrefix}/tasks/([^/]+)$`))
    if (taskMatch && method === 'GET') {
      const id = decodeURIComponent(taskMatch[1])
      const entry = tasks.get(id)
      if (!entry) {
        json(res, 404, { error: 'task_not_found' })
        return
      }
      json(res, 200, entry)
      return
    }

    const resultMatch = pathname.match(new RegExp(`^${cfg.routePrefix}/results/([^/]+)$`))
    if (resultMatch && method === 'GET') {
      const id = safeFileName(decodeURIComponent(resultMatch[1]))
      try {
        const text = await readFile(path.join(cfg.outboxDir, `${id}.json`), 'utf8')
        res.statusCode = 200
        res.setHeader('content-type', 'application/json; charset=utf-8')
        res.setHeader('cache-control', 'no-store')
        res.end(text)
      } catch {
        json(res, 404, { error: 'result_not_found' })
      }
      return
    }

    json(res, 404, { error: 'not_found' })
  }

  return ctx.effect(() => {
    const disposers = []

    disposers.push(
      ctx.on('webserver/authorize', (request, policy) => {
        const pathname = requestPath(request)
        if (!pathname.startsWith(`${cfg.routePrefix}/`)) return undefined
        const token = getHeader(request.headers, 'x-hermes-token')
        if (cfg.token && token === cfg.token) return { kind: 'allow' }
        return { kind: 'deny', status: 401 }
      }),
    )

    disposers.push(
      ctx.webServer.register({
        kind: 'prefix',
        path: cfg.routePrefix,
        auth: 'required',
        handler: handle,
      }),
    )

    disposers.push(
      ctx.on('session/event', (session, event) => {
        const id = bySession.get(session?.id)
        if (!id) return
        const entry = tasks.get(id)
        if (!entry) return

        if (event?.type === 'assistant/message') {
          const text = extractText(event?.data?.message)
          if (text) entry.summary = text.slice(-20000)
          return
        }

        if (event?.type === 'turn/end') {
          entry.status = statusOfReason(event?.data?.reason)
          entry.reason = event?.data?.reason || null
          void writeResult(entry).catch(() => {})
        }
      }),
    )

    return () => {
      for (const dispose of disposers.reverse()) dispose()
    }
  })
}
