# Build

## 本地校验

```bash
./scripts/check.sh
```

校验内容：

- `bash -n` 检查所有 shell 脚本
- `node --check` 检查 DSH Bridge 插件
- `python3 -m py_compile` 检查 Hermes 工具脚本
- Node 内置测试检查 Bridge 辅助函数

## Android App 构建

需要本机准备：

- Flutter SDK
- Android SDK
- Java 17
- Android NDK（按 Flutter 版本要求）

步骤：

```bash
cd app
flutter pub get
flutter analyze
flutter build apk --release
```

产物：

```text
app/build/app/outputs/flutter-apk/app-release.apk
```

## 运行时包

运行时包不直接打进初始 APK，App 首次启动后下载并解压：

```bash
./scripts/package-runtime.sh
```

生成：

```text
dist/runtime.tar.gz
dist/runtime.sha256
```

App 首启流程：

1. 创建 App 私有目录
2. 下载 runtime 包
3. 校验 sha256
4. 解压到 `filesDir/runtime`
5. 初始化 DSH_HOME 和 HERMES_HOME
6. 生成 Bridge token
7. 启动 DSH Web
8. 启动 Hermes gateway 与 webapp
9. 安装 DSH Bridge 插件
10. 健康检查

## DSH Bridge 插件安装

工程内插件目录：

```text
bridge/dsh-hermes-bridge
```

在 DSH 端用插件管理器安装本地目录，或在支持的 CLI 中执行：

```bash
dsh plugin --profile web add /path/to/bridge/dsh-hermes-bridge
```

安装后设置 `token`，让它与 `runtime/bridge/token.txt` 一致。

## Hermes 工具接入

Hermes 侧工具脚本：

```text
hermes-tools/dsh_tool.py
```

设置环境变量：

```bash
export DSH_BRIDGE_URL=http://127.0.0.1:3080
export DSH_BRIDGE_TOKEN=<本地 token>
```

调用示例：

```bash
python3 hermes-tools/dsh_tool.py run \
  --prompt "检查工作区并生成摘要" \
  --cwd /root/workspace \
  --task-id task_001
```
