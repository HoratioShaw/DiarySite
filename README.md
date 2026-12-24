# DiarySite

[热量日记](https://github.com/HoratioShaw/CalorieDiary) 与
[开支日记](https://github.com/HoratioShaw/ExpenseDiary) 的 Android 安装包下载页：[diary.horatio.cn](https://diary.horatio.cn)

单页静态站点，全部内容在 `index.html`（CSS 内联），无依赖、无构建步骤、无外部运行时依赖（无 CDN 脚本、外部字体或外部图片）。

## 本地预览

直接打开 `index.html`，或启动 HTTP 服务：

```sh
python3 -m http.server 8000
# 打开 http://localhost:8000
```

## 修改页面

- HTML、元数据、CSS 与脚本都在 `index.html`。
- 图标在 `icons/`（站点通用）和 `apps/calorie/icons/`、`apps/expense/icons/`（各 App 卡片）。
- 改完图标后运行 `node scripts/stamp.mjs`，更新 `index.html` 中图标 URL 的内容哈希，避免浏览器缓存旧图标。
- 图标用本地文件，字体走系统字体栈。

## 仓库结构

| 路径 | 用途 |
| --- | --- |
| `index.html` | 唯一页面（CSS 内联） |
| `icons/`、`apps/*/icons/` | 站点与两个 App 的图标 |
| `favicon.ico`、`apple-touch-icon.png`、`apps/*/favicon.ico` | 浏览器与系统图标 |
| `scripts/stamp.mjs` | 更新图标 URL 内容哈希 |
| `AGENTS.md` | 开发指引与部署边界 |

## 部署

推送 `main` 触发仓库 Webhook，通知 `https://webhook.horatio.cn/hooks/DiarySite`。
生产服务器上的 `Deploy-DiarySite` 拉取当前 `main`，按 `Exclude-DiarySite` 清单用 manifest 方式
rsync 到 `/www/wwwroot/diary.horatio.cn/`。不使用 GitHub Actions，也没有部署 Secrets。

- 面板与运行时文件（`.user.ini`、`.htaccess`、`.well-known`）不上传、不删除。
- manifest 只管理本仓库部署过的文件，服务器上的其他数据不受影响。
- 手动重部署：在 GitHub Webhook 的 Recent Deliveries 中 redeliver 最近一次 push，或推一个空提交。

部署脚本与排除清单只存在于生产服务器，不随仓库分发。
