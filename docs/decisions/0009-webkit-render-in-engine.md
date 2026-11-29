# 0009 WebKit 渲染搬进引擎

2026-11-29，v0.5 Phase 1。站主定（提问）：脚本页的离屏渲染从 Peck 搬进引擎，三家共用；原来「WebKit 渲染归 App」（`0001`）作废。做法由本机 Claude 定，Phase 5 实施时在真实页上核对、有出入再补进这里。

## 范围

- **只为了让字显示出来**：在离屏的 WKWebView 里跑网页自己的脚本，等页面安静下来取 HTML，再照同一条路取正文（站点规则、文献信息、图、多页照用）。不点、不填、不滚动去触发别的东西、不登录；结果照样是资料。`CLAUDE.md`「六」的「不执行网页里的脚本」加这一条例外。
- **什么时候渲染**：
  - `needs_js` 的页、本机抓到了却报 `no_article` 的页，自动渲染（`FetchOptions` 里 App 能关）；
  - `web_fetch` 给 `render: true` 主动要；
  - 认出是挡程序的验证页（`bot_check`）的**不拿渲染再试**：不绕网站的防护，照旧让模型换 Tavily 或请用户打开。
- **只在 Mac 上**：feature `render`；别的平台、没开 feature 的报 `Error::Unsupported`，工具报 `render_failed`。

## 做法（从 Peck 的 `web_render.js`、`tools/socks.rs` 搬）

- **子进程**：`osascript -l JavaScript` 跑 `web_render.js`（离屏 WKWebView），一次一个，每次新开；取消就杀子进程。不在引擎进程里开 WebKit（引擎是同步库，不起常驻进程、不占主线程）。
- **不留数据、不带身份**：每次 `WKWebsiteDataStore.nonPersistentDataStore`，不带站主的 cookie 和登录；App 交的 Cookie 头也不带进去。
- **连接都走引擎自己的 SOCKS5 代理**（只听 127.0.0.1、随机端口、只活这一次渲染）：每个连接照抓取的规矩查地址、钉 IP（内网、本机一律拒），App 的允许 / 禁止名单（`0011`）照用。网页、图片、脚本这类子资源都经过它，所以解析到本机的域名也连不到内网。
- **再加几道**：内容规则拦网址里直接写明的本机和内网地址（不经代理的那种）；关 WebRTC；子进程不能开别的 App、发 Apple Events、碰钥匙串（Phase 5 照 Peck 的做法核对）。
- **时间**：等网络和页面安静 750 ms、最多 5 s 就取 HTML；整次最多 30 s。
- **缓存**：渲染出的 HTML 另存一份（和原件分开），`fresh: true` 一起绕过。

## 后备

- **`via: auto` 的顺序**：本机抓 → 渲染（上面那几种情况）→ Tavily（App 给了密钥）→ App 交进来的后备（`Fallback`，Pith 交 Claude 的 `web_fetch`，`decisions/0023` 的做法搬进引擎）。
- **结果写明是谁取的**：`via` 是 `local`（渲染过的另有 `rendered: true`）、`tavily` 或 `app`（`fallback` 是后备的名字），开头一行也写。后备交回的是 Markdown 或 HTML，照同一条路取正文。
- 后备花不花钱、要不要问由 App 定（它自己的模型调用），引擎只按 App 给的报价算进 `Quote`。

## 没选的

- **渲染留在 App、引擎只留接口**：Pith、Pomelo 都没有 WebKit，各写一份；Peck 那份的安全措施（代理、内容规则、沙盒）三家要各维护一遍。
- **能点能登录的浏览器**（站主定不做）：要处理登录、表单、弹窗，风险和工作量都大得多。
- **在引擎进程里直接开 WKWebView**：要主线程和 RunLoop，同步库里做不好；子进程好取消、好隔离。
