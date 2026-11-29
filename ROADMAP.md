# ROADMAP

现在：**v0.4.0 已发**（tag `v0.4.0`，2026-11-28）：取正文、抓取、Tavily 搜索，站点规则、文中的图、多页合并、认出验证页，六个工具。**v0.5.0 在做**（下面「v0.5.0」）：Phase 1（工具清单和决定）、Phase 2（缓存和段落编号）、Phase 3（挑段落、一次几个网址）、Phase 4（网址的规矩）2026-11-29 做完，下一步 Phase 5（WebKit 渲染、后备），站主说进入下一期再做。之后依次接 Pith（并进 Pith 1.3.0）、Pomelo、Peck。

分工见 `CLAUDE.md`「二」：全在本机做，Codex 实施、本机 Claude 审核、commit、打 tag（2026-11-29 起不用云端，总仓库 `docs/decisions/0014`；v0.2 标「云端」的是当时在云端做的）。

## 版本表

| 版本 | 内容 | 谁做 | 状态 |
| --- | --- | --- | --- |
| v0.1.0 | 计划、设计稿、骨架 | 本机 | 完成（没打 tag） |
| v0.2.0 | **取正文**：字节 → Markdown 正文（表格、链接、代码块不丢）、标题作者日期站名、编码识别、类型判断、「可能要开 JavaScript」提示、`article` / `full` 两种模式；`web_extract`、`web_find`；工具包和命令行 | 云端为主 | **已发**（2026-11-27） |
| v0.3.0 | **抓取和搜索**：`web_fetch`（跳转、超时、大小上限、内网检查、解压 gzip / br）；Tavily 的搜索、取页、爬站、站内地图（`web_search`、`web_crawl`、`web_map`）；报价和 `Usage`；模拟服务 | 本机（站主 2026-11-27 定） | **已发**（2026-11-27） |
| v0.4.0 | **站点规则、图、多页**：文献页（arXiv、期刊、工作论文和智库）、维基百科、GitHub 的 README、issue 和 PR、微信公众号文章；文章里的图；多页文章自动合并（原 v0.5）；认出挡程序的验证页；表格整理 | 本机（站主 2026-11-28 定） | **已发**（2026-11-28） |
| v0.5.0 | **缓存、挑段落、网址的规矩、渲染**：App 持有的缓存、段落的稳定编号、按问题挑段落、一次取几个网址；只取对话里出现过的网址、允许 / 禁止名单、robots.txt；跳转时临时收 cookie、先要 Markdown；离屏 WebKit 渲染脚本页（从 Peck 搬）、App 交的后备 | 本机（站主 2026-11-29 定） | 在做：Phase 1–4 完成 |
| v0.6.0 | 接 Pith（并进 Pith 1.3.0「一个网址进知识库」）：`research/download.rs`、`research/content.rs` 的网页部分、`research/tavily.rs`、`web/mod.rs` 的取页（原 v0.7） | 本机（Pith 仓库） | 大纲 |
| v0.7.0 | 接 Pomelo：`youzi/files.rs::fetch_page`、`youzi/office.rs::web_article`、`youzi/skills/web.rs`、`pub2md/search.rs` 的 Tavily（原 v0.6） | 本机（Pomelo 仓库） | 大纲 |
| v0.8.0 | 接 Peck：`harness/tools/web.rs` 的抓取和取正文、`web_render.js` 和 `tools/socks.rs`、`gateway/search.rs` 的 Tavily（原 v0.5） | 本机（Peck 仓库） | 大纲 |
| v1.0.0 | 完成体：冻结接口和工具清单，三家钉 v1.0.0，全量回归 | 本机 | 大纲 |

每一版都是「新增功能」：分 Phase，只在最后一个 Phase 收尾时打 tag。App 接入是 App 自己的一个版本，程度到时问站主；同一个 App 一次只接一个引擎。接入的顺序 2026-11-29 站主定：先做引擎这一版，再 Pith → Pomelo → Peck（原来是 Peck → Pomelo → Pith）。

## v0.5.0 缓存、挑段落、网址的规矩、渲染（在做，本机）

依据 `docs/web-capabilities.md`（别家 Harness 和三家 App 的对比）。全部在本机做；不花钱：缓存、robots.txt、渲染都在本机，Tavily 只用模拟服务测。

**范围**（站主 2026-11-29 定）：

| 类 | 做什么 | 模型、App 拿到什么 |
| --- | --- | --- |
| 缓存 | App 持有的 `PageCache`（和 `HostPacer` 一样由 App 建、交给引擎）：按网址存原件的字节、响应头、取的时间；时长、条数、总大小由 App 定（默认 15 分钟）；渲染过的另存一份；robots.txt 也存这里 | `offset` 接着读、多页接着读、`web_find` 跟在 `web_fetch` 后面都不重抓；`web_fetch` 加 `fresh: true` 绕过；结果写明「N 分钟前取的」。修掉「已知局限」里「`offset` 接着取会重抓」那条 |
| 段落的稳定编号 | 用 engine-core v0.5.0 的函数（engine-txt v0.3.3 提的那个，`engine-txt/docs/decisions/0010`）：每段一个按内容算的 8 位短编号，同一篇里一样的段加 `-2`、`-3`；网页和文件用同一套，同一段在两边编号一样 | `Block` 加编号字段（和 engine-txt 同名，暂名 `key`），结构化数据里带、不插进正文；网页改版、重抓后没改的段编号不变，Pith 的引用 `[W12]` 记它，重抓后还对得上 |
| 按问题挑段落 | `web_fetch`、`web_extract` 加 `focus`（一句话）：本机按词给各段打分（BM25，中文两字一组），不调模型、免费 | 只交最相关的几段（默认 8 段，照原文顺序），每段带位置和前后各一段；开头写明挑了几段、一共几段、去掉 `focus` 就是全文 |
| 一次取几个网址 | `web_fetch` 加 `urls`（最多 10 个，和 `url` 二选一） | 照顺序一页一节；`max_chars` 按页分，短页用不完的匀给别的页；哪一页取不到写在那一节，整次不算失败 |
| 只取出现过的网址（防外泄） | App 持有、一个对话一份的 `SeenUrls`：App 放用户发的网址，引擎自动放它交回的网址（搜索结果、取回的网页里的链接、下一页、图、GitHub 的接口网址） | 模型发起的取页（`web_fetch`、只给网址的 `web_find`、`web_crawl`、`web_map`，`via: tavily` 也算）网址不在里面就不取，报 `url_not_seen`：先用 `web_search` 搜到它，或请用户贴给你（学 Claude API）。App 不给 `SeenUrls` 就不查 |
| 允许 / 禁止名单 | `FetchOptions` 加域名（含子域名）和网址前缀的允许、禁止；禁止优先，允许名单不空就只取名单里的 | 报 `url_blocked`，写明是哪一条 |
| robots.txt | 模型发起的取页、多页接着抓，先看网站的 robots.txt（照 RFC 9309，认 App 的名字和 `*`，存进缓存）；用户给的网址（App 标「用户」，比如贴一个网址进知识库）照取 | 不让取的报 `robots_disallowed`，写明哪一条规则，请用户自己打开或贴进来 |
| 跳转时临时收 cookie | 同一主域名的子站之间也跟跳转（按公共后缀表，`idp.nature.com` → `www.nature.com`）；一次抓取里网站设的 cookie 带给下一跳，抓完就丢，不存、不带给别的网站 | Nature 这类文献页不再停在第一跳。修掉「已知局限」里 Nature 那条 |
| 网页太薄时再要 Markdown（原「先要 Markdown」） | Phase 4 比过 41 个网站后站主 2026-11-29 改定：照旧先要网页（日期、站名、文献信息都在网页里）；正文太薄（要开 JavaScript、没读到正文）时再要一次网站的 Markdown 版（网页写的 `rel=alternate` 网址，或同一网址 `Accept: text/markdown`），元数据照网页补；YAML 头里读日期、作者 | `Article::markdown_source` 写明正文是网站给的 Markdown 版；Stripe、Mintlify 这类脚本文档站有了全文 |
| WebKit 渲染 | 从 Peck 搬（`decisions/0009` 要写）：离屏 WKWebView（`web_render.js`，`osascript` 子进程），每次新的、不留数据的存储，不带站主的 cookie 和登录；连接都走引擎自己的 SOCKS5 代理（只听 127.0.0.1，地址照抓取的规矩查、钉 IP，名单也照用）；内容规则拦网址里写明的本机和内网地址；关 WebRTC；子进程不能开别的 App、发 Apple Events、碰钥匙串；等网络和页面安静 750 ms、最多 5 s，整次最多 30 s；取消就杀子进程。Mac 专属，feature `render` | `needs_js` 的页自动渲染（App 能关），`web_fetch` 加 `render: true` 主动要；渲染完照同一条路取正文，站点规则照用；结果写明「用 WebKit 渲染过」。认出验证页的不拿渲染再试（不绕网站的防护） |
| 后备 | `via: auto` 的顺序：本机 → 渲染 → Tavily → App 交进来的后备（Pith 交 Claude 的 `web_fetch`） | 结果写明是谁取的 |
| 小修 | arXiv 网页版论文的公式写了两遍（MathML 的字加 TeX，只留 TeX）；有文献信息时，作者那一行用文献里的作者（Nature 现在是 meta 里的「Hassabis, Demis」） | — |

**做法**：

- **先定工具**（Agent First）：`web_fetch` 加 `focus`、`fresh`、`urls`、`render`，`web_extract` 加 `focus`；新的出错 `url_not_seen`、`url_blocked`、`robots_disallowed`、`render_failed`；结果的新字段（段落编号、`cached_at`、`rendered`、`via`）。清单和例子先写、先审，再写实现。
- **App 持有、交给引擎**：`PageCache`、`SeenUrls` 和 `HostPacer` 一样，工具包的上下文 `Web` 多两个字段；不给就是 v0.4 的行为。调用分「用户」「模型」两种来源（`Origin`）：工具包里的调用都算模型，App 直接调 Rust 接口默认算用户；`SeenUrls`、robots.txt 只管模型发起的，名单两种都管。
- **分工改了**（站主 2026-11-29 定）：WebKit 渲染从「归 App」改归引擎；`CLAUDE.md`「六」的边界加一条例外：只在离屏 WebKit 里跑网页自己的脚本、为了让字显示出来，不点、不填、不登录，结果照样是资料。缓存的时长、存不存快照还归 App，引擎只给类型。`decisions/0001` 那一行指到新决定。
- **改了已有行为的两处**：同一主域名的子站也跟跳转、先要 Markdown。现在还没有 App 用 engine-web，写进 `CHANGELOG.md` 就行。
- **依赖**：公共后缀表、robots.txt 的解析（小的就自己写），Phase 1 定，登记 `THIRD_PARTY.md`。段落编号不自己算，钉 engine-core v0.5.0；Phase 2 时它还没发，就先做缓存，编号等它发了再接（不在两边各写一套）。
- **真实页**照 v0.4 的做法：改之前存底，改完逐页比。不开新功能时（不给 `focus`、`SeenUrls`，不渲染），没用上规则的页正文一字不变；先要 Markdown 变了来源的页另外逐页看。

**不做**（站主 2026-11-29 定）：别家搜索（DeepSeek、Brave、Exa）不进引擎，DeepSeek 留在 Peck、Pomelo；能点、能填、能登录的浏览器不做（选的是离屏渲染）。

| Phase | 做什么 | 验收 | 状态 |
| --- | --- | --- | --- |
| 1 底子与决定 | 工具清单的新参数、出错和例子（先审）；`decisions/0009`（渲染进引擎）、`0010`（缓存、段落编号、挑段落、一次几个网址）、`0011`（网址的规矩：出现过的、名单、robots.txt、临时 cookie、先要 Markdown）；`design.md`、`CLAUDE.md` 的分工和边界；依赖定下来 | 清单过 engine-core 的校验；例子写成测试（先 `#[ignore]`） | 完成（2026-11-29）：五份清单加了新参数、出错、结果字段，`web_fetch` 的 `url` 和 `urls` 二选一；还没做的例子写在 `tests/fixtures/pending-examples.json`，`pending_examples`（`#[ignore]`）照跑；`decisions/0009`–`0011`；`CLAUDE.md`「六」、`design.md`；依赖定了 `psl`（Phase 4 加），robots.txt、BM25、SOCKS5 自己写 |
| 2 缓存和段落编号 | `PageCache`；`offset`、`max_pages`、`web_find` 用上；`fresh`；钉 engine-core v0.5.0，`Block` 加编号 | 模拟服务数请求次数：接着读不再发请求；重抓改了一段的网页，别的段编号不变 | 完成（2026-11-29）：`PageCache`（`FetchOptions::cache`、`fresh`、`Fetched::cached_at`）；钉 engine-core tag `v0.5.0`，`Block::key`、工具的 `data.keys` 和 `web_find` 的 `hits[].key`；`tests/cache.rs` 数请求次数；64 页真实页和全部合成样本的正文和 v0.4.0 一字不差 |
| 3 挑段落、一次几个网址 | `focus`（BM25，中文两字一组，前后各一段）；`urls` | 合成样本和真实页：问一句，挑出的几段里有答案的那段；几个网址里有取不到的，照样交回别的 | 完成（2026-11-29）：`src/focus.rs`（BM25、小标题的分数给下面的段、参考文献那几节打折、表格带表头、`max_chars` 放不下先扔分数低的），`engine_web::focus`；`urls`（最多 10 个，字数先平分、短页省下的匀给别的页，取不到的写在那一节，Tavily 一次取完、`auto` 只交没成的）；真实页问 20 句，19 句答案在挑中的段里、1 句在带出来的前后段里；不给 `focus` 时 252 份真实页和合成样本的结果和 Phase 2 逐字节一样 |
| 4 网址的规矩 | `SeenUrls`、`Origin`、允许 / 禁止名单、robots.txt；同一主域名的跳转和临时 cookie；先要 Markdown | 模拟服务：没出现过的不取、名单、robots.txt 的各种写法、cookie 只在一次抓取里；现网：Nature 的 DOI 跳到文章页；给 Markdown 的几个站和取 HTML 的逐页比，定默认要不要 | 完成（2026-11-29）：`SeenUrls`（工具交回的网址自动放进去，模型自己在参数里写的不算）、`Origin`、`UrlRules`、robots.txt（`src/robots.rs`，RFC 9309，存 24 小时；交给 Tavily 的也守，暂时取不到的让 Tavily 取）、`psl` 认可注册域名、一次抓取里的 cookie（`src/cookies.rs`）；Markdown 比了 41 个站，站主定「先要网页，太薄再要 Markdown」；`tests/url_rules.rs`；现网 Nature 文章页和 DOI 都到了全文，Stripe、Mintlify 换成了 Markdown 全文；252 份真实页和合成样本的正文和 Phase 2 一字不差（6 次多了 `data.markdown_link`） |
| 5 WebKit 渲染、后备 | 从 Peck 搬渲染（`web_render.js`、SOCKS5 代理、内容规则、沙盒、取消）；`needs_js` 自动渲染、`render: true`；`via: auto` 的顺序和 App 交的后备 | 本机：几页只有脚本外壳的真实页渲染后有正文；渲染里连不到本机和内网（解析到本机的域名、图片和脚本这类子资源、WebRTC）；取消能杀子进程；验证页不拿渲染再试 | 完成（2026-11-29）：`src/render/`（`Renderer`、`RenderMode`、`WebKit`、同步的 SOCKS5 代理、沙盒）、`Fallback`；crates.io、ESS 数据门户渲染后有正文；本机夹具上验了 JS 加的字、另一个本机服务连不到、WebRTC 关了、不跳别的网站、禁止名单、取消杀子进程；`localtest.me` 连不到本机；做法补进 `decisions/0009` |
| 6 小修、真实核对与收尾 | 公式写两遍、作者那一行；三批真实页和合成样本逐页比；文档（design、toolkit、CHANGELOG、README、工具清单）；`./scripts/check.sh` 三种配置（加 `render`）都过；打 tag | 发 v0.5.0 | 未开始 |

## 接三家 App（v0.6–v0.8，大纲）

接入在 App 的仓库里做，守它自己的 `CLAUDE.md`；程度、Phase 计划到时在 App 那边写、问站主。这里写和引擎有关的：换掉什么、App 那边一起改什么、验收看什么。引擎为接入补的改动跟着当期版本发。

### v0.6.0 接 Pith（并进 Pith 1.3.0「进知识库的路」）

Pith 1.2.0（接 engine-pdf）做完才开；和 engine-txt v0.4.0 并进同一版（站主 2026-11-29 定，`engine-txt/docs/decisions/0010`），两边的段落编号是同一套。

- **换掉**：
  - `research/download.rs` 的网页抓取 → `engine_web::fetch`；Pith 的模拟模式（合成的「示例市」）换成交给引擎的 `Transport`。
  - `research/content.rs` 的网页取字 → `extract`：有 Readability、小标题、位置；事实调查、概念研究要和旧结果逐字一样的地方用 `full` 模式（和 Pith 旧的 `html_text` 逐字一致，`decisions/0003`）。
  - `research/tavily.rs` → 引擎的 Tavily：记进引擎的账本，Pith 的月上限、用量圈照算（做法同 Pith 1.2.0 接 Mathpix）。
  - `web/mod.rs` 对话里的 `web_fetch` → 引擎的工具（总仓库 `decisions/0010`），另给 `web_find`；`web_search` 里 Tavily 那条走引擎，模型自带的搜索留在 Pith。
- **Pith 那边一起改的**：
  - 「一个网址进知识库」：网页的段落块记引擎的位置和段落编号；有文献信息的同时进文献库（题名、作者、DOI；有 PDF 网址的交 engine-pdf 取 PDF）；图的清单给知识库阅读；多页的合成一份、每页标页；列表页、验证页照实告诉用户（验证页请用户从浏览器存网页再导入，走 `web_extract`）。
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

冻结接口和工具清单；三家钉 v1.0.0；全量回归；各 App 的重复实现删完（模型自带的搜索、DeepSeek 搜索照定的留在 App）。

## v0.4.0 站点规则、文章里的图、多页合并（已发，本机）

全部在本机做（站主 2026-11-28 定）。不花钱：只用本机抓取，不真跑 Tavily。真实页只用国际上程序拿得到的，中国大陆有网络问题的网站不抓、不作样本（站主 2026-11-28 定）。

**范围**（站主 2026-11-28 定）：

| 类 | 哪些 | 交回什么 |
| --- | --- | --- |
| 文献页 | arXiv 摘要页；期刊文章页、工作论文和智库的文献页（按网页里通用的 `citation_*`、PRISM 元数据认，不按站名一个个写；PLOS、AEA、Nature 另有去噪声的规则）。知网、万方、维普、PubMed 移出（拿不到真实页，`decisions/0008`） | 题名、作者和机构、关键词、刊名卷期页、报告号、发表日期、DOI、编号、PDF 网址：写在工具结果的标题下面，另作结构化的 `paper` |
| 百科 | 维基百科（中英文） | 正文；信息框读成两列的表；引用角标留着、参考文献放最后；去掉「编辑」、红链的编辑网址、导航框 |
| 代码站 | GitHub 的 README（仓库首页、文件页）和 issue | README 正文，标题是「仓库名 / 文件名」；issue 的标题、状态、提问和每条回复（作者、时间） |
| 公众号 | 微信公众号文章 | 正文、公众号名、作者、发布时间、懒加载的图。它的正文默认藏起来、靠脚本显示，现在可能被当成隐藏元素删掉 |
| 图 | 所有网页 | 每张图的网址、说明、在哪一段（`images`）；正文照旧只留说明；模型要看哪张就用 `web_fetch` 取原件（已经能用） |
| 多页 | 同一网站的「下一页」：`rel=next`、分页栏里的「下一页」、`_2.html`、`?page=2` 这类 | `web_fetch`、`web_find` 自动接着抓、合成一篇（默认最多 10 页，`max_pages: 1` 关掉）；每页开头标「第 2 页」；不跟「下一篇」 |
| 验证页 | 挡程序的验证页（Cloudflare 的「Just a moment...」、PubMed 的「Cookies must be enabled」、公众号的「环境异常」这类；站主 2026-11-28 同意，原计划 Phase 5，提前到 Phase 4 做了） | 报 `bot_check`、写明是哪一家，让模型改用 `via: tavily`（`auto` 自己换），不把那几句话当正文 |

**做法**（`docs/decisions/0008`）：

- 站点规则是 Rust 模块，每站一个，共用一套小工具：按网址和网页特征认站、选正文的根、先清掉站点特有的噪声、读元数据。规则在 Readability 之前跑；认不出、选不到就退回现在的通用做法。
- 只读 HTML（包括网页里的 JSON 数据块，比如 GitHub 新版 issue 页），不另调网站的 API：存好的网页、Peck 用 WebKit 渲染后的 HTML 交给 `web_extract` 也能用上规则。真实页证明 HTML 不够的，在决定里写例外。
- `Article` 加字段，不改已有的：`rule`（用了哪条规则）、`paper`、`images`、`next_page`（这一页里找到的下一页）、`pages`（合并后每页的网址）。
- 多页的位置：第几页 + 这一页里的标题路径和第几段，和单独抓那一页时一样，能逐页核对；写法「第 2 页〈方法〉第 3 段」，只有一页时不写页。
- 合并只走本机抓取：只跟同一网站、网址和第一页像的（同一目录、页号递增）；遇到抓过的网址、和上一页一样的正文就停；逐页查取消；中途哪一页没取到，交回前面几页并写明。`via: tavily` 不合并，交回下一页的网址。
- 知网、万方、维普、PubMed：程序拿不到真实页，移出 v0.4.0（站主 2026-11-28 定），记在下面「以后」。

| Phase | 做什么 | 验收 | 状态 |
| --- | --- | --- | --- |
| 1 底子与决定 | 规则框架和认站；`Article` 的新字段；合成样本的 `.expect.json` 加 `rule`、`paper`、`images`、`next_page`；真实页快照放 `local/pages/sites/`（只抓国际上程序拿得到的）；`decisions/0008` | 框架在合成页上跑通；没有规则的样本结果一字不变 | 完成（2026-11-28） |
| 2 文献页 | 通用的 `citation_*`、PRISM、Dublin Core 元数据 → `paper`；arXiv、PLOS、AEA、Nature 的规则；工具结果里的「文献」几行 | 每站合成页 + 几页真实页，元数据逐项对 | 完成（2026-11-28） |
| 3 百科、代码站、公众号 | 维基百科、GitHub（README、issue）、微信公众号的规则 | 同上 | 完成（2026-11-28）：另加了 GitHub 的代码文件；长 issue 中间没放进网页的写明几条、给接口网址（站主提问定） |
| 4 图与多页 | `images`：懒加载的 `data-src`、`srcset` 取最大的、`figcaption`、去掉图标和 1×1 的统计图、记所在段；认下一页；`fetch_article`（抓 + 取正文 + 合并）；`web_fetch`、`web_find` 加 `max_pages`；工具结果末尾列「文中的图」（前 20 张，多的写还有几张）；认出挡程序的验证页（`bot_check`） | 合成的多页文章和几篇真实的；模拟服务测跟页、停下、取消 | 完成（2026-11-28）：现网合过 @IT 3 页、ComputerBase 4 页、Discourse 7 页；Hacker News 认成列表页不合 |
| 5 真实核对与收尾 | `docs/real-pages.txt` 的旧网址全部重跑：没用上规则的页，正文和 v0.3.0 逐字一样；用上规则的逐页看；文档（design、toolkit、CHANGELOG、README、工具清单）；`./scripts/check.sh` 两种配置都过；打 tag | 发 v0.4.0 | 完成（2026-11-28）：旧网址重抓到 58 页，和 v0.3.0 比没用上规则的一字不差；HANDOFF 留下的问题修了 GitHub 的 PR 页、表格（跨行跨列、没有表头、只放图的行）、列表页不合并、图的段号往回跳、粗体的空格、标题末尾的站名、作者的括号，修不了的移进下面「已知局限」 |

## 已知局限

确认修不了、又不影响用的（站主 2026-11-28 定：从 HANDOFF 移到这里）。能修的写在下面「以后」。

| 局限 | 为什么 | 怎么办 |
| --- | --- | --- |
| 公众号时不时回验证页（同一篇文章这次能抓、下次回「环境异常」） | 微信挡程序；引擎不绕过网站的防护 | 照实报 `bot_check`，模型改用 Tavily 或请用户在浏览器里打开 |
| 知网、万方、维普、PubMed 的文献页 | 程序拿不到真实页（证书、验证码、脚本外壳、cookie 验证，`decisions/0008`） | 站主从浏览器存下来，或 App 渲染后交给 `web_extract`；PubMed 的文献走 PMC |
| Nature 这类先跳到别的子域名设 cookie 的，默认停在第一跳 | 同站只认「只差 `www.`」，引擎不存 cookie（归 App） | v0.5.0 Phase 4 修了：同一可注册域名照跟，一次抓取里临时带网站设的 cookie |
| `focus` 认不出换了说法的（问「start」，原文写「established」） | 按词打分（BM25），不调模型、不认同义词 | 挑中的段前后各带一段，答案常在里面；对不上就换个说法再问，或去掉 `focus` 读全文 |
| 合了几页时用 `offset` 接着取会重抓几页 | 引擎不缓存（归 App） | v0.5.0 Phase 2 修了：App 给了 `PageCache` 就不重抓（不给照旧） |
| Tavily 取页没有标题、代码块被拍成一行；站内地图在有的站上很浅 | Tavily 交回的就是这样（取页只有网址和正文） | 要标题、要代码就本机抓 |
| 门户页退回整个 `<body>` 后，`<div>` 写的导航还在 | 门户页不是文章，Readability 抽不出正文，通用的办法分不清导航和内容 | 门户页本来不该当文章读；要内容就读它链到的文章 |
| `full` 模式把页面外框的 `<h*>` 当小标题 | `full` 是全部文字，和 Pith 旧的 `html_text` 逐字一致（`decisions/0003`） | 要正文用 `article` 模式 |
| 只有一行的表照旧带一行空表头 | 只有一行的表多半是排版用的，改了会动 Readability 的判断（v0.4 Phase 5 试过，丢过脚注） | 不影响读：字都在 |
| 维基百科信息框开头只有一格的行（「Location」这类）成了表前加粗的一段 | Markdown 的表头不能空，这是有意的写法 | — |
| 标题末尾的站名只在网页写了站名（`og:site_name`）或就是域名时去掉 | 不猜站名，免得把标题本身切掉 | — |
| 带站名的作者照网页写（@IT 的「村上純一（PwC），＠IT」） | 网页的 meta 就这么写 | — |

## 以后（没排版本）

- `docs/web-capabilities.md` 里的候选 2026-11-29 都排进了 v0.5.0，或站主定了不做（见 v0.5.0「不做」）。
- 只取出现过的网址防不了模型把资料写进搜索词（Claude API 也一样）；以后要防再说。
- 知网、万方、维普的文献页，PubMed：程序拿不到真实页（`decisions/0008`）。能拿到真实页时再做：站主从浏览器存，或 App（Peck 的 WebKit）渲染后交给 `web_extract`。

## v0.3.0 抓取和搜索（已发，本机）

| Phase | 结果 |
| --- | --- |
| 1 抓取 | `Transport` + 默认的 `Ureq`（系统 TLS、解压、钉地址、截断、逐块查取消）；`fetch`（网址、内网、跳转、同站、上限、`HostPacer`）；feature `fake` 的 `Fake`；`decisions/0006` |
| 2 Tavily | 四个接口、本地报价（照官方计点规则）、按回复记点数、出错分类、可取消的重试；`decisions/0007` |
| 3 工具包 | `web_fetch`、`web_search`、`web_crawl`、`web_map` 四份新清单；`web_find` 可只给网址；`toolkit_with(Web)` |
| 4 真实核对 | 本机抓 72 个网址（58 个读到，没读到的是网站挡、要登录、要开 JavaScript、证书不对）；查出 2 处（react.dev 回 MDX 源文件被认成网页、https 降成 http 的说明不对）已修。真跑 Tavily 四个接口约 6 点（$0.05） |
| 5 收尾 | 文档；`./scripts/check.sh` 两种配置都过；打 tag |

## v0.2.0 取正文（已发）

| Phase | 谁 | 结果 |
| --- | --- | --- |
| 1 骨架与样本 | 云端 | `Error`、`Article` 等类型；合成样本带期望；`examples/pages` |
| 2 取正文 | 云端 | 编码（chardetng，`decisions/0005`）、类型判断、`article` / `full` 两种模式、元数据、分段；Peck、Pith 的测试搬进 `tests/ported.rs` |
| 3 真实网页核对 | 云端 + 本机 | 云端从海外抓 36 页、查出 11 处；本机在国内网络下补到 63 页，又查出 9 处。都改了规则、配了合成样本（网址在 `docs/real-pages.txt`） |
| 4 工具包与 find | 云端 | 钉 engine-core `v0.2.0`；两份工具清单、`find`、命令行、`docs/toolkit.md` |
| 5 收尾 | 本机 | 合并 `cloud/v0.2`；`src/html.rs` 拆成 `src/html/` 四个模块；Mac 上 `./scripts/check.sh` 过；打 tag |

## 各 App 接入进度

| App | 接哪一版 | 状态 |
| --- | --- | --- |
| Pith | v0.6.0（Pith 1.3.0） | 没开始（等 Pith 1.2.0 做完） |
| Pomelo | v0.7.0 | 没开始 |
| Peck | v0.8.0 | 没开始（排在 Peck 1.4.0 接 engine-pdf 之后） |

## 用户验收清单

要站主亲自看、亲自做的，不挡开发：

- [ ] v0.2.0：把几份常看的网页存下来（浏览器的「存储为…」，格式选网页源码，不要网页归档），在本仓库目录的终端里跑 `cargo run -q --bin engine-web -- call web_extract '{"file":"<路径>","url":"<网址>"}'`，看正文对不对、有没有把导航和广告当正文；再把 `web_extract` 换成 `web_find`、加 `"query":"<文章里的一句话>"`，看找到的段落对不对。本机已核对过的 63 页的结果在 `local/out/`（每页一个 `.article.md`），也可以直接翻。
- [ ] v0.3.0：在本仓库目录跑 `cargo run -q --bin engine-web -- call web_fetch '{"url":"<常看的网页>"}'`，看正文对不对；再跑 `ENGINE_KEY_TAVILY="$(cat ~/Documents/Dataset/Pomelo/key/tavily)" cargo run -q --bin engine-web -- call web_search '{"query":"<一个问题>"}' --yes`，看结果和 `usage` 里的花费；爬站 `web_crawl` 不加 `--yes` 应当只报价。
- [ ] v0.4.0：在本仓库目录跑 `cargo run -q --bin engine-web -- call web_fetch '{"url":"https://arxiv.org/abs/1706.03762"}'`，看开头「文献：」几行（作者、出处、编号、PDF）和正文（摘要、Comments 那几项、提交记录）对不对；再换一篇你常看的期刊文章（Nature、PLOS、AEA 这类）看「文献」几行和正文开头有没有菜单、指标这类杂项。再看 Phase 3、4 的：`call web_fetch '{"url":"https://en.wikipedia.org/wiki/World_Bank"}'` 看信息框是不是两列的表、角标和参考文献对不对得上；`'{"url":"https://github.com/BurntSushi/ripgrep/issues/176"}'` 看每条回复的作者时间、中间缺的那一行，`'{"url":"https://github.com/rust-lang/rfcs/pull/2457"}'` 看 PR 的合并人、代码评审的回复写了哪个文件、中间缺 697 条那一行；`'{"url":"https://arxiv.org/html/1706.03762v7"}'` 看表 1、表 2 是不是成了表；`'{"url":"https://www.computerbase.de/artikel/gaming/anno-117-erwachen-des-deltas-benchmark-test.100089/"}'` 看是不是合成了 4 页、结果末尾「文中的图」的网址能不能打开；`'{"url":"https://pubmed.ncbi.nlm.nih.gov/34265844/"}'` 应当报 `bot_check`；再找一篇公众号文章试（有时会报 `bot_check`，那是微信回了验证页）。
- [ ] v0.8.0：Peck 正式版里让模型搜一次、读一页，引用的网址对；内网地址被拒。
