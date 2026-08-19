# DeepSeek Harness One-Click Setup (Windows)

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Platform](https://img.shields.io/badge/platform-Windows%2010%2F11-0078d6.svg)

A tiny Windows package that sets up [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness) with one click. It downloads the **official** MIT-licensed source from the DeepSeek AI repository (pinned to tag `dsh-v0.1.0-rc.7`), sets up a portable Node.js if needed, installs dependencies, builds, and starts the Web UI.

> ⚠️ **Unofficial community tool.** Not an official DeepSeek release. This repository contains only scripts and docs — no vendored source, no binaries.

## Why this repo is tiny

Instead of bundling the harness, the script downloads it from the official repository on first run. You always get the official code, and this repo stays small and easy to audit.

## Requirements

- Windows 10 / 11 (x64)
- Internet access on first run (harness source, portable Node.js if needed, npm packages)
- About 3 GB of free disk space (source + dependencies + build outputs)

## Quick Start

1. Download this repository as a ZIP (Code → Download ZIP) and extract it.
2. Double-click **`Setup-and-Start.bat`**.
3. Enter your DeepSeek API key when prompted (masked; saved to `harness\.env`).
4. Wait. The first run downloads the official source and dependencies and builds them (10–20 minutes).
5. Your browser opens at <http://127.0.0.1:3080>.

Stop the server later with **`Stop.bat`**; start it again by re-running `Setup-and-Start.bat` (no key prompt if one already exists).

## What the Script Does

1. Detects Node.js; if absent, downloads a portable Node.js `v22.19.0` into `tool\node`.
2. Downloads `deepseek-harness` `dsh-v0.1.0-rc.7` source from the official repo into `harness\` (only when missing or version differs; existing copies are backed up).
3. Prompts for the DeepSeek API key only when `harness\.env` has none.
4. Runs `pnpm install` (store kept under `tool\.pnpm-store`).
5. Builds host/client outputs and the web frontend when missing.
6. Starts `dsh web` and opens the browser.

## Configuration

- **Port**: `Setup-and-Start.bat -Port 8080`
- **Version**: `Setup-and-Start.bat -Version dsh-v0.1.0-rc.7` (any official tag works)
- **Force re-download**: `Setup-and-Start.bat -ForceDownload`
- **Skip steps**: `-SkipDownload`, `-SkipInstall`, `-SkipBuild`
- **API key**: edit `harness\.env` or delete the file and re-run the setup

## Security

- The API key stays on your machine in `harness\.env`; the server binds `127.0.0.1` only.
- Downloads come from official sources only: `github.com/deepseek-ai/deepseek-harness`, `nodejs.org`, and the npm registry.
- Windows SmartScreen may warn about the unsigned script; choose "More info → Run anyway" if you trust the source.

## FAQ

- **Why is the first run slow?** It downloads the source, dependencies, and runs a build once. Later starts skip all of that.
- **Which version is installed?** `dsh-v0.1.0-rc.7` by default; override with `-Version`.
- **How do I change the API key?** Edit `harness\.env`, or delete it and re-run the setup.
- **Port already in use?** Run `Stop.bat` first, or pass `-Port <other>`.

## License

[MIT](LICENSE). The upstream project is [deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness) (MIT).
