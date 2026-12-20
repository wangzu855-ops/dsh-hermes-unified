# Hermes tools

`dsh_tool.py` 是 Hermes 调用 DSH Bridge 的轻量 HTTP 工具。

## 环境变量

```bash
export DSH_BRIDGE_URL=http://127.0.0.1:3080
export DSH_BRIDGE_TOKEN=本地 token
```

## 命令

```bash
python3 dsh_tool.py run --prompt "生成工作区摘要" --task-id task_001
python3 dsh_tool.py status --task-id task_001
python3 dsh_tool.py result --task-id task_001
```
