# 0011 网址的规矩：出现过的网址、名单、robots.txt、跳转时的 cookie、先要 Markdown

2026-11-29，v0.5 Phase 1。范围站主定（2026-11-29 提问，`ROADMAP.md`「v0.5.0」）；做法由本机 Claude 定，Phase 4 实施，有出入再补进这里。

## 谁发起的（`Origin`）

- 每次取页分「用户」「模型」两种：工具包里的调用都算模型；App 直接调 Rust 接口默认算用户（`FetchOptions::origin`，默认 `User`），比如用户贴一个网址进知识库。
- 出现过的网址、robots.txt 只管模型发起的；允许 / 禁止名单两种都管。

## 只取出现过的网址（`SeenUrls`，防外泄）

- 学 Claude API 的 web fetch：模型只能取对话里出现过的网址，不能把资料拼进网址里带出去。
- **App 持有、一个对话一份**：`Arc<SeenUrls>` 放进 `Web`。工具包是按 `Web` 建的，所以 App 一个对话建一份工具包（`toolkit_with` 只是读清单、很快），或者不给 `SeenUrls`（就不查）。
- **谁往里放**：App 放用户发的网址（`SeenUrls::add_text` 从一段话里认出网址）；引擎自动放它交回的网址：搜索结果、取回的网页里的链接、下一页、图、GitHub 接口的网址、`web_map` 列出的、`web_crawl` 每页的。
- **怎么比**：网址照 `url` 规范化（协议、主机小写，去掉默认端口和 `#…`）后整串一样才算；同一网站里的跳转跟着走（起点出现过就行）。
- **管哪些**：`web_fetch`（`via: tavily` 也算）、只给网址的 `web_find`、`web_crawl`、`web_map` 的起点。不在里面报 `url_not_seen`：先用 `web_search` 搜到它，或请用户贴给你。
- 防不了模型把资料写进搜索词（Claude API 也一样），记在 `ROADMAP.md`「以后」。

## 允许 / 禁止名单（`FetchOptions::rules`）

- App 的设置：每条是域名（含子域名，`example.com` 管 `a.example.com`）或网址前缀（`https://example.com/docs/`）。
- **禁止优先**；允许名单不空就只取名单里的。每一跳都查，渲染时代理也照它查（`0009`）。
- 报 `url_blocked`，说明里写是哪一条。

## robots.txt

- **模型发起的取页、多页接着抓**先看网站的 robots.txt；用户发起的照取。
- **照 RFC 9309**：按 User-Agent 的产品名（App 的 UA 第一段，如 `Pith`）找组，找不到用 `*`；同一组里最长的规则胜，一样长时允许胜；认 `*` 和 `$`；只读前 500 KiB。取的时候跟最多 5 次跳转。
- **取不到时**：4xx（含 404）当全都允许；5xx、连不上当全都不允许（RFC 的规矩），报 `robots_disallowed` 时说明里写「网站的 robots.txt 暂时取不到」。
- robots.txt 也存进 `PageCache`（最多 24 小时）；没给缓存就每次取。规则自己写（RFC 9309 很小），不引依赖。
- 报 `robots_disallowed`，说明里写是哪一条规则；请用户自己打开或贴进来，不换办法绕过。

## 跳转时临时收 cookie、同一主域名也跟（修 Nature）

- **同一网站**从「只差 `www.`」放宽到「同一个可注册域名」：按公共后缀表算（`psl`），`idp.nature.com` → `www.nature.com` 跟，`a.github.io` → `b.github.io` 不跟（`github.io` 本身是公共后缀）。https 降成 http 照旧不跟。
- **一次抓取里**网站设的 cookie（`Set-Cookie`）带给同一可注册域名的下一跳（`Domain`、`Path`、`Secure` 照规矩，只认名字和值），这次抓完就丢：不存、不进缓存、不带给别的网站。App 自己给的 Cookie 头照旧（跟到别的网站不带）。
- 改了已有行为：现在还没有 App 用 engine-web，写进 `CHANGELOG.md`。

## 先要 Markdown

- 认不出站点规则的网址，`Accept` 先要 Markdown（`text/markdown, text/html;q=0.9`，学 Peck）；网站给了就直接切段，标题、日期从 front matter 读，`Article` 写明正文是网站给的 Markdown。
- Phase 4 拿给 Markdown 的几个站和取 HTML 的结果逐页比：丢作者日期、文献信息的多，就改成默认不要、App 能开。

## 依赖

- `psl`（`^2.1.267`，MIT OR Apache-2.0）：公共后缀表编进库里，不用运行时下载；Phase 4 加，登记 `THIRD_PARTY.md`。
- robots.txt、cookie 的解析自己写；SOCKS5 代理（`0009`）从 Peck 搬。

## 没选的

- 出现过的网址按前缀或同一网站算：模型可以在出现过的网站下面拼路径带资料出去。
- robots.txt 用户发起的也守：用户自己贴的网址就是要读，挡了没道理（Claude Code 也只管模型自己找的）。
- 用 `texting_robots` 这类库：规矩不多，自己写的好测、好控制取不到时的说法。
