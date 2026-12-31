---
title: 自由现金流与估值口径
created: 2026-11-14
updated: 2026-12-26
type: concept
tags:
  - investment
  - research
sources:
  - https://pages.stern.nyu.edu/~adamodar/New_Home_Page/definitions.html
  - https://pages.stern.nyu.edu/~adamodar/pdfiles/valn2ed/ch15.pdf
  - https://pages.stern.nyu.edu/~adamodar/pdfiles/valn2ed/ch14.pdf
  - https://www.berkshirehathaway.com/letters/1986.html
  - https://www.berkshirehathaway.com/letters/1992.html
  - https://cas.xmu.edu.cn/info/2083/4954.htm
  - https://www.shui5.cn/article/9e/24800.html
  - https://kjs.mof.gov.cn/zt/kjzzss/kuaijizhunzeshishi/200806/t20080618_46250.htm
  - https://kjs.mof.gov.cn/zt/kjzzss/kuaijizhunzeshishi/201910/t20191028_3411190.htm
  - https://storage.fasb.org/ASU_2016-02_Section_A.pdf
  - https://www.sec.gov/rules-regulations/staff-guidance/corporation-finance-interpretations/non-gaap-financial-measures
  - https://www.morganstanley.com/im/publication/insights/articles/article_stockbasedcompensation.pdf
  - https://www.morganstanley.com/im/en-us/individual-investor/insights/consilient-observer/which-one-is-it-equity-issuance-retirement.html
  - https://www.morganstanley.com/content/dam/im/assets/publication/thought-leadership/consilient-observer/article_tofreeornottofree_ltr.pdf
  - https://www.ifrs.org/issued-standards/list-of-standards/ifrs-18-presentation-and-disclosure-in-financial-statements/
  - https://www.ifrs.org/content/dam/ifrs/project/primary-financial-statements/ifrs-standard/projectsummary-ifrs18-april2024.pdf
  - https://www.ifrs.org/content/dam/ifrs/publications/html-standards/english/2026/issued/ias7.html
  - https://www.ifrs.org/content/dam/ifrs/publications/html-standards/english/2026/issued/ifrs16.html
  - https://www.ifrs.org/content/dam/ifrs/publications/html-standards/english/2026/issued/ifrs18.html
  - https://kpmg.com/us/en/articles/2026/ifrs-18-changes-statement-cash-flows.html
  - https://gaapio.com/blog/asc-842-vs-ifrs-16-lease-accounting-differences
  - https://www.legal500.com/intelligence/china/accounting-and-audit/cas-21-compliance-impacting-key-growth-sectors
  - docs:https://zenodo.org/records/20650537
status: stable
description: 区分 FCFF、FCFE 和所有者盈余，按实际采用的准则对齐现金流分类、租赁与股权激励，区分历史 FCF 和预测。
aliases:
  - 现金流估值口径
  - 自由现金流
  - 所有者盈余
  - fcf-valuation-basis
  - owner-earnings-and-fcf
volatility: low
review_by: 2027-11-15
verified_at: 2026-11-15
---

# 自由现金流与估值口径

## Summary

先确认现金流归属哪类资本提供者，再匹配折现率、价值口径与再投资要求：“CFO 减购建支出”并非天然的 FCFF 或 FCFE，维护性资本开支拆分不可靠时须诚实保留未知。

跨期比较先读第 2.1 节的准则切换条件。第 3.1 节的云厂商案例把已披露数据与报告当时的一致预期分开，不能用预期填补实际数。两项均有独立于整页的局部复核记录。

关键词：CFO、经营现金流、资本开支、FCFF、FCFE、owner earnings、所有者盈余、维护性资本开支、增长性资本开支、营运资本、税盾、WACC、股权成本、企业价值、股权价值、终值、安全边际。

章节路由：`问题` · `来源与实际核对范围` · `适用条件` · `所需证据` · `分析方法` · `常见误判` · `后续验证` · `Relations`

## 问题

公司产生的现金归谁所有？增长消耗多少再投资？折现结果对应经营资产价值还是股东权益价值？本卡用于对齐现金流归属与估值口径，不提供投资收益承诺或自动买卖规则。

## 来源与实际核对范围

- **估值与所有者盈余原典**：2026-11-14 核对 Damodaran [《Financial Measures and Ratios》](https://pages.stern.nyu.edu/~adamodar/New_Home_Page/definitions.html) 与《Investment Valuation》[第 14 章（FCFE）](https://pages.stern.nyu.edu/~adamodar/pdfiles/valn2ed/ch14.pdf)、[第 15 章（FCFF、再投资、终值与 EV 转股权价值）](https://pages.stern.nyu.edu/~adamodar/pdfiles/valn2ed/ch15.pdf) 定义（未逐一复算书中公司算例）；2026-11-15 核对 Buffett [1986 年致股东信](https://www.berkshirehathaway.com/letters/1986.html)（附录 Owner Earnings 定义与 Scott Fetzer 案例）及 [1992 年致股东信](https://www.berkshirehathaway.com/letters/1992.html)（Williams 内在价值方程与安全边际）。
- **跨市场会计准则**：2026-11-15 核对 [《企业会计准则第 31 号——现金流量表》全文](https://www.shui5.cn/article/9e/24800.html) 与 [会企 03 表应用指南](https://cas.xmu.edu.cn/info/2083/4954.htm)（第 4–16 条）；2026-11-25 核对 [IFRS 18 准则页](https://www.ifrs.org/issued-standards/list-of-standards/ifrs-18-presentation-and-disclosure-in-financial-statements/)、[IFRS 18 项目摘要（2024-04）](https://www.ifrs.org/content/dam/ifrs/project/primary-financial-statements/ifrs-standard/projectsummary-ifrs18-april2024.pdf)、[IAS 7（2026 汇编版 §17(e)/§18(b)/§33A–34A）](https://www.ifrs.org/content/dam/ifrs/publications/html-standards/english/2026/issued/ias7.html)、[KPMG 实务解读（2026-06-01）](https://kpmg.com/us/en/articles/2026/ifrs-18-changes-statement-cash-flows.html) 及 [ASC 842 vs. IFRS 16](https://gaapio.com/blog/asc-842-vs-ifrs-16-lease-accounting-differences)、[中国 CAS 21 租赁要点](https://www.legal500.com/intelligence/china/accounting-and-audit/cas-21-compliance-impacting-key-growth-sectors)。
- **SBC 与负 FCF 实证**：2026-11-19 核对 Mauboussin & Callahan 关于 [SBC 估值（2023-04-18）](https://www.morganstanley.com/im/publication/insights/articles/article_stockbasedcompensation.pdf)、[股权发行与回购（2024-07-24）](https://www.morganstanley.com/im/en-us/individual-investor/insights/consilient-observer/which-one-is-it-equity-issuance-retirement.html) 与 [FCF/ROIC 周期（2026-09-17）](https://www.morganstanley.com/content/dam/im/assets/publication/thought-leadership/consilient-observer/article_tofreeornottofree_ltr.pdf) 公开节选（未复算全文模型）；2026-11-21 核对 Brina（2026-06-12，[Zenodo:20650537](https://zenodo.org/records/20650537) v1.0）表 1 2010–2024 年标普 500 非金融样本（`n = 2,103`）秩相关数据（未本地复跑代码）。标为“本页推论”的内容属应用建议而非投资收益保证。

## 适用条件

拥有可追溯合并报表与业务融资披露的非金融企业。银行、保险、证券不直接套用；含金融子公司的集团须先剥离存贷款干扰；亏损、重组或商业模式剧变期不宜线性外推历史净额。

## 所需证据

同期间、同合并范围的三表及附注（税率与实缴税款、利息归类、有息债务与净借款、少数股东权益、非经营资产、资本开支与折旧摊销、营运资本变动、租赁/并购支出及扩产改造计划）；未披露维护性与增长性资本开支拆分时明确标注未知，严禁用折旧或固定比例冒充。

## 分析方法

### 1. 先给现金流命名，再估值

| 口径 | 定义或勾稽 | 对象与用途 |
|---|---|---|
| CFO − 资本开支 | 报表经营现金流净额减所定义资本开支（须注明是否含无形资产、并购与租赁） | 现金剩余粗略近似；未校准利息、融资与合并范围前不等于 FCFF 或 FCFE |
| FCFF | $\text{EBIT}(1 - \text{经营税率}) + \text{折旧摊销} - \text{资本开支} - \Delta\text{非现金经营营运资本}$ | 债权与股权共享的经营现金流，按 WACC 折现得经营资产价值 |
| FCFE | $\text{对应股权净利润} + \text{折旧摊销} - \text{资本开支} - \Delta\text{非现金经营营运资本} + \text{净借款}$ | 普通股股东可得现金流（优先股、少数股东与调整项须同范围），按股权成本折现；不等于当期分红 |
| owner earnings（1986 股东信） | `(a)` 报告盈余 + `(b)` 折旧损耗摊销等非现金项 − `(c)` 维持长期竞争地位与单位产销量所需的年均资本化支出及必要新增营运资本 | 经济维持后的所有者造血估计（如 Scott Fetzer 净资产 `1.724` 亿美元、收购价 `3.15` 亿美元含 `1.426` 亿溢价及年均 `1,160` 万非现金摊销；宁要模糊正确勿取漏扣 `(c)` 的欺骗性精确） |

- **本页推论（合并与归母勾稽）**：合并净利润配合并再投资/净借款得出的是合并股权现金流，须转换至一致的归母口径或在合并估值中单独评估扣除少数股东索取权（禁机械扣账面值，亦禁仅换归母利润却沿用合并资本开支）。
- **企业价值到股权价值桥接**：FCFF 折现后加回未计入经营现金流的超额现金与非经营资产，减去有息债务及非普通股索取权（严防资产收益与资产价值双重计入；FCFE 已属股权口径，禁再减净债务；币种、名义/实际与税盾口径须严格配对）。

### 2. 利息、税与营运资本不重算

- **税盾不重算**：Damodaran 的 FCFF 为偿债前无杠杆现金流，债务税盾体现在 WACC 税后债务成本中，从含息口径推导时严禁既保税盾又重复加回。
- **中国一般企业。** [财政部《企业会计准则第 31 号》第 8、13、15–16 条](https://kjs.mof.gov.cn/zt/kjzzss/kuaijizhunzeshishi/200806/t20080618_46250.htm) 要求主表按直接法列示经营现金流，附注另将净利润调节为经营现金流净额。债务利息支付与股利、利润分配同列筹资活动，不能将整项都当作利息。从主表 CFO 推导 FCFE 时需单独扣除尚未计入的利息支付。推导 FCFF 时不要再加回未扣的利息，另核对实付税费与无杠杆经营税负的差额。两种推导都要避免重复扣减 CFO 已含的营运资本变动。

### 2.1 跨准则现金流分类与租赁本金错配（US GAAP / CAS / IFRS 18）

[IFRS 18 §§C1–C2](https://www.ifrs.org/content/dam/ifrs/publications/html-standards/english/2026/issued/ifrs18.html) 适用于 **2027-01-01 及以后开始的年度报告期**，允许提前采用，按追溯法执行。下表比较一般企业的常见现金流。CFO、CFI 和 CFF 分别指经营、投资和筹资活动现金流。

| 项目 | US GAAP（ASC 230 / 842） | 中国准则（CAS 31 / 21） | 采用 IFRS 18 前的 IAS 7 | 采用 IFRS 18 后的 IAS 7（无指定主要业务活动） |
|---|---|---|---|---|
| 间接法 CFO 起点 | 净利润 | 附注从净利润调节 | 实务常从税后利润起算 | 营业利润或亏损 |
| 支付利息与股利 | 一般付息计 CFO，股利计 CFF | 两者均计 CFF | 各按一贯政策计 CFO 或 CFF | 两者均计 CFF |
| 收到利息与股利 | 通常计 CFO | 属于取得投资收益的计 CFI | 各按一贯政策计 CFO 或 CFI | 两者均计 CFI |
| 承租人结算租赁负债 | 融资租赁本金计 CFF，利息按 ASC 230。经营租赁付款通常计 CFO | 本金和利息计 CFF | 本金计 CFF，利息随付息政策 | 本金和利息计 CFF |

**指定主要业务活动。** 采用 IFRS 18 后，若投资资产或向客户提供融资是主要业务活动，按 [IAS 7 §§18(b)、33A、34A–34D](https://www.ifrs.org/content/dam/ifrs/publications/html-standards/english/2026/issued/ias7.html) 核对利润表中的对应收支分类。收到利息、收到股利、支付利息三类现金流各自归入单一类别。若对应损益分属多类，按会计政策在相关类别中选一类。支付股利仍计 CFF。

**租金分类先查负债计量。** [IFRS 16 §§27–28、50](https://www.ifrs.org/content/dam/ifrs/publications/html-standards/english/2026/issued/ifrs16.html) 和[财政部《企业会计准则第 21 号》第 17–18、53 条](https://kjs.mof.gov.cn/zt/kjzzss/kuaijizhunzeshishi/201910/t20191028_3411190.htm) 下，按指数或比率变动的租金按租赁期开始日的指数或比率纳入初始计量。**未纳入租赁负债计量**的可变租金、适用简化处理的短期和低价值资产租赁付款计 CFO。[ASC 842-20-45-5](https://storage.fasb.org/ASU_2016-02_Section_A.pdf) 对经营租赁也有例外，付款中为使另一项资产达到预定用途所需状态和地点而发生的成本计 CFI。

**公司披露的 FCF。** 按 [IFRS 18 §117](https://www.ifrs.org/content/dam/ifrs/publications/html-standards/english/2026/issued/ifrs18.html)，管理层定义的业绩指标（MPM）须是收入与费用的小计，现金流指标 FCF 不在此范围内。美国 SEC 工作人员[非 GAAP 指引问答 102.07](https://www.sec.gov/rules-regulations/staff-guidance/corporation-finance-interpretations/non-gaap-financial-measures) 提醒核对 FCF 的计算与调节表，CFO 减资本开支后仍可能需要偿债。

本页推论（跨市场同口径校准）：
- **识别分类变化造成的表观增长**。如果公司采用新口径后把付息从 CFO 移入 CFF，直接拼接旧口径与新口径会抬高 CFO 的表观增长。先确认财年起点、是否提前采用、比较期是否重述。已有同口径重述数就避免再次调整，尚未披露时保留不可比标记。不能凭报告发布日期、上市地点或本页复核日推断已经切换。
- **校准租赁付款。** 若要比较支付租金后的现金剩余，从 CFO 减所定义的资本开支起算，再扣除两者都未涵盖的租赁付款。例如租赁本金 80、利息 20，若利息已进 CFO、本金列 CFF，只需再扣 80。若本息全列 CFF，则再扣 100。以上为合成示例，假设资本开支不含这两笔付款。若按债务处理租赁负债，则要同步校准经营利润、再投资和企业价值到股权价值的转换，避免既扣租金又扣同一负债（见 [growth-reinvestment-and-return-on-capital](/concepts/company-analysis/growth-reinvestment-and-return-on-capital)）。

> [!volatile]
> verified_at: 2026-12-01
> review_by: 2027-03-31
> source: https://kpmg.com/us/en/articles/2026/ifrs-18-changes-statement-cash-flows.html
>
> 近期准则生效切换窗口：IFRS 18 对 IAS 7 的现金流分类修订（营业利润起算、取消一般非金融企业利息与股利分类选择权）自 `2027-01-01` 及以后开始的年度报告期强制生效。本方法卡主体估值原理维持 `volatility: low`，但港/欧股首批采用 IFRS 18 后的比较期追溯重述与金融数据终端拼接情况须在 `2027-03-31` 财报季窗口复核。

### 3. 维护与增长必须和增长假设一起解释

Damodaran 稳定回报恒等式满足：$\text{经营增长率} = \text{再投资率} \times \text{ROC}$。维护性支出不等于折旧，拆不可靠即留白；若采用仅扣维护支出的 owner earnings 却假设高增长，必须另扣支撑该增长的增量再投资（与 Buffett 1992 年信一致：高资本消耗且低回报的增长毁灭价值，详见 [growth-reinvestment-and-return-on-capital](/concepts/company-analysis/growth-reinvestment-and-return-on-capital)）。

### 3.1 股权激励（SBC）稀释与阶段性负 FCF 的估值边界

- **SBC 现金流扣回与稀释二选一**：间接法 CFO 通常加回非现金 SBC（[Mauboussin 2023](https://www.morganstanley.com/im/publication/insights/articles/article_stockbasedcompensation.pdf) 估计 2022 年 Russell 3000 SBC 约 `2,700` 亿美元、IT 板块占 CFO 达 `18.8%`）。估值须前后一致二选一：（1）将未来 SBC 视同现金薪酬从 CFO 扣回；（2）保留加回但在分母显式计入未来授予稀释，且两种方法均须计入估值日已授予未行权索取权。对回购抵消稀释的公司（[Mauboussin 2024](https://www.morganstanley.com/im/en-us/individual-investor/insights/consilient-observer/which-one-is-it-equity-issuance-retirement.html)，样本内净发股公司历史股东回报平均偏弱），须核对“回购股数 − 含员工获股的新发股数”后的净减股数及回购价相对内在价值的高低。
- **区分高 ROIIC 扩张负 FCF 与造血恶化**：[Mauboussin（2026）](https://www.morganstanley.com/content/dam/im/assets/publication/thought-leadership/consilient-observer/article_tofreeornottofree_ltr.pdf) 强调新增投资预期回报高于资本成本时阶段性负 FCF 仍创造价值；[Brina（2026，Zenodo:20650537）](https://zenodo.org/records/20650537) 标普 500 样本中截断于 `[0, 1]` 的净再投资率与未来超额回报秩相关为 `-0.045`，构造的 FCFROIC 为 `+0.084` 仍低于纯 ROIC。本页推论：对高 SBC 或重资本周期股并列展示扣回 SBC 前后的现金流，FCF 转负时回到 [growth-reinvestment-and-return-on-capital](/concepts/company-analysis/growth-reinvestment-and-return-on-capital) 逐案核查增量资本回报与订单兑现路径。

> [!volatile]
> verified_at: 2026-11-19
> review_by: 2027-03-31
> source: https://www.morganstanley.com/content/dam/im/assets/publication/thought-leadership/consilient-observer/article_tofreeornottofree_ltr.pdf
>
> Mauboussin & Callahan（2026-09-17）以五大超大规模云厂商（Amazon、Alphabet、Microsoft、Meta、Oracle）的 AI 资本开支周期为例：五家公司合计过去四季（TTM）FCF 从 2024Q1 约 `1,700` 亿美元（占股权市值的 FCF 收益率 `2.0%`）降至 2026Q2 约 `350` 亿美元（FCF 收益率 `0.3%`）；报告发表时点引用的一致预期显示合计 TTM FCF 于 2027Q3 触底至约 `-2,650` 亿美元，并于 2030 年回升至近 `5,050` 亿美元。上述 2027–2030 年数值属于卖方一致预期快照而非已实现财报事实，随后续季报资本开支指引动态修正，应在复核窗口内重验或仅作周期案例背景。

### 4. 终值与安全边际

结合 Williams（1938）折现价值方程与 Damodaran 终值公式 $\text{TV} = \text{FCFF}_{n+1} / (\text{WACC} - g)$（须满足 $\text{WACC} > g$，下一期现金流与稳定期 ROC 及再投资率自洽，并折回估值日）。本页推论：并列多组有经济依据的情景观察终值敏感性；安全边际（Buffett 1992）以口径可辨与偿债生存风险可控为前提，**不设通用固定折扣**，证据不足时应判定“不足以定价”（反向核查隐含预期见 [price-implied-expectations-analysis](/concepts/company-analysis/price-implied-expectations-analysis)）。

## 常见误判

- 将“CFO − 购建支出”直呼 FCFF，或混配归母利润与全集团现金流、在 FCFE 上重复扣减净债务。
- 在已含营运资本变动的 CFO 上重复扣减营运资本，或忽略采用 IFRS 18 前后付息分类变化造成的拼接假象及 IFRS 16 / CAS 21 租赁本金错配。
- 拿折旧冒充维护性 CapEx，忽略高 SBC 股本稀释，或脱离增量资本回报率（ROIIC）单凭当期 FCF 正负决定买卖。
- 采用仅扣维护支出的 owner earnings 却不为高增长另扣增量再投资，或用单一终值制造虚假确定性。

## 后续验证

事前归档勾稽口径、再投资与资本成本假设，事后随新财报区分口径重分类偏差与真实经营预测偏差；接入组合时按 [investment-risk-control-framework](/concepts/investment-risk-control-framework) 与 [ordinary-investor-investment-system](/concepts/ordinary-investor-investment-system) 明确核心仓或进攻仓归属与风控门禁。

## Relations

- depends_on: [earnings-quality-and-cash-conversion](/concepts/company-analysis/earnings-quality-and-cash-conversion), [growth-reinvestment-and-return-on-capital](/concepts/company-analysis/growth-reinvestment-and-return-on-capital)
- related: [company-analysis-decision-map](/queries/company-analysis-decision-map), [balance-sheet-solvency-and-distress-risk](/concepts/company-analysis/balance-sheet-solvency-and-distress-risk), [price-implied-expectations-analysis](/concepts/company-analysis/price-implied-expectations-analysis), [investment-risk-control-framework](/concepts/investment-risk-control-framework), [ordinary-investor-investment-system](/concepts/ordinary-investor-investment-system)

