---
title: 资产负债表、偿债能力与财务困境风险
created: 2026-11-19
updated: 2026-12-26
type: concept
tags:
  - investment
  - research
  - risk-control
sources:
  - https://pages.stern.nyu.edu/~adamodar/pdfiles/papers/NewDistress.pdf
  - https://pages.stern.nyu.edu/~adamodar/pdfiles/papers/distresspaper.pdf
  - https://pages.stern.nyu.edu/~adamodar/New_Home_Page/valquestions/distresspaper.htm
  - https://doi.org/10.1111/j.1540-6261.1968.tb00843.x
  - https://scispace.com/pdf/predicting-financial-distress-of-companies-revisiting-the-z-53ar9ue50t.pdf
  - https://www.tylergshumway.org/Shumway-ForecastingBankruptcyAccurately-2001.pdf
  - https://www.tylergshumway.org/Bharath-ForecastingDefaultMerton-2008.pdf
  - https://www.nber.org/system/files/working_papers/w12362/w12362.pdf
  - https://campbell.scholars.harvard.edu/sites/g/files/omnuum5881/files/campbell/files/campbellhilscherszilagyi_jf2008.pdf
  - https://www.emerald.com/rbf/article/18/6/590/1393252/The-distress-risk-puzzle-in-China-a-mispricing
  - https://www.ifrs.org/projects/completed-projects/2023/supplier-finance-arrangements/
  - https://www.ifrs.org/content/dam/ifrs/publications/html-standards/english/2026/issued/ias7.html
  - https://fasb.org/projects/recently-completed-projects/disclosure-of-supplier-finance-program-obligations
  - https://www.ifrs.org/content/dam/ifrs/supporting-implementation/agenda-decisions/2020/supply-chain-financing-arrangements-reverse-factoring-december-2020.pdf
status: stable
description: 公司分析方法卡：基于 Damodaran 困境估值截断模型、Altman Z-score、Shumway 动态风险率与
  Bharath–Shumway 朴素违约距离、Campbell 困境风险之谜及反向保理隐性负债核查，检验债务到期墙与永久本金损失风险。
aliases:
  - 偿债能力与困境风险
  - 财务困境风险
  - solvency-and-distress-risk
volatility: low
review_by: 2027-12-02
verified_at: 2026-12-02
---

# 资产负债表、偿债能力与财务困境风险

## Summary

关键词：资产负债表、偿债能力、财务困境、违约风险、利息保障倍数、债务到期墙、流动性、清算价值、困境概率、Altman Z-score、截断风险、永续经营假设、杠杆。

常规 DCF 与市盈率估值默认公司能够持续经营；一旦债务到期与现金流断档叠加，股权价值可能面临不可逆的截断损失。本卡回答两个底线问题：**在行业下行或融资收紧时，公司能不能活过债务到期窗口？如果存在显著财务困境概率，估值该如何显式反映这种截断风险？**

方法卡是风险核查线索，不是自动破产预测器；具体结论仍须回到公司资产负债表、附注债务到期表与信用市场定价。

章节路由：`来源与核对范围` · `适用条件` · `所需证据` · `怎么分析` · `常见误判` · `结论如何验证` · `Relations`

## 来源与核对范围

- Aswath Damodaran，《[Valuing Distressed and Declining Companies](https://pages.stern.nyu.edu/~adamodar/pdfiles/papers/NewDistress.pdf)》（2009-06）、《[The Cost of Distress: Survival, Truncation Risk and Valuation](https://pages.stern.nyu.edu/~adamodar/pdfiles/papers/distresspaper.pdf)》与专题说明页《[Dealing with Distress in Valuation](https://pages.stern.nyu.edu/~adamodar/New_Home_Page/valquestions/distresspaper.htm)》。2026-11-19 核对持续经营估值与困境出售价值加权框架（预期破产成本与困境概率 $\pi_{\text{distress}}$ 的三种估计路径：债券评级累计违约率、Probit 模型、债券市场价格反推）；未逐项复算原文个股算例。
- Edward I. Altman（1968，*The Journal of Finance* 23(4), 589–609，[DOI 10.1111/j.1540-6261.1968.tb00843.x](https://doi.org/10.1111/j.1540-6261.1968.tb00843.x)）与 Edward I. Altman（2000，NYU Stern，《[Predicting Financial Distress of Companies: Revisiting the Z-Score and ZETA Models](https://scispace.com/pdf/predicting-financial-distress-of-companies-revisiting-the-z-53ar9ue50t.pdf)》）。2026-11-19 核对经典公开制造业五因子实用小数口径（$X_1$–$X_4$ 取小数、$X_5$ 取倍数且系数由 `0.99` 圆整为 `1.0`）、1997–1999 年 120 家违约样本的事前 1 期第一类检验准确率（`2.67` 阈值下 `94%`，`1.81` 阈值下 `84%`；论文发表前十年的 Compustat 制造业第二类误报率升至约 `15%–20%`）以及约 2 年（平均约 20 个月）的有效预警窗口；`Z'` 与 `Z''` 变体的分区阈值沿用后续文献常见口径，未逐页复算 2000 年论文全部附表。
- [IASB 供应商融资安排披露修订（IAS 7.44F–44H 及 IFRS 7）](https://www.ifrs.org/projects/completed-projects/2023/supplier-finance-arrangements/)（条文见 [IAS 7 汇编版](https://www.ifrs.org/content/dam/ifrs/publications/html-standards/english/2026/issued/ias7.html)）与 [FASB ASU 2022-04（Subtopic 405-50）](https://fasb.org/projects/recently-completed-projects/disclosure-of-supplier-finance-program-obligations)。2026-11-25 在线核对供应商融资披露项目。两套准则的余额口径与调节表要求分见 [earnings-quality-and-cash-conversion](/concepts/company-analysis/earnings-quality-and-cash-conversion) 第 2.1 节，本页按 [IFRIC 反向保理议程决定，第 2 页](https://www.ifrs.org/content/dam/ifrs/supporting-implementation/agenda-decisions/2020/supply-chain-financing-arrangements-reverse-factoring-december-2020.pdf) 讨论集中付款与融资撤回风险。
- **动态风险率、朴素违约距离与“困境风险之谜”**：2026-12-02 核对 Tyler Shumway（2001，*The Journal of Business*，[全文 PDF](https://www.tylergshumway.org/Shumway-ForecastingBankruptcyAccurately-2001.pdf)）离散时间 Hazard Model、Sreedhar T. Bharath & Tyler Shumway（2008，*The Review of Financial Studies*，[全文 PDF](https://www.tylergshumway.org/Bharath-ForecastingDefaultMerton-2008.pdf)）Naive DD 近似方程，以及 John Y. Campbell、Jens Hilscher & Jan Szilagyi（[NBER 工作稿 12362](https://www.nber.org/system/files/working_papers/w12362/w12362.pdf)）的动态 Logit 模型与困境风险异象（另核对 2026 年中国 A 股研究 [Review of Behavioral Finance 2026](https://www.emerald.com/rbf/article/18/6/590/1393252/The-distress-risk-puzzle-in-China-a-mispricing) 摘要）。下文美国收益数据取自 [2008 年期刊版](https://campbell.scholars.harvard.edu/sites/g/files/omnuum5881/files/campbell/files/campbellhilscherszilagyi_jf2008.pdf) 表 VI。

标为“本页推论”的内容是应用建议，原文没有。

## 适用条件

- 所有非金融企业的基础排雷，尤其是高杠杆、强周期、重资产扩产、持续亏损或频繁并购形成高商誉的公司。
- 银行、保险、券商等金融企业资产负债表结构完全不同，不能套用本卡的常规杠杆比率或 Altman Z-score。

## 所需证据

资产负债表中的货币资金（区分受限资金与自由现金）、短期借款、一年内到期的非流动负债、长期借款、应付债券、租赁负债与或有担保；附注中的债务到期分布表与融资授信余额；多期 EBIT、EBITDA、利息费用与经营现金流；若公司有公开交易债券，核查债券评级与到期收益率利差。

## 怎么分析

### 1. 持续经营估值与困境截断风险分离（Damodaran 框架）

Damodaran 指出，标准 DCF 默认企业持续经营；当企业面临显著失败概率且资产被迫折价清算（distress sale）时，单一持续经营估值会系统性失真。应先按持续经营假设估算价值，再显式纳入累计困境概率 $\pi_{\text{distress}}$ 与困境出售价值（liquidation / distress sale value）：

$$\text{Distress-Adjusted Value} = \text{Going Concern DCF Value} \times (1 - \pi_{\text{distress}}) + \text{Distress Sale Value} \times \pi_{\text{distress}}$$

两种情景须使用同一估值日与价值口径。若预计困境在未来发生，困境分支应包含发生前仍可获得的现金流和发生时的净回收额，两者都折现至估值日；若发生时点差异会显著影响价值，应按期分别加权，不把未来名义回收额直接与当期现值加权。估算普通股价值时，困境出售所得应扣除清算费用和优先于普通股的索取权，普通股回收额最低为零。困境概率须对应所设事件及风险窗口，持续经营分支应以存续为条件，避免重复计入同一失败风险。

Damodaran 给出三种估计 $\pi_{\text{distress}}$ 的路径：
1. **基于信用评级**：用当前债券评级（或基于利息保障倍数映射的合成评级）查找相同期限的累计历史违约率；如分析未来两年的到期压力，不直接代入十年累计值。违约率只是困境出售概率的代理，须另行判断违约后展期、重组或被迫出售的可能性。
2. **基于统计模型**：用财务比率建立 Probit 等违约概率模型。
3. **基于债券市场价格**：给定违约回收率、剩余期限及无风险利率，用债券价格反推与之相容的市场隐含违约概率；流动性折价与风险溢价也会影响结果。

### 2. Altman Z-score 早期筛查与口径边界

对于公开上市的制造业企业，Altman（1968）经典五因子方程为：

$$Z = 1.2 X_1 + 1.4 X_2 + 3.3 X_3 + 0.6 X_4 + 1.0 X_5$$

其中 $X_1 = \text{营运资本}/\text{总资产}$（短期流动性）、$X_2 = \text{留存收益}/\text{总资产}$（历史累积盈利）、$X_3 = \text{EBIT}/\text{总资产}$（资产经营效率）、$X_4 = \text{股权市值}/\text{总负债账面值}$（市场缓冲）、$X_5 = \text{营业收入}/\text{总资产}$（资产周转）。

两个变体均使用账面权益除以总负债作为 $X_4$，并重新估计全部系数。财务比率取小数，$X_5$ 取周转倍数：

$$Z' = 0.717X_1 + 0.847X_2 + 3.107X_3 + 0.420X_4 + 0.998X_5$$

$$Z'' = 6.56X_1 + 3.26X_2 + 6.72X_3 + 1.05X_4$$

按所选方程读取对应分区。Altman 的新兴市场评级模型在四因子分数上另加 3.25，并使用相应的债券评级映射；下表最后一行仅适用于无常数项的方程。

| 变体 | 适用对象 | 困境区（Distress） | 灰色区（Grey） | 安全区（Safe） |
| :--- | :--- | :--- | :--- | :--- |
| **经典 Z** | 公开上市制造业 | `< 1.81` | `1.81 – 2.99` | `> 2.99` |
| **Z'** | 非上市制造业（以账面权益替市值） | `< 1.23` | `1.23 – 2.90` | `> 2.90` |
| **Z''** | 非金融、非制造业（剔除 $X_5$） | `< 1.10` | `1.10 – 2.60` | `> 2.60` |

Z-score 的有效预警窗口主要在破产前约两年内（Altman 2000 指出正确分类样本的平均提前期约 20 个月，超过两年后预测力显著衰减，且论文发表前十年的样本中误报率有所上升）。因此它仅是**早期风险筛查信号**，进入困境区或灰色区意味着必须拆解最薄弱因子并深查现金流与债务结构，而不是机械判定必然破产。

### 2.1 动态风险率模型、朴素违约距离与“困境风险之谜”

- **动态破产风险。** [Shumway（2001）表 2、3、6、7](https://www.tylergshumway.org/Shumway-ForecastingBankruptcyAccurately-2001.pdf) 用多期 Logit 纳入公司各年面临破产风险的观测，避免单期抽样遗漏早期信息。重估 Altman 五变量时，仅 EBIT/总资产和股权市值/总负债显著。在 1984–1992 年样本外检验中，按原 Altman 系数排序，最高风险十分位覆盖 111 起破产中的 `42.3%`，同一变量组改用动态模型后为 `67.6%`。加入市场变量的另一模型使用净利润/总资产、总负债/总资产、相对市值、过去一年超额收益和特质波动率，最高风险十分位覆盖 112 起中的 `75.0%`，前两个十分位合计覆盖 `87.5%`。两表样本和变量不同，不能将覆盖率差全部归给市场信息。
- **朴素违约距离。** [Bharath & Shumway（2008）§§2.3、3](https://www.tylergshumway.org/Bharath-ForecastingDefaultMerton-2008.pdf) 构造了无需迭代的近似指标。用股权市值 $E$、债务近似值 $F = \text{流动负债中的债务} + 0.5\times\text{长期债务}$、股票收益年化波动率 $\sigma_E$、上年股票收益率 $r_{i,t-1}$ 和以年计的期限 $T$，估算资产波动率 $\text{naive }\sigma_V = \frac{E}{E+F}\sigma_E + \frac{F}{E+F}(0.05 + 0.25\sigma_E)$，再计算

$$\text{naive } DD = \frac{\ln[(E+F)/F] + (r_{i,t-1} - 0.5\,\text{naive }\sigma_V^2)T}{\text{naive }\sigma_V\sqrt{T}}$$

[论文表 4](https://www.tylergshumway.org/Bharath-ForecastingDefaultMerton-2008.pdf) 按季度排序，比较各模型最高风险十分位覆盖的实际违约事件占比。朴素模型用 $\pi_{\text{naive}}=N(-\text{naive }DD)$ 排序，$N$ 为标准正态累积分布函数。

| 表 4 样本 | 实际违约数 | 迭代 Merton DD | 朴素 DD | 扩展风险率模型 7 |
|---|---:|---:|---:|---:|
| A，1980–2003 年 | 1,449 | 64.9% | 65.8% | 该期未报告 |
| B，1991–2003 年 | 847 | 69.4% | 70.0% | 75.8% |

分母是对应样本的实际违约数。覆盖率衡量排序能力，不能当作入组企业的违约概率。市场信息滞后会影响估计，对金融企业也须另行验证。

- **困境风险与股票回报。** [Campbell、Hilscher 与 Szilagyi（2008）表 III、VI](https://campbell.scholars.harvard.edu/sites/g/files/omnuum5881/files/campbell/files/campbellhilscherszilagyi_jf2008.pdf) 区分失败预测与收益检验。表 III 的伪 $R^2=0.312$ 对应 1963–2003 年的月度失败模型。表 VI 按未来 12 个月的预测失败概率分组，1981–2003 年美国样本中，风险最高的 1% 组按市值加权后年化平均跑输市场 16.14 个百分点，三因子年化 $\alpha$ 为 $-24.15\%$。[中国 A 股研究摘要](https://www.emerald.com/rbf/article/18/6/590/1393252/The-distress-risk-puzzle-in-China-a-mispricing) 用违约距离或 Z″ 衡量困境风险，在 2005–2025 年逾 4,700 只股票中也观察到负相关，但在低估组及控制错误定价后的回归中关系不显著。两项研究都不足以从单家公司的低市净率推断其回报。

### 3. 下行情景下的偿债与再融资压力检查（本页推论）

- **自由现金 vs. 短期到期债务**：核对“非受限现金 + 可在偿付期限内变现的短期金融资产”是否覆盖未来 12–24 个月到期的全部有息负债（含一年内到期非流动负债及可在期内回售的债券）。静态覆盖率只是初筛。按月从期初可用资金起算，加入压力情景下的经营净现金流与可实际提取的承诺授信，扣除必要资本开支、到期本金及尚未计入现金流的利息，定位首个资金缺口。短期可变现资产与现金等价物去重，未承诺的续贷不作可用资金。
- **周期下行时的利息保障**：对周期股结合 [cyclical-earnings-normalization](/concepts/company-analysis/cyclical-earnings-normalization)，用**周期低谷情景的 EBIT**（而非景气高位利润）计算利息保障倍数（EBIT / 利息费用），再对照贷款契约规定的指标、最低阈值与测试日期，判断是否可能触约。
- **其他偿付义务与资产质量。** 核对租赁负债、商业承兑汇票、担保、明股实债、受限资产、商誉与存货及应收款减值，区分已入账负债与或有义务。
- **供应商融资停止续作。** 按 [earnings-quality-and-cash-conversion](/concepts/company-analysis/earnings-quality-and-cash-conversion) 核清计划余额和付款条件后，分开测算存量与新增采购。存量按合同到期日排入现金流，查同一融资方是否还提供其他授信、是否存在提前到期条款。新增采购若失去延长账期，按供应商可能恢复的付款条件重算现金缺口。若经营现金流已包含该笔结算，勿在偿债时再扣一次。期限不明就列出缺口，不将计划余额一律当作一年内到期的有息借款。

## 常见误判

- 只看静态资产负债率，忽略未来 1–2 年集中的债务到期墙与受限货币资金（本页推论）。
- 在周期景气高点用高位 EBITDA 计算“净债务/EBITDA”，低估下行周期的真实杠杆倍数。
- 把公开制造业的经典 Z-score 阈值（1.81 / 2.99）直接套用到软件、消费服务或金融企业。
- 仅因股价跌去大半、市净率很低就认定具备安全边际，忽略困境出售折价与股权在破产清算中的最后受偿顺位（衔接 [free-cash-flow-and-valuation-basis](/concepts/company-analysis/free-cash-flow-and-valuation-basis)）。

## 结论如何验证

事前记录公司非受限现金、未来 24 个月债务到期规模、下行情景利息保障倍数、适用变体的 Z-score 及公开债券利差（如有）。之后跟踪新财报中的现金变动、再融资利率、信用评级变动与债务展期公告；若流动性缓冲持续收窄且融资渠道受阻，按 [investment-risk-control-framework](/concepts/investment-risk-control-framework) 触发风险降级或退出审查，不以“低估值”为由摊平高违约风险标的。

## Relations

- depends_on: [earnings-quality-and-cash-conversion](/concepts/company-analysis/earnings-quality-and-cash-conversion)
- related: [company-analysis-decision-map](/queries/company-analysis-decision-map), [corporate-governance-and-agency-risk](/concepts/company-analysis/corporate-governance-and-agency-risk), [cyclical-earnings-normalization](/concepts/company-analysis/cyclical-earnings-normalization), [free-cash-flow-and-valuation-basis](/concepts/company-analysis/free-cash-flow-and-valuation-basis), [investment-risk-control-framework](/concepts/investment-risk-control-framework)

