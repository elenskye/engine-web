# HANDOFF

更新：2026-11-29 · **v0.5.0 Phase 3、4 做完**（没打 tag；v0.4.0 已发）· 本机 Claude Code

> 准则（2026-11-29）：不再用云端开发，GUIDE 去掉了云端 Claude 那一方（总仓库 `docs/decisions/0014`）。花钱的规矩、清理、引擎带的大文件照旧（`CLAUDE.md`「三」「五」）。

## 现在在哪

v0.5.0（缓存、挑段落、网址的规矩、渲染）的 Phase 1–4 做完。计划在 `ROADMAP.md`「v0.5.0」，下一步 Phase 5（WebKit 渲染、App 交的后备），站主说进入下一期再做。

## 这一轮

**Phase 3 挑段落、一次几个网址**（commit `7a66b92`，细节在 `docs/decisions/0010`）

- **`focus`**：`src/focus.rs`，公开 `engine_web::focus`、`Focus`、`Picked`。
  - 打分：BM25，中文两字一组，英文去复数和 -ing、-ed，问法的词（多少、什么、what）不算。
  - 小标题的分数算给下面的段；参考文献、注释这类小标题下面的段打五折。
  - 挑段：最多 8 段，不到最高分 30% 的不挑。每段带位置、前后各一段；表格的一行带上表头。
  - `max_chars` 放不下就先扔分数低的。一段都对不上就照实说，照常交开头。
- **`urls`**：最多 10 个，一页一节，`max_chars` 先平分、短页省下的匀给别的页。
  - 取不到的写在那一节，全都没取到才报错。
  - Tavily 一次取完；`auto` 只把本机没成的交 Tavily。
  - `data.results` 每个网址一项（成功的就是那一页的 `data`）。
- 渲染那段（`render_as` + `Shape`）`web_extract`、`web_fetch`、`urls` 的每节共用。

**Phase 4 网址的规矩**（细节在 `docs/decisions/0011`，每节末尾「Phase 4」那条）

- **出现过的网址**：`src/seen.rs` 的 `SeenUrls`，放在 `tools::Web::seen`。
  - 工具调用完自动收结果里的网址：链接、图、下一页、搜索结果、跳转去的新网址、DOI 的 doi.org 网址。
  - **模型自己在参数里写的、调用前没出现过的不收**：防把资料拼进网址，再借结果「出现」一次。
  - 没出现过的报 `url_not_seen`。
- **`Origin`**（`User` 默认、`Model`）：工具包里都是 `Model`。
- **名单**：`UrlRules { allow, deny }`，放在 `FetchOptions::rules`；禁止优先，缓存前、每一跳都查，交给 Tavily 的也查。报 `url_blocked`。
- **robots.txt**：`src/robots.rs`，手写 RFC 9309。
  - 只管模型发起的，每一跳都查。
  - 4xx 当全都允许；5xx、429、连不上当全都不允许。
  - 存在 `PageCache` 里 24 小时；App 没给缓存就这一次调用里存。
  - 交给 Tavily 的网址：明写不让的不交；暂时取不到的照交，本机连不上的网站正要靠 Tavily。
- **同一网站**：`same_site` 按可注册域名比（`psl` 2.1.267）。跳转里网站设的 cookie（`src/cookies.rs`）只带给同一可注册域名的下一跳，抓完就丢。
- **Markdown**：比了 41 个网站后问了站主，定「先要网页，太薄再要 Markdown」。
  - 网页要开 JavaScript 或没读到正文时，取网页写的 `rel=alternate` Markdown 版，没有就用 `Accept: text/markdown` 再要一次。
  - Markdown 里没有的元数据照网页补；Markdown 版在缓存里另存一格。
  - `Article` 加了 `markdown_link`、`markdown_source`；`FetchOptions` 加了 `markdown`、`markdown_rescue`（默认开）。
  - YAML 头里读日期、作者。
- 新的错：`Error::NotSeen`、`Blocked`、`RobotsDisallowed`、`RobotsUnreachable`。

**公共接口的变化**（Phase 6 写进 `CHANGELOG.md`；现在还没有 App 用 engine-web）

- 新的类型：`Origin`、`UrlRules`、`SeenUrls`、`focus`、`Focus`、`Picked`。
- `FetchOptions` 加 `origin`、`rules`、`markdown`、`markdown_rescue`；`Article` 加 `markdown_link`、`markdown_source`；`Error` 加四种；`tools::Web` 加 `seen`。
- 行为：`same_site` 放宽到同一可注册域名；`fetch_article` 和工具在网页太薄时多要一次 Markdown 版。

改的文件：`src/{focus,seen,robots,cookies}.rs`（新）、`src/{fetch,cache,error,pages,blocks,article,lib}.rs`、`src/html/{mod,meta}.rs`、`src/tools/{mod,fetch,extract,search}.rs`、`tests/{focus_urls,url_rules}.rs`（新）、`tests/real.rs`、`tests/fixtures/pending-examples.json`（只剩 Phase 5）、`tools/web_{fetch,extract}.json`、`Cargo.toml`、`Cargo.lock`、`CLAUDE.md`、`ROADMAP.md`、`THIRD_PARTY.md`、`docs/{design,toolkit}.md`、`docs/decisions/0010`、`0011`。

## 测试

- `./scripts/check.sh`：**通过**（fmt、两种配置的 test 和 clippy）。
- 新的测试：`tests/focus_urls.rs` 8 个，`tests/url_rules.rs` 11 个，单元测试（focus、robots、cookies、seen、名单、可注册域名、YAML 头、缓存的 Markdown 格和 robots.txt）。
- **不开新功能时结果不变**：用 Phase 2 的版本（临时 worktree 单独编译）对比 252 份文件（`local/pages/` 的真实页和 `tests/fixtures/html/`），两种模式、默认和 800 字的 `max_chars`。
  - Phase 3：文字和 `data` 逐字节一样。
  - Phase 4：504 次里 498 次一样，6 次只多了 `data.markdown_link`（Pew、Rust 论坛的网页写了 Markdown 版），文字一样。
- **`focus` 在真实页上问了 20 句**：19 句答案在挑中的段里，1 句在带出来的前后段里。维基百科问「start」，原文写「established」，记进 `ROADMAP.md`「已知局限」。
- **现网**（不花钱）：
  - Nature 文章页跳 idp 设 cookie 再跳回，读到全文和 34 位作者。
  - DOI 放开 `follow_other_sites` 跳到文章页（`cargo test --release --test real real_nature -- --ignored`，通过）。
  - Stripe、Mintlify 换成 Markdown 全文；Cloudflare 博客照旧读网页，留着日期和站名。
  - Google 的 `/search` 报 `robots_disallowed`。
- 没跑：真跑 Tavily（这一版不花钱）。

## 未完成与已知问题

- `render` 已在清单里，Phase 5 之前不起作用（模型给了照样不渲染）。
- 网页太薄时多要的 Markdown，只在网站真给了 Markdown 时才换；不给的页多花一次请求（每次调用；有缓存时 Markdown 那一格也存）。
- 缓存不按 Cookie、User-Agent 分开存（`decisions/0010`）：App 换了请求头要另建一份或 `clear()`。
- robots.txt 不认 `Crawl-delay`（RFC 9309 没有它）；App 的 `HostPacer` 管间隔。
- 修不了的在 `ROADMAP.md`「已知局限」；Nature 那条标了 Phase 4 修好。

## 等站主

1. **push**（都只推 `main`）：
   - engine-web 两笔：Phase 3 的 `7a66b92`，加上这一轮最后一笔。
   - engine-excel、engine-image、engine-pdf、engine-ppt、engine-word 还各有一笔上一轮的「update dev rules」没推。engine-pdf 上还有别的会话的 v0.9.0，推前看一眼它的 HANDOFF。

   ```bash
   cd ~/Documents/GitHub/personal-engine-studio && for e in engine-web engine-excel engine-image engine-ppt engine-word engine-pdf; do git -C $e push origin main; done
   ```

2. 想看效果的话，在本仓库目录跑下面两条：
   - 第一条看「按 focus 挑了」那几段，「〈票价〉第 12 段（相关）」应当在里面。
   - 第二条看结果开头那行「正文是网站给的 Markdown 版」。

   没问题就说「进入下一期」开 Phase 5。

   ```bash
   cargo run -q --bin engine-web -- call web_extract '{"file":"tests/fixtures/html/zh-news.html","focus":"坐地铁起步多少钱"}'
   ```

   ```bash
   cargo run -q --bin engine-web -- call web_fetch '{"url":"https://docs.stripe.com/payments","max_chars":1500}'
   ```

## 真实页

`local/pages/markdown/`：Phase 4 比 Markdown 用的 15 个站，两种 `Accept` 各存一份（`.md` 是要 Markdown 时回的，`.html` 是要网页时回的，旁边的 `.meta.json` 写了 Content-Type）。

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

站主说进入下一期后做 **Phase 5**：WebKit 渲染和 App 交的后备（`decisions/0009`）。

- 从 Peck 搬 `web_render.js`、`tools/socks.rs`：
  - 离屏 WKWebView，用 `osascript -l JavaScript` 子进程跑，不留数据的存储；
  - 连接都走引擎的 SOCKS5 代理，照内网、名单查；
  - 内容规则拦本机和内网，关 WebRTC，取消就杀子进程。
- 顺序：`needs_js` 先试 Phase 4 的 Markdown 版，还薄才渲染；`render: true` 直接渲染；`via: auto` 是本机 → 渲染 → Tavily → App 的后备。
- 先把 `pending-examples.json` 剩下的两条挪进清单，写成单独的测试。
- 渲染出的 HTML 在 `PageCache` 里另存一格（和 Markdown 版一样的做法）。
