# DSH Hermes Unified

一个面向 Android 手机的“双引擎宿主 App”源码工程：

- Hermes Agent 作为大脑：记忆、规划、任务拆分、长期偏好。
- DeepSeek Harness / dsh-go 作为执行器：终端、文件、工作区、手机操控、插件工具。
- 两套引擎目录、端口、工作区、凭据、更新通道隔离。
- 通过本地 Bridge 交换任务，Hermes 下达，DSH 执行，结果回传。

## 仓库结构

```text
app/                    Flutter App 壳
bridge/                 DSH Host 插件：本地任务桥
hermes-tools/           Hermes 侧调用 DSH 的工具脚本
runtime/                首启部署与双引擎生命周期脚本
docs/                   架构、构建与部署文档
scripts/                本地校验与打包脚本
tests/                  基础测试
```

## 当前状态

这是一个可继续开发的 MVP 工程，包含：

- Flutter 原生 App 页面骨架
- Android MethodChannel 引擎管理入口
- DSH Bridge 插件源码
- Hermes 侧 HTTP 工具脚本
- 运行时目录与启动脚本
- GitHub Actions 基础校验

## 快速开始

```bash
./scripts/check.sh
tar -czf dsh-hermes-unified.tar.gz \
  app bridge docs hermes-tools runtime scripts tests \
  README.md LICENSE .gitignore
```

详细制作步骤见 [docs/BUILD.md](docs/BUILD.md)。

## License

MIT
