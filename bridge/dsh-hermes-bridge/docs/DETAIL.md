# Hermes task bridge

这个插件提供三个本地接口：

- `POST /hermes/tasks`：创建并立即运行一个 DSH 任务。
- `GET /hermes/tasks/:id`：查询任务状态。
- `GET /hermes/results/:id`：读取任务结果。

请求头需要携带 `x-hermes-token`，值与插件配置中的 `token` 一致。

任务结果会写入 `outboxDir`，文件名格式为 `<taskId>.json`。
