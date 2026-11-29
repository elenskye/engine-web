# 0010 缓存、段落的稳定编号、按问题挑段落、一次几个网址

2026-11-29，v0.5 Phase 1。范围站主定（2026-11-29 提问，`ROADMAP.md`「v0.5.0」）；做法由本机 Claude 定。缓存、编号在 Phase 2 做，挑段落、几个网址在 Phase 3 做，做的时候有出入再补进这里。

## 缓存（`PageCache`，Phase 2）

- **App 持有、交给引擎**：和 `HostPacer` 一样，App 建一份 `Arc<PageCache>` 放进 `FetchOptions::cache`；不给就是 v0.4 的行为（每次都抓）。`fetch`、`fetch_article`、工具包都经 `fetch`，所以都用上：`offset` 接着读、多页接着读、`web_find` 跟在 `web_fetch` 后面都不重抓。
- **存什么**：按网址（去掉 `#…`）存抓到的 2xx 回复：最后的网址、状态、Content-Type、字节、`truncated`、跳转，和取的时间。跳转过的另用最后的网址存一份（指同一份字节）。出错的不存；Tavily 代取的不存（不是原件，取一次就计一次费）。
- **多久、多少**：默认 15 分钟、200 页、64 MB，App 用 `PageCache::with_limits` 改。过期的不用；满了先扔过期的，再扔最久没用的；比总上限还大的一页不存。
- **命中时不联网**：不解析域名、不等 `HostPacer`。但规矩照查：
  - 网址先照 `check_url` 查；Phase 4 的出现过的网址、名单、robots.txt 也在查缓存之前查（`0011`）。
  - 当初是放开内网（`allow_private`）抓的，这次不放开就不用；当初跳到了别的网站（`follow_other_sites`），这次不放开也不用；比这次的大小上限大的不用。都是去重抓，照这次的规矩报错。
- **`fresh: true`**（`FetchOptions::fresh`，工具的 `fresh` 参数）：不看缓存、重抓，抓到的换掉旧的。
- **一份缓存对一套请求头**：不按 Cookie、User-Agent 分开存。App 换了 Cookie（登录前后）就另建一份，或 `clear()`。
- **给模型、App 的**：`Fetched::cached_at`（`SystemTime`）；工具结果开头一行「缓存：N 分钟前取的（要最新的加 fresh: true）」，`data.cached_at` 是 RFC 3339 的 UTC 时间。
- **以后放进来的**：robots.txt（Phase 4，照它自己的网址存）、渲染出的 HTML（Phase 5，另一格，和原件分开）。
- **不归引擎的**：快照（原件长期存、同内容一份）归 App；缓存只管短时的接着读。

## 段落的稳定编号（`Block::key`，Phase 2）

- **用 engine-core v0.5.0 的 `stable_id::assign`**（和 engine-txt v0.3.3 的 `Unit::key` 同一个函数，engine-core `decisions/0009`）：按这一段自己的字（`Block::text`，去掉 Markdown 记号的那份，find 也比它）算 8 个字母数字；同一篇里一样的字照先后加 `-2`、`-3`。同一段字在网页和文件里编号一样，Pith 的引用回跳只认一套。
- **哪份算一篇**：`extract` 交回的一篇；合了几页的在合完以后整篇重新编一次，整篇之内不重（每页的段号照旧各自从 1 数）。所以合进来的那页和单独抓它时，编号只在它的字和前几页重复时才不一样（多了后缀）。
- **两种模式各算各的**：`article`、`full` 切出来的段不一样，同样的字编号一样，`full` 多出来的导航、页脚另有编号。
- **给出去的地方**：`Article::blocks[].key`；工具的 `data.keys`（全文每段，照段号顺序）、`web_find` 的 `data.hits[].key`（和 engine-txt 的 `txt_find` 一样放在每处命中上）。给模型的文字不变、不插编号。
- 网页改版、重抓以后，没改字的段编号不变；改了字的编号就变，App 按内容再找。

## 按问题挑段落（`focus`，Phase 3）

- `web_fetch`、`web_extract` 加 `focus`（一句话）：本机给每段打分，不调模型、免费。
- **打分**：BM25（k1 1.2、b 0.75），一篇里的段当文档集。分词前先照 find 归一化（简繁、全角、大小写）；拉丁字母和数字按词，中文两字一组；小标题这一段的分数也算给它下面的段（权重减半），问「方法」时方法那一节的段靠前。
- **交回**：最相关的 8 段，照原文顺序；每段带位置（「〈小标题〉第 N 段」）、编号，前后各带一段（挨着的并起来）。开头写「按 focus 挑了 8 段（一共 M 段）；去掉 focus 就是全文」。`max_chars` 照样管总长；`offset` 不和 `focus` 一起用。一段都对不上就照实说，交回开头一段 `max_chars` 的正文。
- `data.focus`：`picked`、`total`、`paragraphs`（每段的 `label`、`key`、`score`）。

## 一次取几个网址（`urls`，Phase 3）

- `web_fetch` 加 `urls`（2–10 个，和 `url` 二选一，不能和 `offset` 一起用）：照顺序一页一节，每节开头「第 N 个网址：…」。
- **字数**：`max_chars` 按页平分，前面用不完的给后面（学 Gemini）；每节截断时写明怎么单独接着取（用 `url` + `offset`）。
- **取不到的**：写在那一节（种类和一句话），别的照样交回，整次不算失败；全都没取到才报错（报第一个的错）。
- `via: tavily` 的几个网址一次交给 Tavily（每 5 个 1 点），报价按网址个数算。`data.results` 每个网址一项：`url`、`ok`，成功的另有 `title`、`chars`、`via`、`cached_at`，没成的有 `error`、`message`。

## 没选的

- 缓存放在引擎里一个全局的：三家 App 的会话、任务各要各的，时长也不一样；App 持有最清楚。
- 缓存按 Cookie 分开存：App 一般整个会话用同一套请求头，分开存要把密钥类的值当键，不值。
- 段落编号用位置（第几页第几段）：别处加一段，后面全变。
- 挑段落调模型（Claude Code、Tavily 那样）：要花钱、要密钥，交回的是改写过的字；引擎只挑原文、带位置。
