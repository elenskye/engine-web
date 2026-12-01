# ROADMAP

现在：**v0.6.1**（2026-12-01，tag `v0.6.1`）只改钉 engine-core `v0.5.1`（find 查询那头带横线时找不到），别的照旧。上一版：**v0.6.0 已发**（tag `v0.6.0`，2026-11-30）：接 Pith 1.3.0（`Web::app_article`、`Article::page_url`），Pith 第 5 期收尾打的 tag；下一步 Pomelo、Peck。上一版 **v0.5.0**（2026-11-29）：缓存、段落的稳定编号、按问题挑段落、一次几个网址、网址的规矩（出现过的、名单、robots.txt、同一可注册域名的跳转和临时 cookie、太薄再要 Markdown）、离屏 WebKit 渲染、App 的后备。下一步接 Pith（v0.6.0，并进 Pith 1.3.0），再 Pomelo、Peck。

分工见 `CLAUDE.md`「二」：全在本机做，Codex 实施、本机 Claude 审核、commit、打 tag（2026-11-29 起不用云端，总仓库 `docs/decisions/0014`）。每版的接口变化在 `CHANGELOG.md`，做法在 `docs/decisions/`。

## 版本表

| 版本 | 内容 | 状态 |
| --- | --- | --- |
| v0.1.0 | 计划、设计稿、骨架 | 完成（没打 tag） |
| v0.2.0 | **取正文**：Markdown 正文、元数据、编码、类型、`needs_js`、两种模式；`web_extract`、`web_find`；工具包和命令行 | 已发（2026-11-27） |
| v0.3.0 | **抓取和搜索**：`web_fetch`（跳转、内网、上限、解压）；Tavily 的搜索、取页、爬站、地图；报价和 `Usage`；模拟服务 | 已发（2026-11-27） |
| v0.4.0 | **站点规则、图、多页**：文献页、维基百科、GitHub、公众号；文中的图；多页合并；验证页；表格整理 | 已发（2026-11-28） |
| v0.5.0 | **缓存、挑段落、网址的规矩、渲染**（下面「v0.5.0」） | 已发（2026-11-29） |
| v0.6.0 | 接 Pith（并进 Pith 1.3.0「进知识库的路」） | ✓ 已发（2026-11-30） |
| v0.7.0 | 接 Pomelo | 大纲 |
| v0.8.0 | 接 Peck | 大纲 |
| v1.0.0 | 完全体：接口和工具清单审一遍，三家改钉 v1.0.0，全量回归；之后转维护、不冻结（总仓库 `decisions/0017`） | 大纲 |

每一版都是「新增功能」：分 Phase，只在最后一个 Phase 收尾时打 tag。App 接入是 App 自己的一个版本，程度到时问站主；同一个 App 一次只接一个引擎。接入顺序（站主 2026-11-29 定）：Pith → Pomelo → Peck。

## v0.5.0 缓存、挑段落、网址的规矩、渲染（已发，本机）

范围站主 2026-11-29 定（依据 `docs/web-capabilities.md` 的对比）；做法见 `docs/decisions/0009`–`0011`，接口和行为的变化见 `CHANGELOG.md`。不做：别家搜索（DeepSeek、Brave、Exa，DeepSeek 留在 Peck、Pomelo）、能点能填能登录的浏览器。

| Phase | 做什么 | 结果 |
| --- | --- | --- |
| 1 底子与决定 | 工具清单的新参数、出错和例子（先审）；`decisions/0009`（渲染进引擎）、`0010`（缓存、段落编号、挑段落、一次几个网址）、`0011`（网址的规矩：出现过的、名单、robots.txt、临时 cookie、先要 Markdown）；`design.md`、`CLAUDE.md` 的分工和边界；依赖定下来 | 完成（2026-11-29）：五份清单加了新参数、出错、结果字段，`web_fetch` 的 `url` 和 `urls` 二选一；还没做的例子写在 `tests/fixtures/pending-examples.json`，`pending_examples`（`#[ignore]`）照跑；`decisions/0009`–`0011`；`CLAUDE.md`「六」、`design.md`；依赖定了 `psl`（Phase 4 加），robots.txt、BM25、SOCKS5 自己写 |
| 2 缓存和段落编号 | `PageCache`；`offset`、`max_pages`、`web_find` 用上；`fresh`；钉 engine-core v0.5.0，`Block` 加编号 | 完成（2026-11-29）：`PageCache`（`FetchOptions::cache`、`fresh`、`Fetched::cached_at`）；钉 engine-core tag `v0.5.0`，`Block::key`、工具的 `data.keys` 和 `web_find` 的 `hits[].key`；`tests/cache.rs` 数请求次数；64 页真实页和全部合成样本的正文和 v0.4.0 一字不差 |
| 3 挑段落、一次几个网址 | `focus`（BM25，中文两字一组，前后各一段）；`urls` | 完成（2026-11-29）：`src/focus.rs`（BM25、小标题的分数给下面的段、参考文献那几节打折、表格带表头、`max_chars` 放不下先扔分数低的），`engine_web::focus`；`urls`（最多 10 个，字数先平分、短页省下的匀给别的页，取不到的写在那一节，Tavily 一次取完、`auto` 只交没成的）；真实页问 20 句，19 句答案在挑中的段里、1 句在带出来的前后段里；不给 `focus` 时 252 份真实页和合成样本的结果和 Phase 2 逐字节一样 |
| 4 网址的规矩 | `SeenUrls`、`Origin`、允许 / 禁止名单、robots.txt；同一主域名的跳转和临时 cookie；先要 Markdown | 完成（2026-11-29）：`SeenUrls`（工具交回的网址自动放进去，模型自己在参数里写的不算）、`Origin`、`UrlRules`、robots.txt（`src/robots.rs`，RFC 9309，存 24 小时；交给 Tavily 的也守，暂时取不到的让 Tavily 取）、`psl` 认可注册域名、一次抓取里的 cookie（`src/cookies.rs`）；Markdown 比了 41 个站，站主定「先要网页，太薄再要 Markdown」；`tests/url_rules.rs`；现网 Nature 文章页和 DOI 都到了全文，Stripe、Mintlify 换成了 Markdown 全文；252 份真实页和合成样本的正文和 Phase 2 一字不差（6 次多了 `data.markdown_link`） |
| 5 WebKit 渲染、后备 | 从 Peck 搬渲染（`web_render.js`、SOCKS5 代理、内容规则、沙盒、取消）；`needs_js` 自动渲染、`render: true`；`via: auto` 的顺序和 App 交的后备 | 完成（2026-11-29）：`src/render/`（`Renderer`、`RenderMode`、`WebKit`、同步的 SOCKS5 代理、沙盒）、`Fallback`；crates.io、ESS 数据门户渲染后有正文；本机夹具上验了 JS 加的字、另一个本机服务连不到、WebRTC 关了、不跳别的网站、禁止名单、取消杀子进程；`localtest.me` 连不到本机；做法补进 `decisions/0009` |
| 6 小修、真实核对与收尾 | 公式写两遍、作者那一行；三批真实页和合成样本逐页比；文档（design、toolkit、CHANGELOG、README、工具清单）；`./scripts/check.sh` 三种配置（加 `render`）都过；打 tag | 完成（2026-11-29）：MathML 只留 TeX（`src/html/math.rs`，LaTeXML 的公式表成一段）、有文献信息时作者用文献里的、arXiv 网页版加规则 `latexml`；三批真实页、Markdown 那批和合成样本 279 份 1116 次调用和 Phase 4 逐页比，只有这两处变了；文档；`./scripts/check.sh` 三种配置都过；打 tag `v0.5.0` |

## 接三家 App（v0.6–v0.8，大纲）

接入在 App 的仓库里做，守它自己的 `CLAUDE.md`；程度、Phase 计划到时在 App 那边写、问站主。这里写和引擎有关的：换掉什么、App 那边一起改什么、验收看什么。引擎为接入补的改动跟着当期版本发。

### v0.6.0 接 Pith（并进 Pith 1.3.0「进知识库的路」）

和 engine-txt v0.4.0 并进同一版（站主 2026-11-29 定，`engine-txt/docs/decisions/0010`），两边的段落编号是同一套。Phase 计划在 Pith 的 `docs/decisions/0044`（站主 2026-11-30 定，看那一份就够）：**全换**（下面「换掉」都在 1.3.0 做）；网页文献页**只进知识库**，在知识库里单选多选「导入文献库」（不自动进）；文章里的图存下、给能看图的模型；Pith 第 5 期收尾打 tag `v0.6.0`。

- **引擎补的**：存下的网页认出原来的网址（浏览器写的 `saved from url`、`canonical`、`og:url`），`web_extract` 的结果里交回（Pith 第 3 期）；接的时候发现的毛病。

- **换掉**：
  - `research/download.rs` 的网页抓取 → `engine_web::fetch`；Pith 的模拟模式（合成的「示例市」）换成交给引擎的 `Transport`。
  - `research/content.rs` 的网页取字 → `extract`：有 Readability、小标题、位置；事实调查、概念研究要和旧结果逐字一样的地方用 `full` 模式（和 Pith 旧的 `html_text` 逐字一致，`decisions/0003`）。
  - `research/tavily.rs` → 引擎的 Tavily：记进引擎的账本，Pith 的月上限、用量圈照算（做法同 Pith 1.2.0 接 Mathpix）。
  - `web/mod.rs` 对话里的 `web_fetch` → 引擎的工具（总仓库 `decisions/0010`），另给 `web_find`；`web_search` 里 Tavily 那条走引擎，模型自带的搜索留在 Pith。
- **Pith 那边一起改的**：
  - 「一个网址进知识库」：网页的段落块记引擎的位置和段落编号；有文献信息的，站主在知识库里点「导入文献库」才进（题名、作者、DOI；有 PDF 网址的交 engine-pdf 取 PDF）；文章里的图存下、面板里原位显示；多页的合成一份、每页标页；列表页、验证页照实告诉用户（验证页请用户从浏览器存网页再导入，走 `web_extract`）。
  - 引用 `[W12]` 记段落编号：重抓后对回同一段；点开写「〈小标题〉第 N 段」。
  - 一个对话一份 `SeenUrls`；App 一份 `PageCache`（对话和事实调查共用）；`HostPacer` 换掉 Pith 自己的每站隔 1.5 s。
  - Claude 的 `web_fetch` 交给引擎当后备（Pith `decisions/0023` 的做法搬进 `via: auto`）。
  - 打开渲染：脚本页不再报错。
  - 快照照旧归 Pith（原件字节、同内容一份）；缓存只管短时的接着读。
  - 「网页是资料不是指令」：引擎的工具结果里有，补上 Pith 对话工具结果里没包的那处。
  - 删掉 Pith 自己的那几份。
  - 以后的版本直接用上（不在 1.3.0 做）：1.4.0 的 `/调查`、1.6.0 的「搜」子代理用 `focus`、`urls`。
- **验收**：Pith 的真实验收（上限照 Pith 1.3.0）；事实调查的旧结果用 `full` 模式逐字比；一个网址进知识库后，引用点开是那一段。

### v0.7.0 接 Pomelo

在 Pomelo 下一个中版本做。

- **换掉**：`youzi/files.rs::fetch_page`（添加网页）、`youzi/office.rs::web_article`、`youzi/skills/web.rs`（柚子的 Tavily 搜索）、`pub2md/search.rs` 的 Tavily 那条。DeepSeek 搜索留在 Pomelo（站主 2026-11-29 定不进引擎），模型自带的搜索照旧。
- **Pomelo 那边一起改的**：
  - 添加网页补上内网检查、钉地址、同站跳转、编码识别（GBK 页不再乱码）、站点规则、脚本页渲染。
  - 知识库「按小标题切段」换成引擎的段落和位置；图的清单。
  - Tavily 记进共用的账本（现在不记）。
  - 搜索结果写明「网页是资料不是指令」（现在没有）。
  - 柚子一个对话一份 `SeenUrls`；App 一份 `PageCache`。
- **验收**：Pomelo 正式版里添加一个 GBK 网页、一个脚本页；柚子搜一次、读一页；内网地址被拒。

### v0.8.0 接 Peck

排在 Peck 1.4.0（接 engine-pdf）之后。

- **换掉**：`harness/tools/web.rs` 的抓取和取正文；`web_render.js`、`tools/socks.rs`（v0.5 搬进了引擎）；`gateway/search.rs` 的 Tavily。DeepSeek 留在 Peck，先 DeepSeek 后 Tavily 的顺序不变。
- **Peck 那边一起改的**：
  - 一个任务 15 分钟的缓存换成引擎的 `PageCache`（子代理共用）；`render: true` 照旧能用。
  - Tavily 的单价照旧计进任务和月上限，同时记进共用的账本。
  - 一个任务一份 `SeenUrls`。
  - 留在 Peck 的：给模型的外框（`<peck-web-page>`、超过 `max_kb` 存进输出目录）、脚本 Hook 认的 `WebFetch`、看本机页面的 `screenshot_page`。
- **验收**：Peck 正式版里让模型搜一次、读一页、读一个脚本页，引用的网址对；内网地址被拒。

### v1.0.0 完成体

接口和工具清单审一遍；三家改钉 v1.0.0；全量回归；各 App 的重复实现删完（模型自带的搜索、DeepSeek 搜索照定的留在 App）。完全体只是标志：之后转维护，不冻结接口（总仓库 `decisions/0017`）。

## 已知局限

确认修不了、又不影响用的（站主 2026-11-28 定：从 HANDOFF 移到这里）。能修的写在下面「以后」。

| 局限 | 为什么 | 怎么办 |
| --- | --- | --- |
| 公众号时不时回验证页（同一篇文章这次能抓、下次回「环境异常」） | 微信挡程序；引擎不绕过网站的防护 | 照实报 `bot_check`，模型改用 Tavily 或请用户在浏览器里打开 |
| 知网、万方、维普、PubMed 的文献页 | 程序拿不到真实页（证书、验证码、脚本外壳、cookie 验证，`decisions/0008`） | 站主从浏览器存下来，或 App 渲染后交给 `web_extract`；PubMed 的文献走 PMC |
| `focus` 认不出换了说法的（问「start」，原文写「established」） | 按词打分（BM25），不调模型、不认同义词 | 挑中的段前后各带一段，答案常在里面；对不上就换个说法再问，或去掉 `focus` 读全文 |
| Tavily 取页没有标题、代码块被拍成一行；站内地图在有的站上很浅 | Tavily 交回的就是这样（取页只有网址和正文） | 要标题、要代码就本机抓 |
| 门户页退回整个 `<body>` 后，`<div>` 写的导航还在 | 门户页不是文章，Readability 抽不出正文，通用的办法分不清导航和内容 | 门户页本来不该当文章读；要内容就读它链到的文章 |
| `full` 模式把页面外框的 `<h*>` 当小标题 | `full` 是全部文字，和 Pith 旧的 `html_text` 逐字一致（`decisions/0003`） | 要正文用 `article` 模式 |
| 只有一行的表照旧带一行空表头 | 只有一行的表多半是排版用的，改了会动 Readability 的判断（v0.4 Phase 5 试过，丢过脚注） | 不影响读：字都在 |
| 维基百科信息框开头只有一格的行（「Location」这类）成了表前加粗的一段 | Markdown 的表头不能空，这是有意的写法 | — |
| 标题末尾的站名只在网页写了站名（`og:site_name`）或就是域名时去掉 | 不猜站名，免得把标题本身切掉 | — |
| 带站名的作者照网页写（@IT 的「村上純一（PwC），＠IT」） | 网页的 meta 就这么写 | — |
| 渲染只在 Mac 上、要 App 开 feature `render` 并交渲染器 | WebKit 是系统的，引擎用 `osascript` 子进程开它（`decisions/0009`） | 别的平台报 `render_failed`，换 `via: tavily` |
| 渲染等页面安静 750 ms、最多 5 s 就取：滚动才加载的列表只有第一屏（YC 公司目录只读到筛选栏） | 不点、不滚动（只为让字显示出来，`decisions/0009`） | 要全的换 `via: tavily`，或请用户从浏览器存网页再 `web_extract` |
| App 给了代理（`FetchOptions::proxy`）时不渲染 | 渲染里的连接走引擎自己的代理，不经过 App 的；宁可不渲染也不绕开它 | 三家现在都不给代理；以后要再接上游代理 |
| 网页太薄、网站又不给 Markdown 版时，多花一次请求（再要一次 Markdown） | 先要网页拿元数据，太薄才问 Markdown（站主 2026-11-29 定） | 给了缓存时这一格也存，接着读不再要 |
| 缓存不按 Cookie、User-Agent 分开存 | 一份缓存对一套请求头（`decisions/0010`） | App 换了请求头另建一份或 `clear()` |
| robots.txt 不认 `Crawl-delay` | RFC 9309 没有它 | 间隔由 App 的 `HostPacer` 管 |

## 以后（没排版本）

- 只取出现过的网址防不了模型把资料写进搜索词（Claude API 也一样）；以后要防再说。
- 知网、万方、维普的文献页，PubMed：程序拿不到真实页（`decisions/0008`）。可以试：站主从浏览器存网页交给 `web_extract`。
- 渲染接上 App 的上游代理（App 真要给代理时再做）。

## 各 App 接入进度

| App | 接哪一版 | 状态 |
| --- | --- | --- |
| Pith | v0.6.0（Pith 1.3.0） | Pith 第 1、2 期做完（2026-11-30）：事实调查、概念研究、对话的抓取、取正文、Tavily 都换成引擎的；引擎补了 `Web::app_article`（`a70d2fe`）。第 3 期补了 `Article::page_url`（存下的网页原来的网址）；第 5 期收尾打了 tag `v0.6.0`（2026-11-30），Pith 第 7 期改钉 |
| Pomelo | v0.7.0 | 没开始 |
| Peck | v0.8.0 | 没开始（排在 Peck 1.4.0 接 engine-pdf 之后） |

## 用户验收清单

要站主亲自看、亲自做的，不挡开发：

- [ ] v0.2.0：把几份常看的网页存下来（浏览器的「存储为…」，格式选网页源码，不要网页归档），在本仓库目录的终端里跑 `cargo run -q --bin engine-web -- call web_extract '{"file":"<路径>","url":"<网址>"}'`，看正文对不对、有没有把导航和广告当正文；再把 `web_extract` 换成 `web_find`、加 `"query":"<文章里的一句话>"`，看找到的段落对不对。本机已核对过的 63 页的结果在 `local/out/`（每页一个 `.article.md`），也可以直接翻。
- [ ] v0.3.0：在本仓库目录跑 `cargo run -q --bin engine-web -- call web_fetch '{"url":"<常看的网页>"}'`，看正文对不对；再跑 `ENGINE_KEY_TAVILY="$(cat ~/Documents/Dataset/Pomelo/key/tavily)" cargo run -q --bin engine-web -- call web_search '{"query":"<一个问题>"}' --yes`，看结果和 `usage` 里的花费；爬站 `web_crawl` 不加 `--yes` 应当只报价。
- [ ] v0.4.0：在本仓库目录跑 `cargo run -q --bin engine-web -- call web_fetch '{"url":"https://arxiv.org/abs/1706.03762"}'`，看开头「文献：」几行（作者、出处、编号、PDF）和正文（摘要、Comments 那几项、提交记录）对不对；再换一篇你常看的期刊文章（Nature、PLOS、AEA 这类）看「文献」几行和正文开头有没有菜单、指标这类杂项。再看 Phase 3、4 的：`call web_fetch '{"url":"https://en.wikipedia.org/wiki/World_Bank"}'` 看信息框是不是两列的表、角标和参考文献对不对得上；`'{"url":"https://github.com/BurntSushi/ripgrep/issues/176"}'` 看每条回复的作者时间、中间缺的那一行，`'{"url":"https://github.com/rust-lang/rfcs/pull/2457"}'` 看 PR 的合并人、代码评审的回复写了哪个文件、中间缺 697 条那一行；`'{"url":"https://arxiv.org/html/1706.03762v7"}'` 看表 1、表 2 是不是成了表；`'{"url":"https://www.computerbase.de/artikel/gaming/anno-117-erwachen-des-deltas-benchmark-test.100089/"}'` 看是不是合成了 4 页、结果末尾「文中的图」的网址能不能打开；`'{"url":"https://pubmed.ncbi.nlm.nih.gov/34265844/"}'` 应当报 `bot_check`；再找一篇公众号文章试（有时会报 `bot_check`，那是微信回了验证页）。
- [ ] v0.5.0：在本仓库目录跑下面几条（不花钱）。渲染：`cargo run -q --features render --bin engine-web -- call web_fetch '{"url":"https://crates.io/crates/serde"}'`，开头应有「渲染：用 WebKit 渲染过」、正文是 serde 的说明；挑段落：`call web_extract '{"file":"tests/fixtures/html/zh-news.html","focus":"坐地铁起步多少钱"}'`，「〈票价〉第 12 段（相关）」在里面；Markdown 版：`call web_fetch '{"url":"https://docs.stripe.com/payments","max_chars":1500}'`，开头写「正文是网站给的 Markdown 版」；公式：`call web_fetch '{"url":"https://arxiv.org/html/1706.03762v7","focus":"scaled dot-product attention"}'`，公式是 `$\sqrt{d_{k}}$` 这样的 TeX、只写一遍，作者那一行是八位作者。
- [ ] v0.8.0：Peck 正式版里让模型搜一次、读一页，引用的网址对；内网地址被拒。
