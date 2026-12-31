---
title: AI Agent Retrieval Priority and Answer Path
created: 2026-04-16
updated: 2026-12-31
type: concept
tags:
  - agent
  - knowledge-base
  - workflow
  - tool
  - configuration
sources:
  - repository:SCHEMA.md
  - repository:_meta/scripts/wiki_reverse_lookup.py
  - repository:_meta/scripts/wiki_catalog.py
  - concepts/hermes-knowledge-freshness-and-claim-evidence.md
  - concepts/hermes-knowledge-architecture.md
  - concepts/hermes-context-layer-operating-rules.md
  - docs:https://towardsdatascience.com/designing-a-persistent-knowledge-layer-that-refuses-to-guess/
  - raw/articles/langchain-agent-memory-openwiki-graphs-2026-10-28.md
  - raw/articles/langchain-self-correcting-memory-openwiki-2026-08-26.md
  - docs:https://cormack.uwaterloo.ca/cormacksigir09-rrf.pdf
  - https://arxiv.org/html/2403.14403v2
  - https://arxiv.org/html/2502.14802v2
  - https://arxiv.org/html/2606.00610v1
status: stable
source_policy: normative
description: 按问题选择检索路径，用 Freshness Gate 判断核验是否覆盖目标断言，沿来源、替代和冲突关系查证。
aliases:
  - retrieval-priority
  - answer-path
  - agent-retrieval-priority-and-answer-path
  - 检索优先级与回答路径
  - 新鲜度门禁与度阻尼扩展
volatility: medium
review_by: 2027-02-28
verified_at: 2026-11-02
---

# AI Agent Retrieval Priority and Answer Path

## Summary
人类与 AI Agent 查阅知识时，应从可追溯证据形成结论。模型内部记忆不能替代来源；下面给出按问题类型调整的检索路径。
复用前先确认这条结论适用于哪个版本、哪段时间，核验实际覆盖了什么。即使页面尚在复查窗口内，后来新增的结论也不能沿用旧核验。实时事实优先当前证据，有写入授权才回写。

以下 memory、skills 和历史检索只在宿主实际提供且与问题相关时使用；缺少能力直接跳过。顺序是知识检索参考，不覆盖用户请求、项目规则或工具权限。人类可通过编辑器的搜索与反向链接检查来源和关系；Agent 可使用下述只读脚本，核验范围相同。

章节路由：`Priority order` · `Why this order` · `Answer path` · `Freshness Gate（canonical Agent 契约）` · `Path by question type` · `Relationship with boundaries` · `Write-back rule` · `Anti-patterns` · `Practical checklist` · `Canonical loop` · `Relations`

## Priority order
默认优先级如下：
1. freshness-qualified `wiki`
2. `memory`
3. `skills`
4. `sessions / session_search`
5. `raw` sources
6. external search / extract
7. write-back to `wiki` only when authorized, public-suitable and reusable

这个顺序适用于稳定知识。实时核验、项目权威性及下面的 Freshness Gate 优先于默认顺序。

## Why this order
### 1. freshness-qualified wiki first
- wiki 是正式知识层
- 内容经过整理、结构化、可交叉链接
- 最适合作为稳定回答依据

### 2. memory second
- memory 提供用户偏好、稳定事实、环境约束
- 它负责修正回答方式和操作边界
- 但它不是长篇知识库

### 3. skills third
- skills 提供执行方法
- 当问题是“怎么做”而不是“是什么”时尤其重要
- 适合补充步骤、命令、验证方式

### 4. sessions fourth
- sessions 适合回忆过去做过什么
- 用于补历史上下文，而不是替代正式知识

### 5. raw fifth
- raw 是原始材料层
- 适合在 wiki 缺内容时回溯来源
- 不能直接替代整理后的知识页

### 6. external when required
- 外部检索用于补足当前知识缺口
- 不应成为每次都从零开始的默认路径
- 否则知识无法累积

## Answer path
标准回答路径如下：
1. 识别问题类型与跨源复杂度：区分单源简单查找、跨源综合/冲突裁决、执行方法、历史回忆与实时事实
2. 先按 [catalog](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/_meta/catalog.json) 的标题、description、aliases 和 tags 定位候选页，再到原页查小节标题与 `sources`。单源问题直接核对目标段落或权威源，跨源或依赖型问题再沿关系展开。复用 Wiki 结论前都要检查下文 Freshness Gate（见 [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence)）
3. 用 `memory` 修正回答约束与用户偏好
4. 若涉及具体操作，再加载相关 `skills`
5. 若用户引用“上次做过的事”，再查 `sessions / session_search`
6. 若 Wiki 不足、YELLOW/RED 或需要实时事实，回读 `raw` 或权威/live 证据
7. 给出答案
8. 如果答案具有长期价值、适合公开且有写入授权，做最小 Wiki 补丁

### 检索算子顺序与证据导航图增益边界（Pre-Ranking Filter, RRF & Graph Expansion）

结合 [Designing a Persistent Knowledge Layer That Refuses to Guess](https://towardsdatascience.com/designing-a-persistent-knowledge-layer-that-refuses-to-guess/)、[langchain-agent-memory-openwiki-graphs-2026-10-28](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/langchain-agent-memory-openwiki-graphs-2026-10-28.md) 与 [langchain-self-correcting-memory-openwiki-2026-08-26](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/langchain-self-correcting-memory-openwiki-2026-08-26.md) 的案例，以下为 `[推论]` 检索设计建议，不表示本仓库已实现向量检索、RRF 或生效区间字段，也不是所有查询的默认技术选型：
1. **先做时间窗与范围过滤，再做相似度/排名截断（Pre-Ranking Temporal Selection）**：设查询针对的目标时点为 $t_{\text{as\_of}}$（例如历史故障日或指定版本），在生效区间已知时，应先限定适用候选再截断排名。两个算子一般不可交换，但并非每次结果都不同：
   $$\mathcal{C}_k(q, t_{\text{as\_of}}) = \text{TopK}_{\text{RRF}}\!\Bigl(\bigl\{d \in \mathcal{D} \;\big|\; t_{\text{as\_of}} \in [t_{\text{eff}}(d), t_{\text{sup}}(d))\bigr\},\; q\Bigr) \not\equiv \sigma_{t_{\text{as\_of}}}\!\bigl(\text{TopK}_{\text{RRF}}(\mathcal{D}, q)\bigr)$$
   这里 $t_{\text{eff}}$ / $t_{\text{sup}}$ 表示从证据确认的生效/失效边界，不是必填 metadata；区间未知时应保留为待核验候选并按 Freshness Gate 降级，不能当成已失效而静默删除。若先取 Top-$k$ 再过滤，失效文档可能挤占槽位；若 Top-$k$ 都适用，两种顺序也可能得到相同结果。权限边界则始终须先满足。
2. **词法与语义双路倒数排名融合（Reciprocal Rank Fusion, RRF）**：针对专有标识符/条款号（如 `HS-TA-01`、`P1` 检查码）与概念改写并存的查询，单一向量检索易漏检精确符号，单一词法检索易漏检同义表述；采用 Cormack 等（2009，ACM SIGIR，[*Reciprocal Rank Fusion*](https://cormack.uwaterloo.ca/cormacksigir09-rrf.pdf)）的秩融合 $\text{RRF}(d) = \sum_{m:\,d \in L_m} \frac{1}{k_0 + r_m(d)}$ 可在无需校准异构分数的情况下合并多路信号。其中 $L_m$ 为第 $m$ 路返回列表，$r_m(d)$ 为从 1 开始的排名；未返回该文档的列表贡献 0。$k_0$ 是参数，论文采用 60，候选深度与该参数仍须按任务评估，RRF 不保证召回或正确性。
3. **何时沿证据链展开**：单页已能回答且适用范围明确时，直接读支撑段落。遇到跨源依赖、替代或冲突，再展开关系并核对原始证据。底层证据变化后，只复核受影响的断言。OpenWiki 的合成实验、成本口径与局限集中在 [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence#来源实验的机制与诊断信号)，本库结果见 [wiki-cross-source-evidence-navigation-benchmark](/queries/wiki-cross-source-evidence-navigation-benchmark)。
4. **查询复杂度自适应分流与类型化枢纽度阻尼（Complexity Routing & Hub-Damped Expansion）**：Soyeong Jeong 等（2024，NAACL，[*Adaptive-RAG*，arXiv:2403.14403v2](https://arxiv.org/html/2403.14403v2)）证明按问题复杂度在零检索、单步检索与多步交错检索间动态分流（实测均值耗时 `0.35s / 3.08s / 27.18s`）可将多跳开销收敛于复杂子集，但其前置分类器（T5-Large）三分类准确率仅 `54.52%`，约 `31%` 的多跳题被误判为单步（导致与 Oracle 上界相差 `11.89` F1）；因此工程上不能把一次性前置路由当作硬截断，单步读取若发现跨页证据缺口未闭合（综合前门禁见 [agent-research-evidence-gate](/concepts/agent-research-evidence-gate)），仍须升级至有界图展开。同时，为防止高连接度枢纽页在 `expand` 阶段引发候选爆炸（[wiki-cross-source-evidence-navigation-benchmark](/queries/wiki-cross-source-evidence-navigation-benchmark) 第 3 节 `2026-11-26` 基线中 Q1/Q3/Q5/Q6 枢纽侧一跳达 `26–36` 页、`371.9–624.9 KiB`，黄金正式页精确率跌至 `0.11–0.16`），可借鉴 [HippoRAG 2（ICML 2025, arXiv:2502.14802v2）](https://arxiv.org/html/2502.14802v2) 的段落—概念混合个性化 PageRank 与 [MemGraphRAG（KDD 2026, arXiv:2606.00610v1）](https://arxiv.org/html/2606.00610v1) 的节点度抑制项（详见 [agentic-graphrag-pattern-selection](/concepts/agentic-graphrag-pattern-selection)），对类型化边 $u \xrightarrow{r} v$ 定义 `[推论]` 度阻尼扩展优先级：
   $$w_{\text{step}}(u \xrightarrow{r} v) = \frac{\omega(r)}{\log_2\bigl(2 + \deg(v)\bigr)}, \qquad \omega(\texttt{supersedes}) = \omega(\texttt{conflicts\_with}) > \omega(\texttt{depends\_on}) = \omega(\texttt{refines}) > \omega(\texttt{related})$$
   其中有效范围内的 `supersedes` 入边与双向 `conflicts_with` 边作为下述 Freshness Gate 的安全约束不因预算截断而丢弃；其余候选按关系语义权重与目标节点总度数的对数惩罚排序裁剪。本仓库现有只读脚本尚未默认内置该加权算子；上述 2024–2026 预印本已于 2026-11-24 核对公开 arXiv HTML 页面，既有页面级 `verified_at` 保持不变。

## Freshness Gate（canonical Agent 契约）

各类读者在消费 Wiki 结论前执行。GREEN/YELLOW/RED 是运行时判断，不写入页面 `status`；`stable` 不是 current truth，`updated` 不是 verified。

1. 先限定问题的时间、版本、产品、环境和具体 claim/section。历史问题只评价当时适用范围，不自动偏爱最新来源；当前问题中的稳定方法也单独判断。
2. 读取候选页 path、title、status、updated、sources、可选 volatility/verified_at/review_by、Relations 和相关局部标记。缺失 volatility 不等于 low；日期非法或未来 verified_at 不构成验证证据。来源须支持同一范围。
3. 按 `locate` → `expand` 检查关系出边、正式页入边与具体来源：人类可使用编辑器的反向链接，Agent 可在仓库根运行 `python3 _meta/scripts/wiki_reverse_lookup.py --root "$WIKI_ROOT" --page <页面相对路径>` 查询入边；`WIKI_ROOT` 由部署者配置。单链 `depends_on` 可沿出边检查；`A supersedes B` 表示 A 替代 B，命中旧页 B 时须沿 `supersedes` 入边找到 A，并重新检查其范围与 Freshness Gate，不能沿出边退回旧页；遇到多目标分支或 `conflicts_with` 时先停下核对范围、版本与日期，把替代页、冲突页加入候选（即使搜索只命中旧页），再沿正文相邻来源链接回读支撑段落。查询出错时报告缺口，不把失败当成空关系集，不直接宣称 GREEN。
4. 同一范围内按 `RED > YELLOW > GREEN` 判定；跨范围不机械传播。需要实时核验的版本、配置、进程、市场、政策、最新行为等优先使用当前项目/live/官方证据，日期未到期也不能豁免。下表 GREEN 表示 Wiki 范围内证据资格，不替代强制实时验证。

| 状态 | 条件（限定当前范围后） | 回答行为 |
|---|---|---|
| RED | 当前范围存在生效的 inbound supersedes；无法消解的双向 conflicts_with；来源明确撤回；版本不兼容；closed 历史结论被用于当前规则；高波动明显超窗且无法验证 | 不作为当前确定性事实。找替代或 live evidence；仍不足则 fail closed，明确无法确定；可用作历史背景 |
| YELLOW | `review_by` 早于今天、`verified_at` 晚于今天、日期或先后顺序无效、高波动缺有效核验或期限、当前外部事实无元数据、增改后的易变断言缺少核验证据或核验范围不明、旧 medium/high 页当前适用性未知、环境版本未知、新来源触发待重审或来源范围可能变化 | Wiki 只作背景或线索。先核对原始材料、官方说明或目标环境，未验证不写成当前事实 |
| GREEN | 无适用替代或未解冲突的稳定方法、明确时段内的历史知识，或来源匹配、核验覆盖该易变断言且 `verified_at <= today <= review_by`。局部核验只按对应块判断 | 使用合格范围，保留来源边界。当前事实仍服从实时核验要求 |

日期统一以 UTC 日历日为准；review_by 当天仍在窗口内，次日到期。没有固定“几天自动 stale”的阈值。年龄很旧或仅 Wiki 内缺少证据，初判仍是 YELLOW；“无法验证”要求实际核验失败或已确认权威/实时证据不可取得，不能仅凭未尝试核验就升为 RED。局部 volatile block 仅覆盖 block 内明确断言；`As of` 单独标记不足以让高波动 claim GREEN；复核一个 claim 不能提升整页，其余易变 claim 保持待验证。页面到期不自动阻塞与易变内容无关的稳定方法。

### 核验覆盖到哪一条

- `updated` 晚于 `verified_at` 时，回看相关段落、来源版本与修订差异。只修链接或排版，不改变原核验范围。新增参数、改动数值或扩大结论范围时，旧核验不能为变动部分背书。同日编辑和核验也看不出先后。无法确认覆盖时，该易变断言先按 YELLOW 处理，保留未受影响的结论。
- 局部标记与整页的日期分开读。局部断言已到期，不能借整页较晚的 `review_by` 继续用。只核对过公布计划时，实际生效与目标环境是否采用仍需各自的证据。
- 综合页和明细页可能互列为来源。沿与问题有关的断言回到原始记录或具体版本，遇到重复路径停止绕行。两页转述同一份材料只算一条证据，找不到原始支持就说明缺口。

### 关系约束

- 命中 `closed` 页先按历史记录读取。用[关系反查](https://github.com/on195594/wiki/blob/main/_meta/scripts/wiki_reverse_lookup.py)的 `--page` 查声明替代的现行页。没有承接入边时保留历史身份，不自行指定替代者。
- A supersedes B：读取 A 的范围、版本和生效日期。对问题生效时 B 为 RED，A 独立过门禁；A 到期为 YELLOW 不恢复 B 资格。历史查询可使用替代生效前的 B。
- conflicts_with 按双向约束处理，检查出边和入边。按 scope → applicable version → effective date → source authority → supersession → live evidence 消解；仍未解决为 RED，禁止模型自行拼出折中事实。
- 当前结论依赖的页面为 RED 时，本页至少 YELLOW；只有证据证明该依赖与问题无关才可豁免。入边 depends_on 用于发现受影响的其他页，不把所有依赖者一律判错。
- 关系 scope/理由写在声明页正文，Relations 值仍只用规范 wikilinks。脚本只发现边，读者负责适用性，不把 related/refines 当成替代。

### 答案与写回

回答区分 Wiki 直接结论、本地推论、实时核验结果及未解决缺口。只有当前任务已有写入授权且内容适合公开时才做最小 patch；真实复核后才更新验证日期。未授权只报告到期、冲突或待验证，不静默改 Wiki。

## Path by question type
### A. 概念 / 架构 / 方法论问题
默认路径：
- `wiki` → Freshness Gate → `memory` → `external if needed` → `write-back if authorized and public-suitable`

### B. 怎么做 / 怎么配置 / 怎么排障
默认路径：
- `wiki` → Freshness Gate + version match → `skills` → `memory` → `sessions if relevant` → `external if needed`

### C. “上次我们怎么做的”
默认路径：
- `sessions / session_search` → `wiki` → `skills`

### D. 当前事实 / 实时信息
默认路径：
- live tools / external search → `wiki` write-back if durable, authorized and public-suitable

## Relationship with boundaries
这条路径依赖 [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries) 的分工：
- `wiki` 负责正式知识
- `memory` 负责约束和稳定事实
- `skills` 负责执行流程
- `sessions` 负责历史回忆

如果边界混乱，检索顺序也会混乱。

## Write-back rule
先确认写入授权与公开准入，再在满足以下任一条件时考虑回写 `wiki`：
- 以后高概率还会再问
- 需要跨来源综合
- 对系统设计或工作流有长期价值
- 回答中形成了清晰的结构化结论

以下内容通常不回写：
- 一次性临时结果
- 纯执行日志
- 短期状态
- 没有复用价值的即时问答

## Anti-patterns
- 每次都直接外部搜索，绕过 wiki
- 把 memory 当成知识页来用
- 有 skill 却不用，导致重复解释步骤
- 把 session 历史当作唯一可信来源
- 已授权维护且符合公共准入的可复用结论未并入现有知识页

## Practical checklist
回答前快速过一遍：
1. 这个问题能否先从 `wiki` 找到？
2. 有没有相关 `memory` 会影响答案格式或边界？
3. 有没有相关 `skills` 能直接给出稳定做法？
4. 需不需要查 `session_search` 回忆过去？
5. 有到期、冲突、当前适用性缺口或实时核验要求时，先补证据
6. 这次答案值不值得回写 `wiki`？

## Canonical loop
一句话概括：
先限定范围并执行 Freshness Gate；按 memory 校准，用 skills 执行，用 sessions 回忆，必要时实时核验，有授权再回写。

## Relations

- depends_on: [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture), [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries), [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules)
- related: [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence), [agentic-graphrag-pattern-selection](/concepts/agentic-graphrag-pattern-selection), [wiki-cross-source-evidence-navigation-benchmark](/queries/wiki-cross-source-evidence-navigation-benchmark), [agent-research-evidence-gate](/concepts/agent-research-evidence-gate)

