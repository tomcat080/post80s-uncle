# Cloudflare Pages 展示页源码

- 在线教程：https://zhengba-lab.pages.dev/tutorial-fire-hd8-karnak.html
- 项目卡锚点：https://zhengba-lab.pages.dev/#p/fire-hd8-karnak
- 部署项目：`zhengba-lab`
- 部署分支：`main`
- 首次部署时间：2026-12-14

本目录只固化 Fire HD 8 2018 相关的独立教程页、短接图和当时的全站 `app.js` 快照。
完整站点源仍在本机：

```text
/Users/tom-mbp162/WorkBuddy/2026-10-24-11-33-35/site/
```

部署使用 Wrangler 4.163.0：

```bash
node <wrangler>/bin/wrangler.js pages deploy \
  /Users/tom-mbp162/WorkBuddy/2026-10-24-11-33-35/site \
  --project-name=zhengba-lab \
  --branch=main \
  --commit-dirty=true
```
