# HANDOFF

更新于 2026-12-01。**v0.6.1**（tag `v0.6.1`，本机打的、等推）：只改钉 engine-core `v0.5.1`（find 查询那头带横线时找不到的 Bug，engine-word v0.4.0 收尾时发现，站主定当轮修、所有引擎和 App 改钉）；`./scripts/check.sh` 通过，接口和行为别的不变。下面是 v0.6.0 及以前的状态，照旧有效。

> 准则（2026-12-01，总仓库 `docs/decisions/0017`，见 `CLAUDE.md`「二」「三」）：引擎的会话能直接改用到它的 App（Pith、Pomelo、Peck；直接、间接用到和正在接的都算），动之前必读 App 的 `CLAUDE.md`、照它的规矩做；App 没在做新版时改钉、改接口算补丁号，照 App 的规矩装正式版。改已有接口不用再先问，同一轮把用到它的引擎和 App 都改好（在 App 的会话里改照旧先问）。所有引用统一钉最新 tag，用法的差别写进文档。v1.0.0 只是完全体的标志，不冻结。

> 2026-11-30 再更新：**v0.6.0 已发**（tag `v0.6.0`，没推），Pith 1.3.0 第 5 期收尾打的（Pith 的会话里）。这一版引擎只多了下面说的两样（`app_article`、`page_url`），第 5 期没改引擎的代码；Pith 怎么接的写在 `CHANGELOG.md`「v0.6.0」。等站主推 `main` 和 tag `v0.6.0`；Pith 第 7 期改钉它。下一步接 Pomelo、Peck。
>
> 2026-11-30 更新：Pith 1.3.0 第 1、2 期在接 v0.6.0（Pith 的会话里做）。引擎这边加了 `tools::Web::app_article`（`a70d2fe`，`CHANGELOG.md`「v0.6.0（在做）」），`./scripts/check.sh` 三种配置都过；没打 tag，Pith 用 `[patch]` 指本机。第 3 期加了 `Article::page_url`（认出存下的网页原来的网址），Pith 第 5 期收尾打 `v0.6.0`。

## 现在在哪

v0.5.0（缓存、挑段落、网址的规矩、渲染）六期都做完、打了 tag。接口变化和 App 怎么升级在 `CHANGELOG.md`「v0.5.0」，做法在 `docs/decisions/0009`–`0011`，进度和已知局限在 `ROADMAP.md`。下一步是接 Pith（v0.6.0，并进 Pith 1.3.0），站主开 Pith 1.3.0 时在 Pith 的仓库里做。

## 这一轮

**Phase 5 WebKit 渲染、后备**（commit `af41ae2`，做法补进 `decisions/0009` 末尾「Phase 5 实施时定的」）

- `src/render/`：
  - `Renderer`（App 放进 `FetchOptions::renderer`）、`RenderMode`（`Off`、`Auto` 默认、`Always`）、`render()`（规矩和缓存照 `fetch`，渲染过的另存一格）、`webkit()`。
  - `WebKit`（feature `render`）：`sandbox-exec` 里的 `osascript -l JavaScript` 跑 `web_render.js`（从 Peck 搬，改成一个 JSON 参数）。一次一个，取消、超时就杀子进程。
  - `socks.rs`：同步的 SOCKS5 代理，线程只活这一次渲染。照抓取的规矩查地址、钉 IP，禁止名单按主机名拦。
  - 内容规则：页面本身只能在同一个网站；网址里写明的内网拦下；禁止名单每种资源都拦。关 WebRTC。
- 顺序：先照常抓原件，再看要不要渲染。
  - `Auto`：太薄先换 Markdown 版，还薄才渲染；渲染后字没多就留原来的。
  - `render: true`：直接渲染。
  - 验证页不渲染。渲染没成：有字交原页并写一行，没字报 `render_failed`。
- `Fallback` / `Fallen`，放在 `tools::Web::fallback`：`via: auto` 是本机（含渲染）→ Tavily → App 的后备，`urls` 也一样。后备花的钱由 App 管，`web_fetch` 的报价只算 Tavily。
- `FetchedArticle::rendering`（`Rendering`）；`Error` 加 `RenderFailed`、`Unsupported`、`FallbackFailed`。
- 模拟服务 `Fake` 也是渲染器。`Web::default()` 带 WebKit，`Web::new()` 不带。
- `tests/fixtures/pending-examples.json` 的两条写成了 `tests/render.rs` 的测试，文件删了；`web_fetch` 清单加了 `render_failed` 的例子。

**Phase 6 小修、核对、收尾**（这一轮最后一笔 commit，tag `v0.5.0`）

- 公式：`src/html/math.rs`，MathML 里写了 TeX 的只留 TeX（`$…$`、`$$…$$`），LaTeXML 的公式表成一段「`$$公式$$` (1)」。原来 arXiv 网页版写成 `dkd_{k}`。
- 作者：有文献信息时 `byline` 用文献里的作者。Nature 原来是「Hassabis, Demis」，BIS 原来是「By」。
- arXiv 网页版加规则 `latexml`（`src/html/sites/latexml.rs`）：作者读 `.ltx_personname`，站名 `arXiv`。
- 版本 0.5.0；`check.sh` 加了 `fake,render` 配置。
- 文档：`CHANGELOG`、`README`、`ROADMAP`（精简：发过的版本一行一个，已知局限去掉修好的、加了渲染的）、`docs/design.md`、`docs/toolkit.md`、`docs/web-capabilities.md`（engine-web 那一列和结论）。

**上一轮 HANDOFF 留下的**

- 「`render` 在清单里但不起作用」：做了。
- 「太薄时多要一次 Markdown」「缓存不按 Cookie 分开」「不认 `Crawl-delay`」：都是定过的做法，移进 `ROADMAP.md`「已知局限」。

改的文件：
- 新：`src/render/{mod,webkit,socks}.rs`、`src/render/web_render.js`、`src/fallback.rs`、`src/html/math.rs`、`src/html/sites/latexml.rs`、`tests/render.rs`
- 改：`src/{lib,fetch,pages,cache,error,fake}.rs`、`src/tools/{mod,fetch,extract}.rs`、`src/html/{mod.rs,sites/mod.rs}`、`tests/{real,tools_net}.rs`、`tools/web_{fetch,find}.json`、`Cargo.toml`、`Cargo.lock`、`scripts/check.sh`
- 文档：上面列的几份，`docs/decisions/0009`
- 删：`tests/fixtures/pending-examples.json`

## 测试

- `./scripts/check.sh`：**通过**。三种配置（不加 feature、`fake`、`fake,render`），fmt、test、clippy `-D warnings`；合计 489 个通过、13 个 `#[ignore]`。
- 新的测试：
  - `tests/render.rs` 12 个（模拟的渲染器和后备）：自动渲染、`render: true`、验证页不渲染、渲染没成、没有渲染器、缓存和 `fresh`、跳到别的网站、禁止名单、Markdown 版优先、`fetch_article`、后备的三种走法。
  - `src/render/` 的单元测试：内容规则的式样、代理拒内网和禁止名单、沙盒挡 Apple Events。
  - 真开 WebKit 的 5 个（本机起夹具，不联网）：JS 加的字读得到、另一个本机服务连不到、没有 WebRTC、不跳别的网站、禁止名单拦子资源、取消杀子进程。
  - `math`、`latexml` 的单元测试。
- **逐页比**：Phase 4（`ce17b05`，临时 worktree 单独编译）对现在，279 份文件、1116 次调用。文件是 `local/pages/` 三批真实页、Markdown 那批和 `tests/fixtures/html/`，两种模式、默认和 800 字。
  - 42 次不一样，全是这一轮有意改的：arXiv 网页版（公式、作者、规则），以及 7 份文献页的 `byline`（逐个看过，都对了）。
  - 别的逐字节一样。
- **现网**（不花钱，`cargo test --release --features render --test real real_render -- --ignored` 和 `--lib live_webkit -- --ignored`，都过）：
  - crates.io、ESS 数据门户只有脚本外壳，渲染后有正文（约 4 s）。
  - TodoMVC 加 `render: true` 读到侧栏；YC 公司目录只读到筛选栏（列表滚动才加载，记进已知局限）。
  - PubMed 验证页照报 `bot_check`；x.com 被 robots.txt 挡；`localtest.me`（解析到 127.0.0.1）连不到本机服务。
- 没跑：真跑 Tavily（这一版不花钱）。

## 未完成与已知问题

- 修不了的在 `ROADMAP.md`「已知局限」。新加的几条：
  - 渲染只在 Mac 上；
  - 滚动才加载的列表只有第一屏；
  - App 给了代理时不渲染；
  - 太薄、又没有 Markdown 版的页多一次请求；
  - 缓存不按请求头分开；
  - 不认 `Crawl-delay`。
- 渲染约 2–5 s 一页，多页文章每页太薄都会渲染（最多 `max_pages` 页）。

## 等站主

- **push v0.6.1**（engine-core `v0.5.1` 已推；推了以后 Pith、Pomelo、Peck 才能换回钉 tag）：

  ```bash
  cd ~/Documents/GitHub/personal-engine-studio/engine-web && git push origin main && git push origin v0.6.1
  ```

1. **push**（被用的先推；engine-web 现在还没有 App 钉它，先后不要紧）：

   ```bash
   cd ~/Documents/GitHub/personal-engine-studio/engine-web && git push origin main && git push origin v0.5.0
   ```

2. 想看效果：`ROADMAP.md`「用户验收清单」v0.5.0 那条（渲染、挑段落、Markdown 版、公式，都不花钱）。
3. Pith 1.3.0 的计划定了（2026-11-30，Pith `docs/decisions/0044`），站主说「开工」后由 Pith 的会话接 v0.6.0。

## 真实页

快照只在本机、不进 Git：`local/pages/`（旧网址，`refetch/` 是重抓的）、`local/pages/sites/`（v0.4 的站点规则）、`local/pages/markdown/`（Phase 4 比 Markdown 用的 15 个站）。重抓（已有的编号跳过）：

```bash
mkdir -p local/pages/sites && cp docs/real-pages-sites.txt local/pages/sites/urls.txt && ./scripts/snapshot.sh local/pages/sites/urls.txt
```

```bash
cargo run --release --example pages -- local/pages/sites --out local/out/sites
```

## 真跑

密钥只在验收里用：从站主的密钥文件夹复制到会话临时目录里 600 权限的文件，用环境变量交给 `#[ignore]` 的测试；不打印、不写进文档、夹具、日志和错误信息。照 `CLAUDE.md`「五」「花钱的规矩」。

```bash
install -m 600 ~/Documents/Dataset/Pomelo/key/tavily <会话临时目录>/tavily.key
```

```bash
ENGINE_WEB_TAVILY_KEY_FILE=<会话临时目录>/tavily.key cargo test --release --test real -- --ignored --nocapture
```

渲染的现网测试不花钱，不要密钥：

```bash
cargo test --release --features render --test real real_render -- --ignored --nocapture
```

## 下一轮

v0.6.0 接 Pith，在 Pith 的仓库里做（Pith 1.3.0，和 engine-txt v0.4.0 同一版），计划在 Pith `docs/decisions/0044`（全换；文献页手动导入文献库；引擎补认出存下的网页原来的网址；Pith 第 5 期收尾打 tag），这边的摘要在 `ROADMAP.md`「接三家 App」：
- Pith 钉 `v0.5.0`、开 feature `render`；
- Claude 的 `web_fetch` 写成 `Fallback`；
- 一个对话一份 `SeenUrls`，App 一份 `PageCache`。
