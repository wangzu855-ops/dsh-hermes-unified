# Architecture

## 目标

一个 Android App 内部署两套引擎：

```text
Unified App
├── DSH / DeepSeek Harness
│   ├── HOME: $APP_HOME/dsh/home
│   ├── workspace: $APP_HOME/dsh/workspace
│   └── Web: 127.0.0.1:3080
├── Hermes Agent
│   ├── HERMES_HOME: $APP_HOME/hermes/home
│   ├── workspace: $APP_HOME/hermes/workspace
│   └── webapp: 127.0.0.1:9119
└── Bridge
    ├── route: http://127.0.0.1:3080/hermes/tasks
    ├── token: 本地生成
    └── outbox: $APP_HOME/bridge/outbox
```

## 隔离边界

| 项目 | DSH | Hermes |
|---|---|---|
| 配置目录 | `dsh/home` | `hermes/home` |
| 工作区 | `dsh/workspace` | `hermes/workspace` |
| 端口 | 3080 | 9119 |
| 凭据 | DSH 自身管理 | `HERMES_HOME` 内管理 |
| 更新 | DSH 引擎更新 | Hermes 更新 |
| 重启 | 独立启停 | 独立启停 |

跨边界访问只走 Bridge。Hermes 默认不直接读写 DSH 工作区；只有被派发的任务显式指定 `cwd` 时才访问 DSH 工作区。

## 任务流

```text
Hermes 规划
  -> dsh_go_run
  -> Bridge POST /hermes/tasks
  -> schedule.create + schedule.run
  -> DSH 新会话执行
  -> session/event 收集 assistant/message
  -> turn/end 写入 outbox
  -> Hermes 读取结果摘要
```

## 任务状态

```text
queued -> running -> done / failed / canceled
```

## 结果文件

```json
{
  "taskId": "task_001",
  "status": "done",
  "sessionId": "session_id",
  "summary": "...",
  "reason": "completed",
  "finishedAt": "2026-12-20T22:30:00+08:00"
}
```
