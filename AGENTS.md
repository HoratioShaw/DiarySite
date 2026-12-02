# AGENTS.md — DiarySite

`diary.horatio.cn` 的静态落地页，也是两个 Android 应用的下载入口。全站只有一个内联 CSS 的 `index.html`，没有构建步骤或外部运行时资源。推送 `main` 触发 `.github/workflows/deploy.yml`，按 manifest 用 rsync 同步到生产。

## 命令

| 用途 | 命令 |
| --- | --- |
| 构建 / 测试 / lint | 无。单个静态 HTML，没有包管理或构建配置 |
| 部署 | 推送 `main` 触发 `.github/workflows/deploy.yml`，或手动 `workflow_dispatch` |
| 目标目录检查（workflow 内） | `ssh … 'ls -A /www/wwwroot/diary.horatio.cn'`，在 rsync 之前执行 |

workflow 调用 `ci/deploy-managed.sh` 并读取 `ci/deploy-exclude.txt`；部署前没有测试或构建门禁。

## 领域规则

- 图标三套：根目录（本站）与 `apps/calorie|expense/`；源是 `index.html` 的 `<symbol>`，卡片用 `.app-ico`，页头用 `.mark`，阴影走 `--mark-shadow` / `--mark-shadow-sm`。
- 页面必须自包含：不引 CDN 脚本、外部字体或外部图片，字体用系统栈，图标用内联 Lucide SVG。

## 边界

### 始终

- 下载链接指向当前 beta / stable 通道。

### 先问

- 改 `.github/workflows/deploy.yml` 或 `ci/deploy-exclude.txt`，这两个文件决定生产环境保留或删除什么。

### 禁止

- 提交部署密钥；密钥只在仓库 Secrets（`SERVER_HOST` / `SERVER_USER` / `SERVER_SSH_KEY`）。
- 指望面板与证书文件被同步：`.user.ini`、`.htaccess`、`.well-known/*`、`AGENTS.md` 都在排除列表。曾部署但已从仓库删除的文件走远端 manifest 删除，不用 `rsync --delete`。

## 完成标准

- 页面仍自包含：无 CDN 脚本、外部字体、外部图片。
- 下载链接指向当前 beta / stable 通道。
- 未获批准时 `deploy.yml` 与 `ci/deploy-exclude.txt` 保持未改动。
