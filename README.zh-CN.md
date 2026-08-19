# DeepSeek Harness 一键配置脚本（Windows）

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Platform](https://img.shields.io/badge/platform-Windows%2010%2F11-0078d6.svg)

一个极小的 Windows 包，用一次点击完成 [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness) 的配置：脚本会从 **官方仓库** 下载 MIT 许可的源码（固定标签 `dsh-v0.1.0-rc.7`），在需要时下载便携 Node.js，然后安装依赖、构建并启动 Web UI。

> ⚠️ **非官方社区工具。** 这不是 DeepSeek 官方发布物。本仓库只包含脚本和文档，不携带源码或二进制文件。

## 为什么仓库这么小

不打包 harness 本体，首次运行时由脚本从官方仓库下载。你拿到的始终是官方代码，本仓库保持轻量、易于审计。

## 系统要求

- Windows 10 / 11（64 位）
- 首次运行需要联网（harness 源码、必要时便携 Node.js、npm 依赖）
- 约 3GB 可用磁盘空间（源码 + 依赖 + 构建产物）

## 快速开始

1. 以 ZIP 方式下载本仓库（Code → Download ZIP）并解压。
2. 双击 **`Setup-and-Start.bat`**。
3. 按提示输入 DeepSeek API Key（掩码输入，保存在 `harness\.env`）。
4. 等待。首次运行会下载官方源码和依赖并构建（约 10-20 分钟）。
5. 浏览器自动打开 <http://127.0.0.1:3080>。

之后用 **`Stop.bat`** 停止服务；再次启动直接运行 `Setup-and-Start.bat`（已有密钥时不再询问）。

## 脚本做了什么

1. 检测 Node.js；若不存在，下载便携版 Node.js `v22.19.0` 到 `tool\node`。
2. 从官方仓库下载 `deepseek-harness` 的 `dsh-v0.1.0-rc.7` 源码到 `harness\`（仅当缺失或版本不符；已有副本会先备份）。
3. 仅当 `harness\.env` 中没有密钥时提示输入。
4. 执行 `pnpm install`（依赖存储于 `tool\.pnpm-store`）。
5. 缺少构建产物时构建 host/client 与 web 前端。
6. 启动 `dsh web` 并打开浏览器。

## 配置

- **端口**：`Setup-and-Start.bat -Port 8080`
- **版本**：`Setup-and-Start.bat -Version dsh-v0.1.0-rc.7`（任意官方标签均可）
- **强制重新下载**：`Setup-and-Start.bat -ForceDownload`
- **跳过步骤**：`-SkipDownload`、`-SkipInstall`、`-SkipBuild`
- **API Key**：编辑 `harness\.env`，或删除该文件后重新运行配置

## 安全说明

- API Key 只保存在本机 `harness\.env`；服务只监听 `127.0.0.1`。
- 下载来源只有官方渠道：`github.com/deepseek-ai/deepseek-harness`、`nodejs.org` 和 npm 官方源。
- Windows SmartScreen 可能提示脚本未签名；信任来源时选择"更多信息 → 仍要运行"。

## 常见问题

- **为什么首次很慢？** 要下载源码、依赖并构建一次；之后启动会跳过这些步骤。
- **装的是哪个版本？** 默认 `dsh-v0.1.0-rc.7`，可用 `-Version` 覆盖。
- **如何更换密钥？** 编辑 `harness\.env`，或删除后重新运行。
- **端口被占用？** 先运行 `Stop.bat`，或改用 `-Port <其他端口>`。

## 许可证

[MIT](LICENSE)。上游项目为 [deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness)（MIT）。
