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

## 生产同步

Web 仓库的 [Sync public Wiki](https://github.com/on195594/wiki-web/actions/workflows/wiki-sync.yml) 每天北京时间 03:17（UTC 19:17）查看公开 Wiki 的 `main`。无变化直接结束；有变化只提交一个 `wiki-source.sha`，由已有的 Cloudflare Workers Builds 接收 Web `main` 的推送。无需部署密钥、本地 Git hook 或向源仓库写入。需要立即检查时，可在该工作流点 **Run workflow**。

Workers Builds 执行 `npm run build` 时自动选择 `build:wiki`：从源仓库拉取构建时最新的公开 `main`，生成整站，断链即停止。标记文件只负责触发，**实际部署版本**以 [wiki-version.json](https://wiki.keyi.win/wiki-version.json) 中的 Wiki/Web 两个 SHA 为准。本地构建不受影响；手动复现生产流程请在干净工作区运行 `npm run build:wiki`。

发布失败时，在 Cloudflare 重试失败的构建，不需要提交空改动。要暂停源更新触发，可在 Actions 禁用该工作流；GitHub 也可能在公开仓库连续 60 天无活动时暂停定时任务，恢复时选 **Enable workflow** 再手动运行一次。
