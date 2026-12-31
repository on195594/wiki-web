---
title: a-share-research 与 a-share-durable：架构、提示词与估值对照
created: 2026-12-29
updated: 2026-12-29
type: comparison
tags:
  - investment
  - research
  - architecture
  - multi-agent
  - evaluation
sources:
  - https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/ARCHITECTURE.md
  - https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/worker.py
  - https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/screening.py
  - https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/event_discovery.py
  - https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/research.py
  - https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/ready_set.py
  - https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/capital_decide.py
  - https://github.com/on195594/a-share-research/tree/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/prompts
  - https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/valuation.py
  - https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/docs/judgment-validation.md
  - https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/db.py
  - https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/DESIGN.md
  - concepts/dual-track-investment-research-charter.md
  - concepts/company-analysis/price-implied-expectations-analysis.md
  - concepts/repeated-measures-statistical-power-for-ai-evaluation.md
status: stable
description: 从选题、运行时、模型输入和估值公式追到资金建议，解释两个 A 股项目能互补什么、哪些结果不能算独立验证。
aliases:
  - 双轨投研架构对照
  - 研究任务与研究会话
  - 双系统估值差异
  - research-vs-durable
volatility: low
---

# a-share-research 与 a-share-durable：架构、提示词与估值对照

## Summary

**a-share-research（Research）把公司研究做成能核验、能跟踪、能在组合约束下接受检验的正式判断。a-share-durable（Durable）从外部变化、商业机制和价格隐含预期出发，寻找遗漏的机会或足以推翻原判断的事实。** 两边都研究到底，分别给出结论。把 Durable 固定为 Research 的复核员，会丢掉独立选题这项最有价值的差异。

协作规则以 [dual-track-investment-research-charter](/concepts/dual-track-investment-research-charter) 为准。本页解释规则背后的技术取舍。排查“为什么两边答案不同”时，先看选题来源和研究者看过什么，再看估值和资金约束。

**证据范围（2026-12-29）：** Research 的公开代码与文档固定到 [4fb9ec3](https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/ARCHITECTURE.md)。Durable 部分是有限的设计与实现观察，文中模块名供维护者定位，未提供可公开复验的源码版本；不以 Research 的代码证明 Durable 的行为。若 Durable 提供了公开版本，先核对该版本的入口、权限、提示词与估值测试，再补固定版本链接。本文不证明部署状态或收益表现。

章节路由：`从哪一步开始，两条线就不同了` · `Research：从研究队列到正式资金建议` · `Durable：从自主探索到可证伪的判断` · `提示词怎样分工，什么应由程序保证` · `为什么不能把两套估值合并成一个分数` · `怎样识别研究资源是否过度集中` · `运行差异对协作的影响` · `Relations`

## 从哪一步开始，两条线就不同了

| 环节 | Research | Durable |
|---|---|---|
| 一个工作单元 | 有受理、预算、核验和结束状态的研究任务 | 可追问、插话、停止、恢复或从已有回答分叉的研究会话 |
| 谁安排工作 | 调度与队列处理例行任务，也接受单独研究 | Web 或 MCP 发起问题，由研究者选择下一步；后台运行不等于定期自主发起 |
| 研究起点 | 机械筛选、预告、快报、财报、公告及待核事项 | 需求、供给、政策、技术、价格与资本开支如何改变利润分配 |
| 事实与计算 | 冻结工作区、一手材料、可引用表格行和计算记录 | 公告原文、网页存档、宏观与商品数据、只读 SQL 和临时构造的历史样本 |
| 研究记忆 | 正式报告、风险与检查点、纠错方法、前后假设变化 | 会话、笔记、历次变化、现行假设、放弃理由及重看条件 |
| 什么算完成 | 公司研究核验和复核通过后发布；资金任务另行裁决 | 一次有用的回答即可结束；需要比较或验证时再登记判断、预测或试算 |
| 资金产物 | 正式方案、当时的裁决、现在是否仍适用、采纳与维持的差额 | 机会成本、集中与分散的取舍、替代方案及模拟结果 |

**合成情境：下游公布多年扩产计划。** Durable 可以先追问设备、材料和零部件中谁有定价权，订单会不会被新增供给抵消，股价已经要求多高的利用率。Research 即使没有收到这条线索，也能在自身覆盖范围内从公司披露、预告和回款中检验盈利改善。若扩产只增加收入却恶化现金流，两条线都应能放弃这项投资。互补不要求一方看多、一方看空。

## Research：从研究队列到正式资金建议

Research 采用 Python 模块化单体，Web 与快慢两个 worker 共享 SQLite。Python 负责权限、取证、计算、裁决和发布，TypeScript 通过 Pi 运行模型任务。供外部助手使用的 MCP 与任务内部 MCP 分开，后者不继承前者的完整权限。技术边界见[系统架构](https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/ARCHITECTURE.md)。

1. **发现与派研。** [慢槽](https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/worker.py#L52-L93)优先处理扫描和研究队列，随后推进筛选及空闲时的事件发现；快槽独立处理资金决定、持仓分析与记分。[候选批次](https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/screening.py#L372-L394)从 Q20、S10 等分组按条件派研。[事件发现](https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/event_discovery.py#L139-L165)使用最近冻结筛选中合格的股票范围，并非只看入选席位，也不是每天从所有上市公司重新无条件选股。它容易捕捉已经反映在披露中的改善，不能据此排除池外或报表前的机会。
2. **区分续研、知仓与独立二检。** [构造研究输入](https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/research.py#L303-L340)时，普通盲研可以继承同模式风险与检查点，不把旧估值交给作者；知仓研究带受理时的持仓上下文，不进入盲研卡。独立二检重新取公开证据，去掉前报、用户问题与历史纠错，保留方法卡和待核披露。持仓告警可以决定研究谁，这并不使选题独立于持仓。
3. **区分复核和第二份研究。** 作者交付报告与结构化判断；程序核算并查引文，分类器标疑，复核员对照冻结稿和材料。查实且足以改变行动或关键事实的错误退回；观点分歧留在评述里。复核员读过稿件，不能充当第二位盲研作者。[互证判断](https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/ready_set.py#L68-L124)还要求同一覆盖期、合格的独立二检及确定的先后顺序，并检查首卡有无遗漏重大披露。两份卡一致也不自动获得买入许可。
4. **从公司到组合。** 收盘流程推进扫描、持仓评估、必要的补研和资金决定，等待有上限。持仓可以没有卡，持仓外个股进入资金材料须满足正式盲研卡、报价与板块条件。资金提案人可以不同意研究结论，也可以选择维持。程序按冻结账户和政策逐笔计算，并以允许的最差价复核整案；[发布前](https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/capital_decide.py#L245-L269)重查账本与政策，不能把被拒方案删剩几笔后照发。
5. **历史与现在分开。** 旧报告、当时获准的数量、今日剩余方案能否照做、模拟采纳后的差额、实际账户净值回答不同问题。账本和生效政策变化可以使旧方案不再适用，不应倒改原来作出判断时的记录。

因此，Research 值得投入的方向是减少事实误读、提高预测校准、解释估值前后变化，追踪交易成本、风险和行动后果。遇到研究问题先判断是取数错误、计算错误、证据不足，还是对未来的合理分歧；单纯增加审稿轮数不能同时解决这四件事。

## Durable：从自主探索到可证伪的判断

以下按功能解释 Durable 的设计观察，不是另一套正式发布流程。代码定位均相对该项目。

- **会话与入口。** TypeScript 应用使用 Pi Durable 管理运行状态。Web 和 MCP 接力的是同一研究，换入口不产生第二意见。`server/research/sessions.ts` 负责发起、幂等和分叉；分叉继承所选回答以前的上下文，适合“改一个假设再算”，不适合盲测。会话和研究登记、应用内的试算与对比、DuckDB 行情、Markdown 笔记分开管理。
- **公开取证与账户隔离。** `server/research/extension.ts` 按范围安装工具。公开会话能查公开材料和当期网页，不能自行读取账户、笔记或其他会话。账户会话可读持仓、笔记与已有研究并试算，但不能直接上网；需要外部材料时，另提问题，经审阅批准再交公开会话。公开会话只收到获准问题，选题仍可能带有账户倾向。指定过去日期的研究不能用当下网页补历史，修订数据也不等于当时可见的完整快照。
- **变化到公司。** `server/research/changes.ts` 的 `findChanges()` 先组织变化线索，再让模型沿产业链找公司、先看价格要求、后读深度材料。`server/market/query.ts` 供临时只读查询；`server/market/precedents.ts` 允许事先选定相似条件，分别对照历史盈利达标与股价达标，并列同时点的全市场和失败案例。历史窗口可能重叠，达标比例不是本公司的预测概率。
- **连续探索的代价。** 搜索承接以往公开研究看过的变化及近 30 天估过的公司和日期，避免没有新事实时反复重估。`server/research/judgement.ts` 的 `company_judgement` 提交本次判断时会返回其他公开研究的上次假设与理由；同会话再次登记可替换原记录。先提交再看到旧值，仍不等于首次提交已不可覆盖。公司页的最新值也不等于当时首判。
- **账户与试算。** `server/ledger/legacy.ts` 通过 MCP 按需读取 Research 账本事实和净值，前后复查账户与版本，不读取正式研究卡或资金建议。`server/ledger/account.ts` 将同步副本与本地试算政策分开保存。同步不是双写；试算通过只代表在其冻结依据和本地约束下可行。只调用读工具与凭据本身只能读是两种保证，接入审查要分别核实。

**最值得保留的差异**是按问题临时查分布、找反例、分叉测算和跨行业寻找替代机会。把这些活动固定成每日推荐数量、永久候选池或第二套资金审批流程，会让两条线重新趋同。

## 提示词怎样分工，什么应由程序保证

Research 的[提示词目录](https://github.com/on195594/a-share-research/tree/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/prompts)按角色拆分。Durable 在通用研究规则上按公开、账户与特定任务叠加指令。下面概括任务意图，不复制提示词全文。

| 入口 | 要解决的判断 | 不能把什么交给提示词保证 |
|---|---|---|
| Research · `research/author_system.j2` 与 `author.j2` | 从原始披露解释生意、三情景、概率、价格立场与下一期检查点。中性写最可能结果，别把安全边际扣两次 | 证据引用、字段和数值口径、回报和门槛价计算 |
| Research · `research/review_system.j2` | 查最能改变行动的两三个事实，区分查实的错误与不同判断 | 稿件冻结、前报可见范围、未复核不得发布 |
| Research · `capital/system.j2` | 在持有、新买、基准 ETF 与留现之间选择；说明卖出理由、换仓误差与首选方案的反证 | 账本版本、风险限制、可用现金、费用、最差价与整案有效性 |
| Durable · `research-rules.md`、`public-rules.md` | 从现价反推预期，估算关键外部变量敏感性，给下一期归母利润区间和把握；公开研究不定股数 | 可用工具、时点、来源可访问范围、预测是否已披露 |
| Durable · `find-changes.md` | 找真实变化，判断谁获利、持续多久、市场是否已计价，找出最早能证明自己错了的事实 | 历次搜索的引用、去重信息，以及严格首判时应隔离的旧判断 |
| Durable · `opportunity.md`、`account-check.md`、`account-rules.md` | 比较现有持仓、其他机会和现金；新事实是否推翻原逻辑，多个持仓是否押注同一驱动 | 账户权限、交易顺序、模拟结果和登记状态；未形成建议不能记成建议维持 |

**设计建议：** 变化搜索曾将列举 8–10 项变化、选择 3 项、深读 3–5 家公司与约 2,000 字输出放在同一任务里。数量要求与充分取证可能争夺研究预算。可把深读数量当上限，容许整批无机会；比较调整前后的关键事实可核查率、漏掉的反证、预测误差、失败率和成本。尚未对照之前，不能断言放宽数量一定更好。

## 为什么不能把两套估值合并成一个分数

| 口径 | Research | Durable |
|---|---|---|
| 期限与门槛 | 预测三个财年；v2 期望年化门槛 10%，退出日为第三个预测年度次年 4 月 30 日，按实际天数计算 | 五年；回报对比以年化 8% 为参照，单次反推可另给目标 |
| 盈利与不确定性 | 归母或扣非口径，保守、中性、乐观逐年给利润和概率 | 第五年利润可直接估，也可从销量、售价与净利率推导；另列看错和好情形 |
| 股东取得的价值 | 假定股本不变；情景终值为第三年利润乘退出倍数，加前两年利润合计乘派息率 | 第五年退出市值加五年累计分红，可按新增股份比例摊薄；对依赖估值扩张的假设设限 |
| 历史参照 | 对照此前利润增长相近的公司，检验各情景在历史分布中的位置 | 自定相似条件，对照利润、股价达标率和失败样本，与同期全市场并列 |
| 结果的用途 | 概率加权终值用于 v2 门槛；v1 区间另列。公司质量、价格立场和组合行动分别判断 | 基准年化与看错损失用于机会比较；好情形展示但不参与排序，名次不自动决定仓位 |

Research 的[终值与期限](https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/valuation.py#L266-L322)先按情景计算，再[加权终值并年化](https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/valuation.py#L166-L180)，不是对三个年化收益率取加权平均。Durable 中 `server/contract/comparison.ts` 定义参数，`server/ledger/returns-ahead.ts` 计算第五年价值、摊薄和反推利润。其基准情形的年化不等同于 Research 的概率加权期望年化。

**还要问“第几名”指哪张表。** Durable 的 `server/ledger/comparison.ts` 给工具的顺序按基准年化；展示层 `inOrder()` 将距最高年化不足 2 个百分点的公司先按看错时损失较小者排序。一个名次变化可能只是呈现规则不同。对照要带原值、规则和价格日，不摘录名次投票。

**公开案例：看法变化还是倍数变化？** [Research 续研复核记录](https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/docs/judgment-validation.md#L62-L71)中，工业富联的一份报告在固定本期其余输入、仅将中性退出市盈率从 15 倍换回 11.5 倍后，期望年化从 16.13% 降至 9.01%，跨过了 10% 门槛。它说明该判断对倍数敏感，不证明哪一个倍数正确。独立首判结束后，值得另查的是资本回报、竞争格局和利润持续性是否支持更高倍数，而非把两个倍数平均。参见 [price-implied-expectations-analysis](/concepts/company-analysis/price-implied-expectations-analysis)。

## 怎样识别研究资源是否过度集中

先按公司识别首次覆盖，再统计完成任务的构成；任务数不能代替耗时或费用。对于 [Research 的任务表](https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/a_share_research/db.py#L34-L59)，先取 `kind=research` 且 `status=done` 的全部历史记录，在每个 `company_key` 内按 `finished_at` 和 `id` 排序，最后按完成时间截取观察窗口。先截窗口再找首份，会把窗口以前已研究的公司错算成新发现。无提问的新研究也可以从普通续研入口进入，不能拿任务类型代替首份判断。

**有限经验：一组去标识化的 30 日历史汇总。** 190 次完成研究覆盖 67 家公司，其中普通研究与续研入口 114 次、独立二检 40 次、历史资金跟进 20 次、用户问题 12 次、事件复核 4 次。按全部历史中的首次完成计算，28 次首次覆盖，162 次再次研究。再次研究占任务的 85.3%；首次覆盖的公司占窗口内不同公司的 41.8%（28/67）。两个比例回答不同问题。这组汇总只用于说明分母，原始样本未公开，不能从公开代码复现这些计数。任务跨多个判断版本，入口分布也不代表后续的任务结构。

**可以据此提出的问题**是：增加一批自主探索，是否能在存量跟踪之外带来可核验的新信息？**不能据此得出的结论**是 85.3% 都是浪费，或 Durable 已经更擅长发现公司。二检、重大披露跟进和纠错都有正当价值；缺少同口径的另一组记录时，不能比较发现效率。统计独立样本的原则见 [repeated-measures-statistical-power-for-ai-evaluation](/concepts/repeated-measures-statistical-power-for-ai-evaluation)。

## 运行差异对协作的影响

- **批次入口。** Research 有队列与周期性发现机制。Durable 的后台会话能恢复，不能据此推断已有独立的周期发现批次。Web 的 `findChanges()` 会组织专用任务及历史线索，MCP 的通用 `research_start` 只按提供的问题开会话。若增加定期发现，应复用专用业务入口，为每次独立发起保留不同请求标识，重试才使用原标识。
- **首判与最新判断。** Research 的正式卡可能被后续报告替代，Durable 的现行假设、同公司同期间的利润区间也可能更新。比较首次预测必须取对照前保留的原件。无法证明旧结论何时可见或原件已丢失，就不能补称为盲测。
- **短期诊断与长期记分。** Durable 可在第 20 或第 60 个交易日比较模拟采纳与维持，另按公司和方向合并重叠建议、看 20 个交易日的相对表现。Research 的[资金建议记分](https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/docs/judgment-validation.md#资金建议)从首笔模拟成交起看 3、6、12 个月，以 6 个月为主；[实盘目标](https://github.com/on195594/a-share-research/blob/4fb9ec3959b26d4d7b8095910208af6c975604f3/DESIGN.md#L3-L9)另用剔除出入金影响的扣费后收益对照同期中证 800 全收益。方向相对基准、单个方案差额和实盘净值不能相加或混评。也不能用事后能看到的网页重建当时未冻结的证据。
- **资源与认知独立。** 两个运行时可以分别恢复，却仍可能共用模型供应、行情来源和请求额度。先错开重计算、显式记录缺失和失败，再根据同错案例决定是否引入不同来源或模型。多跑一遍不等于新增一份独立证据。

## Relations

- related: [dual-track-investment-research-charter](/concepts/dual-track-investment-research-charter), [price-implied-expectations-analysis](/concepts/company-analysis/price-implied-expectations-analysis), [repeated-measures-statistical-power-for-ai-evaluation](/concepts/repeated-measures-statistical-power-for-ai-evaluation)

