# nova02640's Blog

个人博客源码。Astro 7 + [AstroPaper](https://github.com/satnaing/astro-paper) 主题，部署在 GitHub Pages。

线上地址：<https://nova02640.github.io/>

## 技术栈

- **Astro 7**（静态输出，零客户端 JS 除了主题/搜索必需的那一点）
- **AstroPaper** 主题（MIT）：极简排版、明/暗双色、Pagefind 全文搜索、标签与归档页
- **Tailwind CSS 4** + 自托管样式变量
- Markdown 内容集合（content collections），带 schema 校验

## 本地开发

```bash
pnpm install
pnpm dev        # 本地预览 http://localhost:4321
pnpm build      # 产出 dist/
pnpm preview    # 预览构建产物
```

> ⚠️ 在无 AVX 指令集的老 CPU（如 Celeron J1900）上，Astro 7 依赖的 rolldown 原生二进制会
> 触发 `Illegal instruction`。用 `./scripts/build-local.sh` 构建——它会自动检测并临时装上
> WASM 绑定（`NAPI_RS_FORCE_WASI=true`）重跑；CI 的 runner 有 AVX，不需要这些。

## 写一篇新文章

在 `src/content/posts/` 下新建 `<slug>.md`，文件名就是 URL（`/<slug>/`）：

```yaml
---
title: "标题"
pubDatetime: 2026-12-03T09:00:00+08:00
description: "一句话摘要，列表页和分享卡片都会用"
tags:
  - 标签1
  - 标签2
---
```

正文用 Markdown；提示框用 callout 语法：

```md
> [!NOTE]
> 普通提示

> [!WARNING]
> 警告
```

## 目录结构

```
astro-paper.config.ts   # 站点标题/描述/作者/社交链接/功能开关
astro.config.ts         # Astro 配置（i18n、sitemap、shiki 代码高亮、字体）
src/content/posts/      # 文章（Markdown）
src/content/pages/      # 独立页面（about 等）
src/i18n/lang/zh-CN.ts  # 界面文案（中文）
public/img/covers/      # 文章配图（备用）
.github/workflows/deploy.yml  # push main → 构建 → 部署 Pages
```

## 与旧版（Hexo + Butterfly）的差异

- 文章 URL 保持 `/<slug>/` 不变，旧链接不会失效
- 不再有封面大图与侧边栏；改为纯文字列表 + 文章目录（TOC）
- 评论（如需要）可接 giscus，本版未启用
- 搜索用 Pagefind（构建时生成索引），不再依赖 hexo-generator-search
