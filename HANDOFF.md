# HANDOFF

更新：2026-11-29 · **v0.5.0 Phase 3 做完、Phase 4 在做**（没打 tag；v0.4.0 已发）· 本机 Claude Code（Phase 3 的细节见 `ROADMAP.md` Phase 表和 `docs/decisions/0010`；这份整篇 Phase 4 做完再重写）

> 准则（2026-11-29）：不再用云端开发，GUIDE 去掉了云端 Claude 那一方（总仓库 `docs/decisions/0014`），`CLAUDE.md`「二」「四」照新的重新生成，「六」的云端几条也删了。花钱的规矩、清理、引擎带的大文件照旧（「三」「五」）。

## 现在在哪

v0.5.0（缓存、挑段落、网址的规矩、渲染）的 Phase 1、2 做完。计划在 `ROADMAP.md`「v0.5.0」，下一步 Phase 3（`focus` 挑段落、`urls` 一次几个网址），站主说进入下一期再做。

## 这一轮

**Phase 1 底子与决定**

- 工具清单（`tools/*.json`）：
  - `web_fetch` 加 `urls`、`focus`、`fresh`、`render`；`url` 不再必填，和 `urls` 二选一（都没给、都给了报 `bad_args`；只给 `urls` 现在也报 `bad_args`「还没接上」，Phase 3 接）；`via` 的说明写了 `auto` 的新顺序。结果加 `cached_at`、`rendered`、`via: app` 和 `fallback`、`keys`、`focus`、`results`。
  - `web_extract` 加 `focus`，结果加 `keys`、`focus`；`web_find` 加 `fresh`，每处命中加 `key`。
  - 新的出错：`url_not_seen`、`url_blocked`、`robots_disallowed`（`web_fetch`、`web_find`、`web_crawl`、`web_map`），`render_failed`（`web_fetch`）。
  - 还没做的例子写在 `tests/fixtures/pending-examples.json`（Phase 3–5 各几条），`tests/tools_net.rs` 的 `pending_examples`（`#[ignore]`）照模拟服务跑；做完一条挪进清单。
- 决定：`docs/decisions/0009`（WebKit 渲染搬进引擎）、`0010`（缓存、段落编号、挑段落、几个网址）、`0011`（网址的规矩：出现过的、名单、robots.txt、跳转时的 cookie、先要 Markdown）；`0001` 开头指到改掉的两处。
- 依赖定了：可注册域名用 `psl`（Phase 4 加）；robots.txt、BM25、SOCKS5 代理自己写。
- `CLAUDE.md`：开头和「六」改了分工（渲染归引擎）、边界（脚本只在离屏渲染里跑的例外、出现过的网址、robots.txt）、依赖、位置约定（段落编号）；`docs/design.md` §1、§2、§3 标了 v0.5 的，§9 改成「在哪做」。

**Phase 2 缓存和段落编号**

- `src/cache.rs`：`PageCache`（默认 15 分钟、200 页、64 MB；`with_limits`、`len`、`clear`、`forget`）。按网址存 2xx 回复，跳转过的另用最后的网址存一份；过期、满了扔最久没用的；命中照这次的规矩查（当初放开内网、跳到别的网站抓的、比这次上限大的、截断了而这次上限更大的不用）。
- `fetch`：先查 `FetchOptions::cache`（`fresh` 绕过、抓到的换掉旧的），命中不联网、不等 `HostPacer`；`Fetched::cached_at`。工具结果开头一行「缓存：N 分钟前取的（…要最新的加 fresh: true）」，`data.cached_at` 是 RFC 3339。`web_fetch`、只给网址的 `web_find`、多页接着抓都用上。
- 段落编号：钉 engine-core tag `v0.5.0`；`Block::key`（`stable_id::assign`，和 engine-txt 的 `Unit::key` 同一个算法）；合了几页的整篇重新编；工具 `data.keys`（全文每段）、`web_find` 的 `data.hits[].key`；给模型的文字不变。
- 测试：`src/cache.rs` 单元测试；`tests/cache.rs`（模拟服务数请求次数：`offset` 接着读、`web_find` 跟在后面、多页接着读都只抓一次；`fresh` 重抓；没给缓存照 v0.4；命中不等 `HostPacer`；放开规矩抓的不给严的用；改了别处的段编号不变）。

**公共接口的变化**（Phase 6 写进 `CHANGELOG.md`）：`FetchOptions` 加 `cache`、`fresh`；`Fetched` 加 `cached_at`；`Block` 加 `key`；新类型 `PageCache`；`web_fetch` 的 `url` 不再必填。自己拼这几个结构体的要补字段（现在还没有 App 用 engine-web）。

改的文件：`tools/*.json`、`src/cache.rs`（新）、`src/fetch.rs`、`src/lib.rs`、`src/article.rs`、`src/blocks.rs`、`src/pages.rs`、`src/find.rs`、`src/tools/{mod,fetch,extract}.rs`、`tests/cache.rs`（新）、`tests/tools_net.rs`、`tests/fixtures/pending-examples.json`（新）、`Cargo.toml`、`Cargo.lock`、`CLAUDE.md`、`README.md`、`ROADMAP.md`、`THIRD_PARTY.md`、`docs/design.md`、`docs/toolkit.md`、`docs/decisions/0001`、`0006`、`0009`–`0011`（新）。

## 测试

- `./scripts/check.sh`：**通过**（fmt、两种配置的 test 和 clippy）：223 次通过、0 个失败、6 个 `#[ignore]`（5 个真跑、1 个 `pending_examples`）。
- 真实页和合成样本：v0.4.0（临时 worktree 单独编译）和现在的 `examples/pages` 在 `local/pages/` 的 64 页、`tests/fixtures/html/` 全部样本上跑，输出逐字节一样（这两个 Phase 不改正文）。
- 没跑：真跑 Tavily（这一版不花钱）。

## 未完成与已知问题

- `focus`、`render` 已在清单里，但 Phase 3、5 之前不起作用：模型给了照样交全文、不渲染。只给 `urls` 报 `bad_args`。没有 App 在用，不发版就不影响。
- 缓存不按 Cookie、User-Agent 分开存（`decisions/0010`）：App 换了请求头要另建一份或 `clear()`，接 App 时写进 App 的接法。
- 修不了的照旧在 `ROADMAP.md`「已知局限」；「`offset` 接着取会重抓」那条标了 App 给缓存就修了。

## 等站主

1. **push**（都只推 `main`，没有新 tag；这一轮各引擎都有一笔「update dev rules」）：先 engine-core，再别的。engine-txt、engine-pdf 的 `main` 上还有别的会话没推的提交（engine-txt v0.3.2、v0.3.3 和它们的 tag，engine-pdf 的 v0.9.0 进行中），一起推前看一眼它们的 HANDOFF。

   ```bash
   cd ~/Documents/GitHub/personal-engine-studio/engine-core && git push origin main
   ```

   ```bash
   cd ~/Documents/GitHub/personal-engine-studio && for e in engine-web engine-excel engine-image engine-ppt engine-word engine-txt engine-pdf; do git -C $e push origin main; done
   ```

2. 看一眼 Phase 1 的清单（`tools/web_fetch.json` 的新参数和出错、`tests/fixtures/pending-examples.json`），有要改的说一声；没有就说「进入下一期」开 Phase 3。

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

站主说进入下一期后做 **Phase 3**：`focus`（`decisions/0010`：BM25，中文两字一组，前后各一段）和 `urls`。做法：先把 `pending-examples.json` 里 Phase 3 的几条挪进 `tools/web_fetch.json`、`web_extract.json`，写实现，再在合成样本和 `local/pages/` 的真实页上问几句，看挑出的段里有没有答案那段。改之前照旧存一份 `examples/pages` 的输出（会话临时目录），改完逐个比：不给 `focus` 时正文一字不变。
