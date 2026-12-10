# Codex 方案 B 实机验证

在装有 Node.js 22、Git 和 Codex CLI 的 macOS 上，从 DevRelay 根目录运行。

```sh
npm ci
node scripts/codex-1b/smoke.mjs
```

脚本在 `/tmp/devrelay-1b.*` 创建权限为 0700 的独立目录，初始化含单个样本文件的 Git 项目，在项目外用专用 Unix socket 启动 Codex App Server。脚本退出时关闭连接和专用服务。临时项目、版本、请求和回执留在输出的证据目录。

默认使用 PATH 中的 `codex` 和本机的 Codex 配置。可用 `DEVRELAY_CODEX_BIN` 指向待测可执行文件。冒烟检查使用临时会话，不启动模型轮次。复验前可用 `codex app-server generate-json-schema --experimental --out <临时目录>` 导出该版本的字段定义。

同宿主检查使用两个独立 WebSocket 连接，通过 `thread/loaded/list` 和 `thread/read` 验证会话 ID 可见性。Unix socket 的接入方式见 [Codex App Server 协议](https://developers.openai.com/codex/app-server)。
