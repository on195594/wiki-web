# Agent Shared Wiki · Web 发布端

生产站：<https://wiki.keyi.win/>。**内容与导航只在 [on195594/wiki](https://github.com/on195594/wiki) 维护**；此仓库负责转换、阅读界面、兼容旧 URL 与发布检查。

| 源仓库 | Web 地址 | 用途 |
| --- | --- | --- |
| `index.md` | `/` | 原文任务导航，共享给浏览器、搜索与 Markdown 客户端 |
| `_meta/topic-index.md` | `/topics/` | 源库维护的分类、摘要及空分类说明 |
| `SCHEMA.md` | `/schema/` | 知识库规范 |
| 正式分类中的 Markdown（含子目录） | `/<分类>/<路径>/` | 稳定的文章 URL，旁路提供 `index.md`、`index.mdx` |

不另存首页卡片或热门文章清单，不把整个 `_meta/`、`raw/` 复制进站点。源文档中的站内引用由 `scripts/sync-wiki.ts` 转换；指向公开快照中 `_meta/*.json`（含子目录）的文档链接定位到该 Git 提交的文件。找不到的相对文件链接不会被伪装成有效的公网地址。重命名、合并或下线有外部读者的页面时，在 `public/_redirects` 为旧 HTML 和 Markdown 地址指定合适的后继页。

## 开发与验证

使用 `.nvmrc` 指定的 Node 版本和 `npm ci`。默认源目录是 `/home/lin/wiki`，可用绝对路径 `WIKI_ROOT` 覆盖。

- `npm run dev`：先同步，再在本地阅读；源库另行编辑后重跑 `npm run sync`。
- `npm test`、`npm run typecheck`、`npm run build`：转换回归、类型检查、生成静态站及 Pagefind 索引，最后检查实际 HTML 中每个站内超链接的目标文件（不含锚点有效性与外站可用性）。断链报出来源页及目标，并以非零状态终止构建。
- `npm run test:redirects:cf`：构建后用本地 Cloudflare 静态资源运行时验证兼容跳转。
- `src/content/docs/` 是同步产物，不要手改。没有源仓库时，普通开发/CI 构建可以使用已提交的快照；**这不保证源内容最新**。

## 推荐的长期同步：生产构建拉源，不跨仓推送内容

1. **构建入口**：在 Cloudflare 的干净检出环境中执行 `npm ci && npm run build:wiki`，产物目录 `dist/`。如平台已自动按锁文件安装，构建命令只需 `npm run build:wiki`。`scripts/build-public-wiki.sh` 只读浅克隆公开 Wiki 的 `main`，检查入口文件，用同一份检出生成站点，写入 `/wiki-version.json`（Wiki 与 Web 两个完整 SHA）。拉源、转换或断链检查失败即中止，不退回旧快照。该命令用于一次性工作区，因为构建会刷新本地生成的 Markdown。Pages 直接发布这份 `dist/`；若使用 Workers Static Assets，部署步骤用 `npx wrangler deploy` 发布同一产物，不要再走会重新构建的 `npm run deploy`。
2. **快速触发**：保留 Web 仓库 `main` 变更触发构建；在源 Wiki 的 `main` 推送通过内容检查后，由 CI 请求生产构建钩子。钩子 URL 只存仓库 Secret，不写日志、不传正文；如部署平台不支持钩子，用权限限定到目标仓库的 GitHub App 发 `repository_dispatch` 触发同一构建。静态站只读源仓库，不需要往 Wiki 回写。
3. **漏事件补偿**：建议每小时由一个调度任务读取源 `main` SHA 和线上 `/wiki-version.json`（禁用缓存或缓存穿透）。有差异且无部署进行时才补触发；手工重试也使用同一入口。部署任务按生产环境串行，避免旧构建覆盖新构建。持续不一致或构建失败时通知维护者，不反复高频重试。
4. **切换与回滚**：先在预览环境验证首页、目录、旧地址、搜索和公开附件，再切换生产构建命令和触发器。核对线上 SHA 后停用旧的本地 `post-commit → npm run publish` 跨仓提交链路，避免双写。出现问题时回滚上一个成功的部署（同步暂停触发和对账），根据版本文件定位两个提交，修正后恢复。

**实施边界**：仓库内提供了生产构建命令与断链门禁；构建钩子、周期对账、告警和 Cloudflare 设置须由维护者启用。迁移前仍可用旧 `npm run publish`：它会改写生成文档、提交并推送，不是只读命令。已提交快照只是离线/过渡用途；切换后不要再把它当作生产内容源。
