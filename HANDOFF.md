# HANDOFF

更新：2026-11-28 · **v0.4.0 已发**（tag `v0.4.0`，没推）· 本机 Claude Code

> 准则（2026-11-28）：花钱的规矩、清理、引擎带的大文件写在 `CLAUDE.md`「三」「五」（总仓库 `decisions/0011`、`0012`、`0013`）。

## 现在在哪

v0.4.0 发了：取正文、抓取、Tavily 搜索之外，加了站点规则（arXiv、PLOS、AEA、Nature、维基百科、GitHub、公众号）、文献信息、文中的图、多页合并、认出验证页、表格整理。接口变化在 `CHANGELOG.md`「v0.4.0」，修不了的在 `ROADMAP.md`「已知局限」。

下一版还没排。候选和三家 App 的需求在 `docs/web-capabilities.md`（这一轮写的对比汇报）。

## 这一轮（本机：v0.4.0 Phase 5 收尾）

**旧网址重抓**
- `docs/real-pages.txt` 重抓到 `local/pages/refetch/`，58 页。中途网络断过一阵，补抓了一次；抓不到的是 404、403、证书不对。
- v0.3.0 的代码（`git archive v0.3.0`，单独的 target）和现在的代码在同一批快照上跑：没用上规则的页 `article`、`full` 两种模式都一字不差（改表格之前）。

**HANDOFF 留下的问题**（站主定：修不了、不影响用的移进 `ROADMAP.md`「已知局限」）
- GitHub 的 PR 页（`src/html/sites/github.rs`）：
  - 状态、合并人、分支、提交数从数据块读。
  - 对话照网页顺序从 HTML 拼：代码评审的回复写明哪个文件，「提到」「加标签」这类事件不留。
  - 中间没放进网页的写明几条，给两个接口网址。
  - 合成样本 `github-pull`。
- 表格（新的 `src/html/tables.rs`，通用的）：
  - 跨行跨列的展开；几行表头并成一行；没有表头的拿第一行当表头。
  - 行头留在本行；只放图的行和 `<caption>` 挪到表前。
  - 排版用的表不动。
  - 维基百科规则里原来那段并了进来。
  - `markdown.rs`：表头空格子的分隔行补「-」。
- 列表页不合并（`Article::listing`，`src/html/next.rs`）：
  - 原来只看链接的字过半。
  - 现在网页没说自己是文章（`og:type`、JSON-LD、microdata）、正文又是一条条短条目的也算。
  - 工具结果写明「看着是列表页，没有合并」。
- 图的段号只往后走（`src/html/images.rs`）：Quanta 电脑版、手机版各一张的那种不再对回前面。
- 粗体、斜体头尾的空白挪到外面（`src/html/clean.rs`）。
- 标题末尾和站名、域名一样的去掉；作者整个套在括号里的去掉括号（`src/html/meta.rs`）。

**文档和版本**
- `CHANGELOG.md` v0.4.0；`README.md`。
- `ROADMAP.md`：Phase 5 完成，新加「已知局限」，「以后」指向对比汇报。
- `docs/decisions/0008`：Phase 5 一节、PR、列表页、图的段号。
- `docs/design.md`、`docs/toolkit.md`。
- 新的 `docs/web-capabilities.md`；`CLAUDE.md`「六」的文档表加了它。
- 版本号 0.4.0：`Cargo.toml`、`Cargo.lock`、`src/lib.rs` 的测试。
- `docs/real-pages-sites.txt` 加了两个 PR，快照 072、073；Eurostat 这次抓到了（029）。
- `examples/pages`：下一页那行写明是不是列表页。

**对比汇报**（`docs/web-capabilities.md`）：别家 Harness 是网上查的；Pith、Pomelo、Peck 是只读它们的代码和计划文档。

## 测试

**检查**：`./scripts/check.sh` 通过（Mac）：fmt，两种配置的 test 和 clippy；206 次通过、0 个失败、5 个 `#[ignore]`（真跑）。

**这一期改的取正文**：拿这一期开工前的代码比，跑了旧真实页 63 页、v0.4 真实页 63 页、重抓的 57 页、合成样本 52 份（快照数），每页逐词数过。
- 变了的页，正文没少一个词。
- 「少了」的只是原来挤在一起的格子拆开后数法变了（维基 IMF 份额表的「82,994.217.42」）。
- 多出来的是原来丢掉的表格内容（arXiv 网页版论文的表 1、表 2）。
- 变了的页逐页看过：统计局、ComputerBase、Python 文档、W3C、联储、CFR、MDN、Hacker News、公众号、PLOS。

**用上规则的页**：重抓里的 GitHub 2 页、维基百科 3 页、arXiv、Nature 逐页看过；两个 PR 现网抓了看过（短的、中间缺 697 条的）。

**现网**：只为对比抓了 PR 页和旧网址（免费）。真跑 Tavily：没跑（这一版不花钱）。

## 已知问题

修不了的都在 `ROADMAP.md`「已知局限」。这一轮新看到、留给以后的（写进了 `docs/web-capabilities.md`「之后怎么开发」）：
- arXiv 网页版论文的公式写了两遍（MathML 的字加 TeX），v0.3 就这样。
- Nature 的作者那一行是网页 meta 里的「Hassabis, Demis」（通讯作者）；全部作者在「文献」几行里。

## 等站主

1. **push**（在 `engine-web` 目录，先推分支再推 tag）：

   ```bash
   git push origin main
   ```

   ```bash
   git push origin v0.4.0
   ```

2. 看 `docs/web-capabilities.md`，**定下一版做什么**：引擎的候选（缓存、按问题挑段落、段落的稳定编号、网址规则、DeepSeek 搜索、后备和渲染的接口），还是先接哪个 App（Pith 1.3.0 的网页剪藏正好用得上）。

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

等站主定下一版。定了以后先在 `ROADMAP.md` 写 Phase 计划，站主看过再做。

比对的做法照旧：改代码前先跑一遍 `examples/pages` 存底（旧真实页 `local/pages/`、`local/pages/sites/`、`local/pages/refetch/`、合成样本各一份，输出放会话临时目录），改完再跑、逐个比，变了的页逐词数有没有丢字。
