# AGENTS.md — DiarySite

`diary.horatio.cn` 的静态落地页，也是热量日记 / 开支日记 Android 应用的下载入口。全站只有一个内联 CSS 的 `index.html`，没有构建步骤，也不引用外部运行时资源。推送 `main` 触发 `.github/workflows/deploy.yml`，按 manifest 管理的 rsync 同步到 `/www/wwwroot/diary.horatio.cn/`。

## 命令

| 用途 | 命令 |
| --- | --- |
| 构建 / 测试 / lint | 无。单个静态 HTML，没有包管理或构建配置 |
| 部署 | 推送 `main` 触发 `.github/workflows/deploy.yml`，或手动 `workflow_dispatch` |
| 目标目录检查（workflow 内） | `ssh … 'ls -A /www/wwwroot/diary.horatio.cn'`，在 rsync 之前执行 |

workflow 在 rsync 前通过 ssh 确认目标目录，调用 `ci/deploy-managed.sh` 并读取 `ci/deploy-exclude.txt`。部署前没有测试或构建门禁。

## 领域规则

### 图标

- 三套：根目录（本站）与 `apps/calorie|expense/`。
- 源是 `index.html` 的 `<symbol>`，由 `/home/Horatio/brand-icons/build.mjs` 生成。
- 卡片用 `.app-ico`，页头用 `.mark`，阴影走 `--mark-shadow` / `--mark-shadow-sm`。

## 按需阅读

| 任务 | 读什么 |
| --- | --- |
| 部署行为与排除规则 | `.github/workflows/deploy.yml`、`ci/deploy-managed.sh`、`ci/deploy-exclude.txt` |
| 页面文案与下载链接 | `index.html`、`README.md` |
| 全局规则 | `~/.config/opencode/AGENTS.md` |

## 边界

### 始终

- 页面保持自包含：不引 CDN 脚本、外部字体或外部图片；字体用系统栈，图标用内联 Lucide SVG。

### 先问

- 改 `.github/workflows/deploy.yml` 或 `ci/deploy-exclude.txt`，这两个文件决定生产环境保留或删除什么。

### 禁止

- 提交部署密钥。密钥只存放在仓库 Secrets（`SERVER_HOST` / `SERVER_USER` / `SERVER_SSH_KEY`）。
- 指望面板与证书文件被同步。`.user.ini`、`.htaccess`、`.well-known/*` 和 `AGENTS.md` 都在排除列表，永不被改动。曾部署但已从仓库删除的文件走远端 manifest（`~/.deploy-manifests/`）删除，不用 rsync `--delete`。

## 完成标准

- 页面仍自包含：无 CDN 脚本、外部字体、外部图片。
- 下载链接指向当前 beta / stable 通道。
- 未获批准时 `deploy.yml` 与 `ci/deploy-exclude.txt` 保持未改动。
