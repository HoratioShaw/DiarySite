# AGENTS.md — DiarySite

`diary.horatio.cn` 静态落地页，也是热量日记 / 开支日记的下载入口。全站只有内联 CSS 的 `index.html`，无构建步骤；推送 `main` 由 webhook/rsync 同步。

## 命令

- 无构建、测试、lint；单个静态 HTML。
- 部署：`git push origin main`（自动触发）或在 GitHub Webhook 的 Recent Deliveries 手动重投递最近一次 delivery。
- workflow 在 rsync 前通过 ssh 检查目标目录并读取服务器端排除清单。

## 硬约束

- 页面必须自包含：不引 CDN 脚本、外部字体或外部图片；字体用系统栈，图标用内联 Lucide SVG。
- 图标三套（根目录本站与 `apps/calorie|expense/`）源是 `index.html` 的 `<symbol>`，由本机 `brand-icons/build.mjs` 生成；卡片用 `.app-ico`，页头用 `.mark`，阴影走 `--mark-shadow` / `--mark-shadow-sm`。
- 排除清单里的文件（`.user.ini`、`.htaccess`、`.well-known/*`、`AGENTS.md`）不被同步；从仓库删除的旧文件走远端 manifest 删除，不用 rsync `--delete`。
- 禁止提交部署密钥；密钥只在仓库 Secrets（`SERVER_HOST` / `SERVER_USER` / `SERVER_SSH_KEY`）。
- 先问：改 `deploy.yml` 或服务器端排除规则。

## 验证

- 页面仍自包含（无 CDN 脚本、外部字体、外部图片）；下载链接指向当前 beta/stable 通道。
- 未获批准时 `deploy.yml` 与服务器端排除规则保持未改动。
- 未运行的检查注明；同一失败检查连续两次不过，停下报告假设与下一步。
