---
title: 竞争优势持续期与资本配置
created: 2026-11-19
updated: 2026-12-26
type: concept
tags:
  - investment
  - research
sources:
  - https://www.morganstanley.com/im/publication/insights/articles/article_measuringthemoat.pdf
  - https://www.morganstanley.com/content/dam/im/assets/publication/thought-leadership/consilient-observer/article_theneglectedvaluedriver_ltr.pdf
  - https://www.morganstanley.com/im/publication/insights/articles/article_capitalallocation.pdf
  - https://www.morganstanley.com/im/publication/insights/articles/article_roicandtheinvestmentprocess.pdf
  - https://www.morganstanley.com/im/publication/insights/articles/article_costofcapitalandcapitalallocation.pdf
  - https://www.realclearmarkets.com/blog/MauboussinOnStrategyShareRepurchaseFromAllAngles_MIPX014745.pdf
  - https://www.expectationsinvesting.com/online-tutorial-9
  - https://www.sec.gov/files/negative-net-equity-issuance-dec-2020.pdf
  - https://assets.kpmg.com/content/dam/kpmgsites/xx/pdf/2025/08/ma-dance.pdf.coredownload.inline.pdf
  - https://kpmg.com/us/en/board-leadership/articles/2026/oversight-capital-allocation-in-changing-investment-landscape.html
status: stable
description: 公司分析方法卡：结合 Mauboussin 分行业 ROIC 衰减率与转移矩阵、股票回购黄金法则与 EPS 增厚陷阱、并购 SVAR
  风险公式及资本配置实证基准率，评估超额回报持续期（CAP）与管理层资金配置质量。
aliases:
  - 竞争优势持续期
  - 护城河与资本配置
  - cap-and-capital-allocation
volatility: low
review_by: 2027-12-02
verified_at: 2026-12-02
---

# 竞争优势持续期与资本配置

## Summary

关键词：护城河、竞争优势持续期、CAP、MICAP、ROIC 衰减、ROIC 转移矩阵、进入壁垒、五力模型、资本配置、并购、SVAR、股票回购、EPS 增厚陷阱、分红、零基资本配置、战略包。

高 ROIC 本身不足以决定长期复利上限。本卡回答两个衔接 [growth-reinvestment-and-return-on-capital](/concepts/company-analysis/growth-reinvestment-and-return-on-capital) 与 [price-implied-expectations-analysis](/concepts/company-analysis/price-implied-expectations-analysis) 的核心问题：**公司赚取高于资本成本的超额回报（ROIC − WACC）能维持多久、以何种速度向均值衰减？管理层把现金流配置到内生投资、并购、回购与分红时，是在创造还是稀释每股内在价值？**

方法卡是分析线索，不是任何具体公司的事实；竞争格局与资本配置判断仍须回到公司披露、行业数据与可追溯证据。

章节路由：`来源与核对范围` · `适用条件` · `所需证据` · `怎么分析` · `常见误判` · `结论如何验证` · `Relations`

## 来源与核对范围

- Michael J. Mauboussin & Dan Callahan，《[Measuring the Moat: Assessing the Magnitude and Sustainability of Value Creation](https://www.morganstanley.com/im/publication/insights/articles/article_measuringthemoat.pdf)》（Morgan Stanley Counterpoint Global，2024-10-15）与《[ROIC and the Investment Process](https://www.morganstanley.com/im/publication/insights/articles/article_roicandtheinvestmentprocess.pdf)》（2023-06-06）。2026-12-02 核对 1963–2023 年行业内与行业间 ROIC 离散度对比、1990–2022 年 Russell 3000 非金融/地产 3 年期 ROIC 五分位转移矩阵与年化 TSR 对应表。
- Michael J. Mauboussin & Dan Callahan，《[Competitive Advantage Period: The Neglected Value Driver](https://www.morganstanley.com/content/dam/im/assets/publication/thought-leadership/consilient-observer/article_theneglectedvaluedriver_ltr.pdf)》（Morgan Stanley Counterpoint Global，2026-04-14）。2026-12-02 核对 1970–2024 年美国非金融上市公司无形资产调整后 ROIC 分布、9 大板块 1 年/5 年 ROIC 相关系数与隐含年衰减率 $f$、简化自 David Holland 的终值衰减公式、差异化 vs 成本领先对长期高 ROIC 的贡献及 1926–2025 年上市公司存活寿命基准率。
- Michael J. Mauboussin & Dan Callahan，《[Capital Allocation](https://www.morganstanley.com/im/publication/insights/articles/article_capitalallocation.pdf)》（2025-11-05）、《[Cost of Capital and Capital Allocation](https://www.morganstanley.com/im/publication/insights/articles/article_costofcapitalandcapitalallocation.pdf)》（2024-02-28）、《[Share Repurchase from All Angles](https://www.realclearmarkets.com/blog/MauboussinOnStrategyShareRepurchaseFromAllAngles_MIPX014745.pdf)》（2012-06-11）、[Expectations Investing Tutorial No. 9](https://www.expectationsinvesting.com/online-tutorial-9)（Rappaport & Sirower 并购 SVAR 公式）、[KPMG《The M&A Dance》](https://assets.kpmg.com/content/dam/kpmgsites/xx/pdf/2025/08/ma-dance.pdf.coredownload.inline.pdf)（2025-08，第 15 页列出 682 笔交易的筛选条件）及 [KPMG Board Leadership Center 2026 访谈](https://kpmg.com/us/en/board-leadership/articles/2026/oversight-capital-allocation-in-changing-investment-landscape.html)。2026-12-02 核对回购黄金法则、EPS 增厚条件、SVAR 现金与换股公式及并购样本。

标为“本页推论”的内容是应用建议，原文没有。

## 适用条件

- 公司已通过基本盈利质量、偿债生存能力与公司治理核查（见 [earnings-quality-and-cash-conversion](/concepts/company-analysis/earnings-quality-and-cash-conversion)、[balance-sheet-solvency-and-distress-risk](/concepts/company-analysis/balance-sheet-solvency-and-distress-risk) 与 [corporate-governance-and-agency-risk](/concepts/company-analysis/corporate-governance-and-agency-risk)），需要评估其长期复利能力与终值合理性。
- 成长期与成熟期企业适合分析市场隐含 CAP。[Mauboussin & Callahan（2026）图 14、第 35–36 页](https://www.morganstanley.com/content/dam/im/assets/publication/thought-leadership/consilient-observer/article_theneglectedvaluedriver_ltr.pdf) 中这两阶段合计占 1971–2024 年样本的 `68.2%`。作者另给出 `5–20` 年的常见隐含 CAP 范围，不能将其当作前述样本的统计区间。导入期与衰退期企业还需评估存续、扩张或退出选择权。

## 所需证据

多期 ROIC（含无形资产调整口径）与 WACC 估计、分部毛利率与市场份额变化、行业集中度与新进入者动态；近 3–5 年资本用途明细（内生资本开支、研发、并购对价与溢价、商誉、净回购、分红、债务增减）；管理层薪酬激励指标（衔接 [corporate-governance-and-agency-risk](/concepts/company-analysis/corporate-governance-and-agency-risk)）。

## 怎么分析

### 1. 可持续价值创造的两个维度与分行业 ROIC 衰减基准

《Measuring the Moat》与《Competitive Advantage Period》将可持续价值创造拆成两个不可互相替代的维度：
- **幅度。** 结合 ROIC 高于 WACC 的利差和可投资规模评估（见 [growth-reinvestment-and-return-on-capital](/concepts/company-analysis/growth-reinvestment-and-return-on-capital)）。[2026 年报告图 9–11](https://www.morganstanley.com/content/dam/im/assets/publication/thought-leadership/consilient-observer/article_theneglectedvaluedriver_ltr.pdf) 覆盖 1970–2024 年美国非金融上市公司，销售额至少为 2.5 亿美元（按 2024 年币值计）。调整内部无形资产后，年度汇总 ROIC 的平均值为 9.2%，平均利差为 +1.9 个百分点，传统口径的平均利差为 −0.8 个百分点。
- **持续性。** 同一板块的公司也会分化。报告第 23 页中，ROIC 连续十年处于前五分之一的 2,790 次观测可重复包含同一公司。其 NOPAT 利润率和投入资本周转率的中位数分别为全样本中位数的 2.8 倍和 1.4 倍。较高利润率值得追查，定价权还要用价格、销量与成本验证。

**从历史相关性到终值假设。** 报告图 10–11 将 ROIC 按第 2 和第 98 百分位缩尾后估计相关性。按五年相关系数 $\rho_5$ 推算年持久性 $p \approx \rho_5^{1/5}$，再取 $f=1-p$。历史 ROIC 向均值回归的速度只供校准。将它用于新增投资回报向资本成本收敛的估值模型，还需判断目标公司的竞争条件。

下式按报告第 32–34 页计算预测期末的终值。NOPAT 取终值期第一年的税后经营利润，$r$ 为增量投入资本回报率（ROIIC），$k$ 为 WACC，$g$ 为长期增长率。使用正的 $r$ 和 $k$，并保持 $k>g$。当 $r=k$ 时，额外增长的净现值为零，衰减率不再影响终值。

$$\text{Terminal Value} = \left(\frac{\text{NOPAT} \times (1 - g/r)}{k - g} - \frac{\text{NOPAT}}{k}\right) \frac{(1 - f)(k - g)}{1 + k - (1 - f)(1 + g)} + \frac{\text{NOPAT}}{k}$$

| 板块（1970–2024 美股非金融） | 5 年相关性 $\rho_5$ | 隐含年持久性 $p$ | 隐含年衰减率 $f$ | 总计 ROIC (%) | 中位数 ROIC (%) | 衰减含义 |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| Consumer Staples（必需消费） | 0.59 | 0.90 | 0.10 | 12.7 | 10.1 | 样本中衰减最慢 |
| Health Care（医疗保健） | 0.37 | 0.82 | 0.18 | 14.6 | 10.5 | 中速衰减 |
| Consumer Discretionary（可选消费） | 0.37 | 0.82 | 0.18 | 8.5 | 9.0 | 中速衰减 |
| Information Technology（信息技术） | 0.33 | 0.80 | 0.20 | 19.0 | 10.8 | 汇总值高于中位数 |
| Materials / Industrials（原材料/工业） | 0.31 | 0.79 | 0.21 | 8.2 / 8.4 | 8.4 / 9.3 | 接近 9 板块均值（$f=0.21$） |
| Communication Services（通信服务） | 0.28 | 0.78 | 0.22 | 8.5 | 6.8 | 较快衰减 |
| Energy / Utilities（能源/公用事业） | 0.18 / 0.16 | 0.71 / 0.70 | 0.29 / 0.30 | 8.3 / 5.6 | 7.1 / 6.0 | 样本中衰减最快的两个板块 |

报告尾注 130 把模型中的 $p=0.90$、$0.70$ 分别换算为约 7.5、2.2 年的额外正利差。这些是给定模型下的等值年限。图 6 的美国样本（1926–2025 年）另统计上市时长，均值为 11.7 年，中位数为 6.8 年。并购也会导致退市，不能据此判定竞争优势何时消失。

### 2. ROIC 转移矩阵与市场隐含 CAP 对齐

[《ROIC and the Investment Process》图 9–10](https://www.morganstanley.com/im/publication/insights/articles/article_roicandtheinvestmentprocess.pdf) 按 1990–2022 年 Russell 3000 样本（剔除金融和地产）比较三年期初、期末的 ROIC 五分位。期初 Q5 中，`48%` 留在 Q5，`15%` 降到 Q1，两组年化股东总回报（TSR）分别为 `20%` 和 `−11%`。期初 Q1 中，`12%` 升到 Q5，该组年化 TSR 为 `33%`。这些回报按期末结果分组，期初无法直接识别，表中也未扣除基准回报。

本页推论：按 [price-implied-expectations-analysis](/concepts/company-analysis/price-implied-expectations-analysis) 设定基准情景、折现率与衰减率 $f$，再反推使模型每股价值等于市价的超额回报持续年限（MICAP）。改变年限时须同步重算增长、再投资与终值，不可将三者锁死；同时须区分求得的是“新增投资超额回报期”还是“存量资产整体 ROIC 高于 WACC 的年限”。

### 3. 管理层资本配置：回购黄金法则、并购 SVAR 与五类去向

《Capital Allocation》（2025）提出评估资本配置能力的四个抓手：**审视历史配置行为、测算投入资本回报（ROIC/ROIIC）、核查管理层激励机制、对照资本配置五项原则**（含“零基资本配置”与资助相互协同的“战略包 / strategy bundles”）。

#### 3.1 股票回购黄金法则与 EPS 增厚陷阱
- **回购黄金法则**：公司应当**仅在股价 $P$ 低于保守内在价值 $V$，且没有更高回报的内生投资机会时**回购股票（Mauboussin, 2012/2025）。用闲置现金回购且不影响经营时，经营资产价值不变，但剩余股权总价值减少已支付的现金。若回购前有 $N$ 股、每股内在价值为 $V$，以单价 $P$ 回购 $n$ 股后，留守股东的每股价值为 $(NV-nP)/(N-n)$：只有 $P < V$ 才增值；$P > V$ 时价值转移给卖出股东。
- **EPS 增厚的条件（本页推导）。** 设回购前每股盈利为 $E$，期初以单价 $P>0$ 一次回购 $0<n<N$ 股，每元回购资金的全年税后成本为 $c$（放弃的利息收入或新增借款成本）。若其他损益与股数不变，简化后的每股盈利满足

$$\frac{NE-nPc}{N-n}>E \quad\Longleftrightarrow\quad \frac{E}{P}>c$$

沿用上面的闲置现金假设，若 $c>0$ 且 $V<P<E/c$，EPS 会增加，继续持有者的每股内在价值却会下降。实际分批回购还要核对加权平均股数、融资时点和股权激励（SBC）新增股数。

核查薪酬动机时，先读考核条款。[美国 SEC 工作人员报告表 2 及注 103–104](https://www.sec.gov/files/negative-net-equity-issuance-dec-2020.pdf) 审阅了 2018–2019 年回购总额最高的 50 家公司，其中 24 家采用 EPS 目标，15 家披露了如何考虑回购影响。未披露不等于未考虑。具体核查见 [corporate-governance-and-agency-risk](/concepts/company-analysis/corporate-governance-and-agency-risk)。

#### 3.2 并购股东风险价值（SVAR）与实证基准率
[Expectations Investing 教程 9](https://www.expectationsinvesting.com/online-tutorial-9) 以协同效应现值减支付溢价评估买方得失。股东风险价值（SVAR）测算在交割时股价未反映协同的假设下，买方原股东有多少比例的市值面临损失。设收购全部股权，公告前买卖双方市值分别为 $B$ 和 $S$，按公告前价格计算的收购溢价为 $A>0$。

- 全现金或完全锁定对价的固定价值换股，买方承担公告至交割期间的价格风险，$\mathrm{SVAR}=A/B$。
- 固定股数换股，双方共同承担股价波动。在相同溢价下，买方原股东持股比例为 $B/(B+S+A)$，故 $\mathrm{SVAR}=A/(B+S+A)$。混合支付或设有价格上下限时须按实际条款重算。

**公告反应和交割后表现要分开。** [Mauboussin & Callahan（2025）图 21](https://www.morganstanley.com/im/publication/insights/articles/article_capitalallocation.pdf) 引述 Sirower 与 Weirens 对 1995–2018 年 1,267 笔上市公司并购的研究。公告前五日至后五日，约 60% 的买方跑输行业。这个比例不能当成交割后整合失败率。

[KPMG（2025）第 5、7、15 页](https://assets.kpmg.com/content/dam/kpmgsites/xx/pdf/2025/08/ma-dance.pdf.coredownload.inline.pdf) 从 2012–2022 年公告中筛出 682 笔交易，筛选条件包括金额至少 1 亿美元且超过买方市值的 15%。第 5、7 页图注均限定为 590 笔 2013–2022 年交割的交易，要求买方在交割前后各两年及 2025-01-20 仍上市。第 7 页按行业调整的买方累计 TSR 从交割至两年后的变化在全股票组为 −14.3 个百分点，全现金组为 −2.5 个百分点。第 5 页平均值与第 7 页全体交易栏的同期变化分别为 −7.4 和 −5.9 个百分点，两页未说明如何勾稽。组间差异不能证明管理层认为自身股票高估或缺乏协同信心。

#### 3.3 五类资金去向核查清单（本页推论）

| 资金去向 | 创造价值的典型条件 | 常见价值毁灭信号 |
| :--- | :--- | :--- |
| **内生再投资（Capex / R&D）** | 增量投入资本回报（ROIIC）高于资本成本，且强化既有壁垒 | 在低回报或产能过剩领域盲目扩产；研发长期无转化 |
| **并购（M&A）** | SVAR 敞口可控、可验证协同现值大于支付溢价，且整合记录良好 | 高溢价却无可检验的协同依据、以“EPS 增厚”掩盖低 ROIC、商誉堆高伴随减值 |
| **股票回购** | $P < V$ 且保留必要再投资与偿债缓冲；扣除 SBC 后净股本持续下降 | 落入 EPS 增厚陷阱（$P > V$ 高价回购）、削减 R&D 凑回购或仅掩盖 SBC 稀释（见 [free-cash-flow-and-valuation-basis](/concepts/company-analysis/free-cash-flow-and-valuation-basis)） |
| **现金分红** | 缺乏高于资本成本的再投资机会，分红匹配可持续自由现金流 | 靠新增举债或削减必要资本开支维持不可持续的高派息 |
| **偿债或保留现金** | 降低财务脆弱性或在周期底部保留逆周期并购/扩产选择权 | 长期囤积低收益超额现金且缺乏资本回报纪律 |

## 常见误判

- 把“过去高 ROIC（Q5）”直接等同于“未来长 CAP”，忽略 3 年内有 `15%` 的 Q5 公司跌至 Q1 的实证衰减风险。
- 在估值终值中为普通行业公司假设过长的高回报期，未对照由行业 5 年 ROIC 相关性推得的年衰减率 $f$ 与企业存活基准率。
- 把“回购增厚 EPS”或“并购增厚 EPS”当作价值创造证明，落入会计比率与经济价值（$P < V$、$\text{PV(Synergies)} > \text{Premium}$）的错位陷阱。
- 只看管理层口头战略，不核对过去 3–5 年真实资金流向与高管薪酬考核指标是否挂钩 ROIC（本页推论）。

## 结论如何验证

事前记录护城河来源（差异化 vs 成本领先）、对照行业基准设定的 ROIC 衰减率 $f$、重大并购的 SVAR 测算、回购价格与 SBC 净稀释及核心证伪信号。之后结合新财报核对毛利率与 $\text{ROIC}-\text{WACC}$ 利差变化、并购整合与商誉减值情况；若壁垒或资本配置纪律证伪，须同步下修 [price-implied-expectations-analysis](/concepts/company-analysis/price-implied-expectations-analysis) 中的预期假设。

## Relations

- depends_on: [growth-reinvestment-and-return-on-capital](/concepts/company-analysis/growth-reinvestment-and-return-on-capital), [balance-sheet-solvency-and-distress-risk](/concepts/company-analysis/balance-sheet-solvency-and-distress-risk)
- related: [company-analysis-decision-map](/queries/company-analysis-decision-map), [corporate-governance-and-agency-risk](/concepts/company-analysis/corporate-governance-and-agency-risk), [free-cash-flow-and-valuation-basis](/concepts/company-analysis/free-cash-flow-and-valuation-basis), [price-implied-expectations-analysis](/concepts/company-analysis/price-implied-expectations-analysis), [earnings-quality-and-cash-conversion](/concepts/company-analysis/earnings-quality-and-cash-conversion)

