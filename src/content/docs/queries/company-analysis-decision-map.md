---
title: 公司基本面分析决策地图
created: 2026-11-19
updated: 2026-12-29
type: query
tags:
  - investment
  - research
  - decision
  - risk-control
sources:
  - concepts/company-analysis/earnings-quality-and-cash-conversion.md
  - concepts/company-analysis/balance-sheet-solvency-and-distress-risk.md
  - concepts/company-analysis/corporate-governance-and-agency-risk.md
  - concepts/company-analysis/cyclical-earnings-normalization.md
  - concepts/company-analysis/growth-reinvestment-and-return-on-capital.md
  - concepts/company-analysis/competitive-advantage-period-and-capital-allocation.md
  - concepts/company-analysis/free-cash-flow-and-valuation-basis.md
  - concepts/company-analysis/price-implied-expectations-analysis.md
  - concepts/ordinary-investor-investment-system.md
  - concepts/investment-risk-control-framework.md
  - queries/pre-trade-risk-checklist.md
  - queries/tactical-trading-execution-decision-map.md
status: stable
description: 按四步尽调路由八张公司分析方法卡，查明报告期、实际采纳的会计政策与研究样本边界，再衔接组合风控。
aliases:
  - company-analysis-index
  - fundamental-analysis-decision-map
  - 公司分析决策地图
volatility: low
review_by: 2027-12-02
verified_at: 2026-12-02
---

# 公司基本面分析决策地图

## Summary

本页把 `concepts/company-analysis/` 下的公司分析方法卡组织为面向尽调与投资决策的检索总入口，回答两个问题：**面对一家具体公司时，应该按什么顺序核查基本面？遇到特定财务或估值疑问时，应该先调用哪张方法卡？**

先读目标卡片的来源和适用条件，再用公司原始披露核对。涉及准则过渡时，分别查[费用披露](/concepts/company-analysis/earnings-quality-and-cash-conversion#21-供应链金融反向保理与损益费用自然属性拆解核查)和[现金流分类](/concepts/company-analysis/free-cash-flow-and-valuation-basis#21-跨准则现金流分类与租赁本金错配us-gaap--cas--ifrs-18)的局部复核记录。本地图的年审日期不覆盖这些记录。研究结果不构成交易信号，仓位约束见 [investment-risk-control-framework](/concepts/investment-risk-control-framework)。

## 使用边界

- 本页适用于非金融类企业的公开基本面研究；银行、保险、券商等金融企业以及尚无稳定经营现金流的早期亏损企业不能机械套用常规现金流与 ROIC 比率。
- 方法卡之间是互补与递进关系，不以单一指标（如低 PE、高股息率、高报表 FCF 或单一 DCF 目标价）直接做出投资结论。
- 基本面研究通过不等于立即下单；进入组合前仍须经过 [ordinary-investor-investment-system](/concepts/ordinary-investor-investment-system) 的资金分层与 [pre-trade-risk-checklist](/queries/pre-trade-risk-checklist) 的交易前风控门禁。

## 四步标准尽调顺序

`[综合]` 评估一家新标的或复核已有持仓时，建议按以下四步推进，避免在利润质量或周期位置未核清前直接陷入估值计算：

| 阶段 | 核心问题 | 主调用方法卡 | 阻断或降级条件 |
| :--- | :--- | :--- | :--- |
| **第一步：质量、生存与治理闸门** | 报告利润是否转化为经营现金流？资产负债表与债务到期结构能否承受下行冲击？控股股东、股权质押、薪酬激励与审计信号是否存在代理风险红旗？ | [earnings-quality-and-cash-conversion](/concepts/company-analysis/earnings-quality-and-cash-conversion) · [balance-sheet-solvency-and-distress-risk](/concepts/company-analysis/balance-sheet-solvency-and-distress-risk) · [corporate-governance-and-agency-risk](/concepts/company-analysis/corporate-governance-and-agency-risk) | 存在无法桥接的持续不回款、账龄/库龄恶化、短期流动性无法覆盖到期债务/困境概率显著，或出现审计师年报前辞任、公司层面内控重大缺陷及非公允资金占用时，降级为“待核查”或直接规避。 |
| **第二步：商业模式、周期与护城河校准** | 盈利是否处于景气高位？ROIC/ROIIC 是否高于资本成本、护城河能维持多久（CAP）、管理层资本配置是否创造价值？ | [cyclical-earnings-normalization](/concepts/company-analysis/cyclical-earnings-normalization) · [growth-reinvestment-and-return-on-capital](/concepts/company-analysis/growth-reinvestment-and-return-on-capital) · [competitive-advantage-period-and-capital-allocation](/concepts/company-analysis/competitive-advantage-period-and-capital-allocation) | 周期高位利润未正常化、增长伴随低于资本成本的再投资、或管理层持续毁灭价值时，拒绝用当期低 PE 或名义增速外推。 |
| **第三步：现金流口径与预期差** | 估算企业还是股东的现金流？利息、再投资与股权激励如何计入？当前股价隐含了怎样的增速与利润率要求？ | [free-cash-flow-and-valuation-basis](/concepts/company-analysis/free-cash-flow-and-valuation-basis) · [price-implied-expectations-analysis](/concepts/company-analysis/price-implied-expectations-analysis) | 现金流对象与折现率错配、维护资本开支不可拆解且终值过于敏感时，结论保留“不足以定价”。 |
| **第四步：组合角色与风控接入** | 该标的属于核心仓长期配置还是进攻仓机会？仓位上限、失效条件与退出计划是什么？ | [ordinary-investor-investment-system](/concepts/ordinary-investor-investment-system) · [investment-risk-control-framework](/concepts/investment-risk-control-framework) · [pre-trade-risk-checklist](/queries/pre-trade-risk-checklist) | 先确定资金层。核心仓默认以分散的宽基配置为主；只有事前方案允许时才配置个股，并记录集中度上限和基本面失效退出条件。进攻仓按止损距离核算实际初始风险（`1R`），同时检查单笔预算与组合风险上限。未满足对应条件时暂缓操作。 |

## 按具体问题快速路由

`[综合]` 以下场景映射用于在研究或复盘中快速定位对应卡片，不替代原卡的完整适用条件：

| 真实研究问题 | 优先阅读卡片 | 关键检查项 |
| :--- | :--- | :--- |
| 利润增长很快，但经营现金流很弱或波动剧烈，是否可信？ | [earnings-quality-and-cash-conversion](/concepts/company-analysis/earnings-quality-and-cash-conversion) | 对齐报告期起点和合并范围，查清适用准则与实际采用情况，再按已披露的费用分项核对存货和薪酬。排查反向保理对 CFO 的影响，M-Score / F-Score 只用于定位异常。 |
| 公司负债较高、账面现金存疑或股价大跌后市净率很低，会不会有爆雷/违约风险？ | [balance-sheet-solvency-and-distress-risk](/concepts/company-analysis/balance-sheet-solvency-and-distress-risk) | 核对非受限现金、未来 12–24 个月到期债务与供应链融资安排，避免重复计债。Z-score 和违约距离用于筛查；困境股相对收益须区分市场、时期和分组口径。 |
| 大股东两权分离、高比例质押、频繁关联交易或更换审计师，会不会损害中小股东？ | [corporate-governance-and-agency-risk](/concepts/company-analysis/corporate-governance-and-agency-risk) | 按百分点计算控制权与现金流权之差（Wedge）。卡片中家族控股等情形的筛查示例不能用作通用阈值。结合 `ORECTA`、关联担保、质押条款、薪酬激励、审计师辞任和内控披露核查。 |
| 周期股或资源股当前市盈率很低、股息率很高，是不是便宜？ | [cyclical-earnings-normalization](/concepts/company-analysis/cyclical-earnings-normalization) | 按实际交付时滞和成本分位估计跨周期利润，同步检查再投资、套保敞口与低谷可分配现金。 |
| 高增速公司值不值得给高估值？研发或品牌组织费用高导致账面 ROIC 失真怎么看？ | [growth-reinvestment-and-return-on-capital](/concepts/company-analysis/growth-reinvestment-and-return-on-capital) | 用再投资率与新增资本回报估算经营利润增长；并列会计与调整后 ROIC，说明研发剔重、摊销和税务处理。非研发 SG&A 的 `30%` 是研究假设，需做敏感性分析。另对齐租赁口径。 |
| 公司历史 ROIC 很高，但能持续多久？管理层并购、回购、分红是在创造还是毁灭价值？ | [competitive-advantage-period-and-capital-allocation](/concepts/company-analysis/competitive-advantage-period-and-capital-allocation) | 用行业 5 年 ROIC 相关性推得的年衰减率 $f$ 与 3 年五分位转移矩阵评估 CAP。回购：用 $V < P < E/[r(1-T)]$ 识别高价回购仍增厚 EPS 的情形。并购：计入标的盈利、融资成本及新增股数后重算 EPS；另比较协同现值与溢价判断是否创造价值，用 SVAR 衡量协同落空时的买方风险。 |
| 报表自由现金流很高但总股本扩张、跨市场准则不一，或 AI/扩产期 FCF 转负，怎么估值？ | [free-cash-flow-and-valuation-basis](/concepts/company-analysis/free-cash-flow-and-valuation-basis) | 核对 US GAAP、CAS 或适用期间的 IFRS 利息与租赁本金分类。切换时查比较数是否重述，统一 SBC 费用或稀释口径，再结合 ROIIC 分析。 |
| 市场共识很乐观或股价与基本面改善背离，怎么判断“是否已定价”？ | [price-implied-expectations-analysis](/concepts/company-analysis/price-implied-expectations-analysis) | 固定其余假设，分别改变折现率与持续期反推经营门槛；对照同体量企业的历史分布，区分订单、收入和已定价的预期。 |
| 基本面看懂了，如何决定买不买、买多少、跌了怎么复盘？ | [tactical-trading-execution-decision-map](/queries/tactical-trading-execution-decision-map) · [pre-trade-risk-checklist](/queries/pre-trade-risk-checklist) · [combining-two-investment-frameworks](/queries/combining-two-investment-frameworks) · [losing-position-review-method](/queries/losing-position-review-method) | 明确核心仓与进攻仓防火墙；事前写明证伪证据与退出规则，避免亏损后把基本面理由临时改成长期持仓借口。 |

## 跨卡张力与联动核查

- `[综合]` **盈利质量 vs. 扩张再投资**：高增长期营运资本占用上升会导致短期现金转化偏弱，需结合 [earnings-quality-and-cash-conversion](/concepts/company-analysis/earnings-quality-and-cash-conversion)（核查账龄与期后回款）和 [growth-reinvestment-and-return-on-capital](/concepts/company-analysis/growth-reinvestment-and-return-on-capital)（核查再投资率与边际回报）共同判断，不能一刀切判定为劣质盈利。
- `[综合]` **短期 FCF 承压 vs. 高 ROIC 资本开支**：资本开支周期中报表 FCF 可能转负，需联合 [free-cash-flow-and-valuation-basis](/concepts/company-analysis/free-cash-flow-and-valuation-basis) 与 [growth-reinvestment-and-return-on-capital](/concepts/company-analysis/growth-reinvestment-and-return-on-capital) 检验增量投资的 ROIC/ROIIC 与资金链承受力，不能单看当期 FCF 收益率。
- `[综合]` **周期正常化 vs. 价格隐含预期**：对强周期企业直接套用单期利润做反向 DCF 会系统性失真，应先经 [cyclical-earnings-normalization](/concepts/company-analysis/cyclical-earnings-normalization) 确定跨周期盈利中枢与下行情景，并经 [balance-sheet-solvency-and-distress-risk](/concepts/company-analysis/balance-sheet-solvency-and-distress-risk) 检验低谷情景下的偿债能力，再输入 [price-implied-expectations-analysis](/concepts/company-analysis/price-implied-expectations-analysis) 反推市场定价。
- `[综合]` **市场隐含预测期 vs. 护城河持续期（CAP）**：反向估值给出的预测期不自动等于 CAP。须明确终值中新增资本回报何时降至 WACC、存量资产回报如何衰减，再按 [competitive-advantage-period-and-capital-allocation](/concepts/company-analysis/competitive-advantage-period-and-capital-allocation) 检验市场隐含的是新增投资的超额回报期，还是公司整体赚取超额回报的年限。
- `[综合]` **资本配置 vs. 公司治理代理风险**：高额股票回购或大规模并购在表面上可能增厚 EPS，须联合 [competitive-advantage-period-and-capital-allocation](/concepts/company-analysis/competitive-advantage-period-and-capital-allocation)（检验回购价格是否低于内在价值、并购 SVAR 与协同可验证性）与 [corporate-governance-and-agency-risk](/concepts/company-analysis/corporate-governance-and-agency-risk)（核查是否与高管股权归属窗口、EPS 考核门槛或同步削减研发/资本开支重合）交叉辨别价值创造与短期主义博弈。
- `[综合]` **基本面研究 vs. 交易纪律**：基本面深度研究容易诱发确认偏误与回本效应；事前在 [price-implied-expectations-analysis](/concepts/company-analysis/price-implied-expectations-analysis) 中写明可核查的反向假设与验证时间点，事后用 [losing-position-review-method](/queries/losing-position-review-method) 区分正常波动与逻辑证伪。

## AI Agent 使用方式

- `[推论]` 当用户询问某家公司“贵不贵”“财报有没有问题”“能不能买”时，先按本页“按具体问题快速路由”检索 1–2 张最相关的方法卡，再要求以公司原始财报和披露数据逐项作答。
- `[推论]` 若原始披露缺少关键附注（如维护性资本开支拆分、分部利润、账龄明细或债务到期结构），应明确保留“未知”与缺口清单，不编造默认比例或补全假设。
- 若两条研究线都在分析同一家公司，按 [dual-track-investment-research-charter](/concepts/dual-track-investment-research-charter) 区分自然重合、同题首判和定向反证；先保留各自当时的判断，再核对分歧。
- `[推论]` 本页仅沉淀研究与路由方法，不构成任何具体标的的投资建议，也不自动触发任何交易或组合变更。

## Relations

- depends_on: [earnings-quality-and-cash-conversion](/concepts/company-analysis/earnings-quality-and-cash-conversion), [balance-sheet-solvency-and-distress-risk](/concepts/company-analysis/balance-sheet-solvency-and-distress-risk), [corporate-governance-and-agency-risk](/concepts/company-analysis/corporate-governance-and-agency-risk), [cyclical-earnings-normalization](/concepts/company-analysis/cyclical-earnings-normalization), [growth-reinvestment-and-return-on-capital](/concepts/company-analysis/growth-reinvestment-and-return-on-capital), [competitive-advantage-period-and-capital-allocation](/concepts/company-analysis/competitive-advantage-period-and-capital-allocation), [free-cash-flow-and-valuation-basis](/concepts/company-analysis/free-cash-flow-and-valuation-basis), [price-implied-expectations-analysis](/concepts/company-analysis/price-implied-expectations-analysis)
- related: [ordinary-investor-investment-system](/concepts/ordinary-investor-investment-system), [investment-risk-control-framework](/concepts/investment-risk-control-framework), [tactical-trading-execution-decision-map](/queries/tactical-trading-execution-decision-map), [pre-trade-risk-checklist](/queries/pre-trade-risk-checklist), [when-not-to-trade](/queries/when-not-to-trade), [losing-position-review-method](/queries/losing-position-review-method), [combining-two-investment-frameworks](/queries/combining-two-investment-frameworks), [dual-track-investment-research-charter](/concepts/dual-track-investment-research-charter)

