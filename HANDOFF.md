# HANDOFF

更新：2026-11-29 · **v0.5.0 计划写好了，等站主看**（v0.4.0 已发，tag `v0.4.0`）· 本机 Claude Code

> 准则（2026-11-28）：花钱的规矩、清理、引擎带的大文件写在 `CLAUDE.md`「三」「五」（总仓库 `decisions/0011`、`0012`、`0013`）。

## 现在在哪

v0.4.0 发了：取正文、抓取、Tavily 搜索之外，加了站点规则（arXiv、PLOS、AEA、Nature、维基百科、GitHub、公众号）、文献信息、文中的图、多页合并、认出验证页、表格整理。接口变化在 `CHANGELOG.md`「v0.4.0」，修不了的在 `ROADMAP.md`「已知局限」。

下一版 v0.5.0 的计划在 `ROADMAP.md`「v0.5.0」，接三家 App 的大纲在「接三家 App」。站主看过、说开工再做。

## 这一轮（本机：只改计划，没写代码）

照 `docs/web-capabilities.md` 的对比整理结论，站主用提问定了范围（2026-11-29）：

- **v0.5.0 引擎这一版**（全在本机，不花钱）：
  - 缓存（App 持有的 `PageCache`）、段落的稳定编号（用 engine-core v0.5.0 的，和 engine-txt 同一套）、按问题挑段落（`focus`，本机 BM25）、一次取几个网址（`urls`）。
  - 网址的规矩：只取对话里出现过的网址（`SeenUrls`，防外泄）、允许 / 禁止名单、模型发起的守 robots.txt。
  - 跳转时临时收 cookie（修 Nature 那类跳转）、先要 Markdown（Phase 4 和取 HTML 的逐页比，再定默认）。
  - **离屏 WebKit 渲染从 Peck 搬进引擎**，三家共用（站主选的；「渲染归 App」的分工改了，Phase 1 写 `decisions/0009`、改 `CLAUDE.md`）；App 交的后备（Pith 交 Claude 的 `web_fetch`）。
  - 小修：arXiv 网页版公式写两遍、Nature 作者那一行。
  - 不做：DeepSeek 等别家搜索（留在 Peck、Pomelo）、能点能登录的浏览器。
- **接入顺序**改成 Pith → Pomelo → Peck：
  - v0.6.0 接 Pith，并进 Pith 1.3.0，和 engine-txt v0.4.0 同一版（engine-txt 那边的会话同天也定了，`engine-txt/docs/decisions/0010`）。
  - v0.7.0 接 Pomelo。
  - v0.8.0 接 Peck，在 Peck 1.4.0 接 engine-pdf 之后。
  - 三家各自换掉什么、App 那边一起改什么、验收看什么，写在 `ROADMAP.md`「接三家 App」。

改的文件：
- `ROADMAP.md`：版本表；新的 v0.5.0 范围、做法、Phase 表；接三家 App 的大纲；已知局限里两条标了 v0.5.0 修；以后；接入进度；验收清单的 Peck 那条改成 v0.8.0。
- `docs/web-capabilities.md`：「四」开头写了站主定的；Peck 的评测框架已经删了（Peck 2026-11-29），去掉「评测围栏」。
- `docs/design.md`、`docs/toolkit.md`：三家 App 的版本号改成新的。
- 总仓库 `ROADMAP.md`：engine-web 那一行、那一节的版本表、「等站主」。

## 测试

只改了文档，没跑检查。上一轮（v0.4.0 发版）`./scripts/check.sh` 通过：206 次通过、0 个失败、5 个 `#[ignore]`。

## 已知问题

修不了的在 `ROADMAP.md`「已知局限」。上一轮留下的两条（arXiv 网页版公式写两遍、Nature 作者那一行）排进了 v0.5.0 Phase 6。

## 等站主

1. **push**（在 `engine-web` 目录，先推分支再推 tag）：

   ```bash
   git push origin main
   ```

   ```bash
   git push origin v0.4.0
   ```

2. 看 `ROADMAP.md`「v0.5.0」的 Phase 表，说开工再做。

3. 有空照 `ROADMAP.md`「用户验收清单」v0.4.0 那条点一遍（不挡开发）。

## 真实页

快照只在本机、不进 Git。重抓（已有的编号跳过）：

```bash
mkdir -p local/pages/sites && cp docs/real-pages-sites.txt local/pages/sites/urls.txt && ./scripts/snapshot.sh local/pages/sites/urls.txt
```

```bash
cargo run --release --example pages -- local/pages/sites --out local/out/sites
```

旧网址（`docs/real-pages.txt`）的重抓放在 `local/pages/refetch/`，同样的做法：

```bash
mkdir -p local/pages/refetch && cp docs/real-pages.txt local/pages/refetch/urls.txt && ./scripts/snapshot.sh local/pages/refetch/urls.txt
```

## 真跑

密钥只在验收里用：从站主的密钥文件夹复制到会话临时目录里 600 权限的文件，用环境变量交给 `#[ignore]` 的测试。不打印、不写进文档、夹具、日志和错误信息。照 `CLAUDE.md`「五」「花钱的规矩」（v0.4.0 计划不花）。

```bash
install -m 600 ~/Documents/Dataset/Pomelo/key/tavily <会话临时目录>/tavily.key
```

```bash
ENGINE_WEB_TAVILY_KEY_FILE=<会话临时目录>/tavily.key cargo test --release --test real -- --ignored --nocapture
```

## 下一轮

站主说开工后做 v0.5.0 Phase 1：先改工具清单和例子（新参数、新的出错），写 `decisions/0009`–`0011`，改 `CLAUDE.md` 的分工和边界、`design.md`。动手前看 engine-core v0.5.0（段落编号）发了没有：没发，Phase 2 先做缓存，编号等它。

比对的做法照旧：改代码前先跑一遍 `examples/pages` 存底（旧真实页 `local/pages/`、`local/pages/sites/`、`local/pages/refetch/`、合成样本各一份，输出放会话临时目录），改完再跑、逐个比，变了的页逐词数有没有丢字。
