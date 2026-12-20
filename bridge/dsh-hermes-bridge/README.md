# DSH Hermes Bridge

DSH Host 插件。把本地 DSH 任务能力暴露给 Hermes。

## 安装

在 DSH 插件管理器里添加本目录。安装后配置：

```yaml
routePrefix: /hermes
token: 本地生成的随机 token
outboxDir: /root/bridge/outbox
defaultCwd: /root/workspace
defaultPreset: standard
```

## 接口

### 创建任务

```bash
curl -X POST http://127.0.0.1:3080/hermes/tasks \
  -H 'content-type: application/json' \
  -H 'x-hermes-token: CHANGE_ME' \
  -d '{"id":"task_001","prompt":"检查工作区并生成摘要","cwd":"/root/workspace"}'
```

### 查询任务

```bash
curl http://127.0.0.1:3080/hermes/tasks/task_001 \
  -H 'x-hermes-token: CHANGE_ME'
```

### 读取结果

```bash
curl http://127.0.0.1:3080/hermes/results/task_001 \
  -H 'x-hermes-token: CHANGE_ME'
```
