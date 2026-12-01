---
title: 自由现金流与估值口径
created: 2026-11-14
updated: 2026-12-01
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
  - https://www.morganstanley.com/im/publication/insights/articles/article_stockbasedcompensation.pdf
  - https://www.morganstanley.com/im/en-us/individual-investor/insights/consilient-observer/which-one-is-it-equity-issuance-retirement.html
  - https://www.morganstanley.com/content/dam/im/assets/publication/thought-leadership/consilient-observer/article_tofreeornottofree_ltr.pdf
  - https://www.ifrs.org/issued-standards/list-of-standards/ifrs-18-presentation-and-disclosure-in-financial-statements/
  - https://www.ifrs.org/content/dam/ifrs/project/primary-financial-statements/ifrs-standard/projectsummary-ifrs18-april2024.pdf
  - https://www.ifrs.org/content/dam/ifrs/publications/html-standards/english/2026/issued/ias7.html
  - https://kpmg.com/us/en/articles/2026/ifrs-18-changes-statement-cash-flows.html
  - https://gaapio.com/blog/asc-842-vs-ifrs-16-lease-accounting-differences
  - https://www.legal500.com/intelligence/china/accounting-and-audit/cas-21-compliance-impacting-key-growth-sectors
  - docs:https://zenodo.org/records/20650537
status: stable
description: 公司分析方法卡：区分 CFO 减资本开支、FCFF、FCFE 与 owner earnings，对照 US GAAP、中国 CAS 与
  2027 年生效的 IFRS 18 / IAS 7 现金流分类及跨准则租赁本金错配，匹配折现率、SBC 稀释与高 ROIC 负 FCF 边界。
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
- **本页推论（中国 CAS 31 会企 03 表口径）**：中国一般企业主表 CFO **未扣除债务利息支出**（利息与股利合并列于筹资活动“分配股利、利润或偿付利息支付的现金”），而主表“支付的各项税费”亦不自动等于无杠杆经营税负。对照附注补充资料推导时：算 FCFE 不可漏减偿付利息，算 FCFF 不可在未扣息 CFO 上重复加回利息，且不可重复扣减 CFO 已含的营运资本变动（并购、汇率与重分类会使资产负债表余额差偏离现金流表调整额）。

### 2.1 跨准则现金流分类与租赁本金错配（US GAAP / CAS / IFRS 18）

自 **2027-01-01 及以后年度期间**强制生效（允许提前采用并追溯重述比较期）的 [IFRS 18](https://www.ifrs.org/issued-standards/list-of-standards/ifrs-18-presentation-and-disclosure-in-financial-statements/) 修订了 [IAS 7](https://www.ifrs.org/content/dam/ifrs/publications/html-standards/english/2026/issued/ias7.html)（见 [项目摘要](https://www.ifrs.org/content/dam/ifrs/project/primary-financial-statements/ifrs-standard/projectsummary-ifrs18-april2024.pdf)、[KPMG 解读](https://kpmg.com/us/en/articles/2026/ifrs-18-changes-statement-cash-flows.html)），取消了一般非金融企业利息与股利分类选择权：

| 现金流项目 / 规则 | US GAAP（ASC 230 / 842） | 中国准则（CAS 31 / 21） | 旧版 IFRS（2027 前） | 新版 IFRS 18 修订后 IAS 7（2027 起一般非金融企业） |
| :--- | :--- | :--- | :--- | :--- |
| **间接法 CFO 起算点** | 净利润 | 附注补充资料以净利润起算 | 净利润或税前利润不一 | **强制统一以“营业利润（Operating Profit）”起算**（IAS 7.18(b)） |
| **支付的利息 / 股利** | 利息计 **CFO**；股利计 CFF | 利息与股利**均计 CFF** | 均可自由选择 CFO 或 CFF | **股利一律计 CFF（IAS 7.33A）；利息计 CFF（IAS 7.34A，特定主业除外）** |
| **收到的利息与股利** | 计入 **CFO** | 计入 CFI（主业除外） | 可选 CFO 或 CFI | **强制计入 CFI**（IAS 7.34A，特定主业除外） |
| **承租人租赁现金流** | 经营租赁全额计 **CFO**；融资租赁本金计 CFF | 使用权资产本金计 **CFF**（豁免与可变租金计 CFO） | 本金强制计 **CFF**（IAS 7.17(e)），利息随政策 | **本金与利息全部计入 CFF**（短期/低价值豁免与可变租金仍计 CFO） |
| **管理层业绩指标（MPM）** | Non-GAAP 流动性调节 | 按监管非准则指引披露 | 无统一 MPM 审计约束 | FCF 属现金流指标，**不属于“收入与费用小计”MPM** |

本页推论（跨市场同口径校准）：
- **识别 2027 年 IFRS 18 切换假象**：原将付息计入 CFO 的港/欧股公司切换至 IFRS 18 后利息移入 CFF，数据源拼接 2026 原披露数与 2027 新口径数时会机械虚增报表 CFO；同比须优先取 2027 年报重述后的 2026 比较数且勿重复调整该项，对标美股时再按 FCFF / FCFE 统一利息与税盾。
- **校准重租赁行业跨准则错配**（[ASC 842 vs. IFRS 16](https://gaapio.com/blog/asc-842-vs-ifrs-16-lease-accounting-differences)、[CAS 21](https://www.legal500.com/intelligence/china/accounting-and-audit/cas-21-compliance-impacting-key-growth-sectors)）：零售、航空、餐饮、酒店与数据中心行业中，IFRS 16 / CAS 21 将租赁本金移入 CFF 而美股 ASC 842 将经营租金全留 CFO，直接比“CFO − CapEx”会系统虚高 IFRS / A 股表面 FCF；须扣回 CFF 内的租赁本息或统一采用含租赁负债的 EV / FCFF 口径（投入资本侧对称校准见 [growth-reinvestment-and-return-on-capital](/concepts/company-analysis/growth-reinvestment-and-return-on-capital)）。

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
- 在已含营运资本变动的 CFO 上重复扣减营运资本，或忽略 2027 年 IFRS 18 付息移出 CFO 的拼接假象及 IFRS 16 / CAS 21 租赁本金错配。
- 拿折旧冒充维护性 CapEx，忽略高 SBC 股本稀释，或脱离增量资本回报率（ROIIC）单凭当期 FCF 正负决定买卖。
- 采用仅扣维护支出的 owner earnings 却不为高增长另扣增量再投资，或用单一终值制造虚假确定性。

## 后续验证

事前归档勾稽口径、再投资与资本成本假设，事后随新财报区分口径重分类偏差与真实经营预测偏差；接入组合时按 [investment-risk-control-framework](/concepts/investment-risk-control-framework) 与 [ordinary-investor-investment-system](/concepts/ordinary-investor-investment-system) 明确核心仓或进攻仓归属与风控门禁。

## Relations

- depends_on: [earnings-quality-and-cash-conversion](/concepts/company-analysis/earnings-quality-and-cash-conversion), [growth-reinvestment-and-return-on-capital](/concepts/company-analysis/growth-reinvestment-and-return-on-capital)
- related: [company-analysis-decision-map](/queries/company-analysis-decision-map), [balance-sheet-solvency-and-distress-risk](/concepts/company-analysis/balance-sheet-solvency-and-distress-risk), [price-implied-expectations-analysis](/concepts/company-analysis/price-implied-expectations-analysis), [investment-risk-control-framework](/concepts/investment-risk-control-framework), [ordinary-investor-investment-system](/concepts/ordinary-investor-investment-system)

