---
title: Investment Risk Control Framework
created: 2026-04-17
updated: 2026-12-03
type: concept
tags:
  - investment
  - governance
  - risk-control
sources:
  - concepts/leontraveller-trading-and-investment-system.md
  - concepts/ordinary-investor-investment-system.md
  - queries/tactical-trading-execution-decision-map.md
  - queries/pre-trade-risk-checklist.md
  - docs:https://vantharpinstitute.com/tools/position-sizing-calculator/
  - https://gwern.net/doc/statistics/decision/2006-thorp.pdf
  - https://econpapers.repec.org/RePEc:bla:mathfi:v:3:y:1993:i:3:p:241-276
  - docs:https://investor.vanguard.com/investor-resources-education/portfolio-management/rebalancing-your-portfolio
  - https://buildingarks.files.wordpress.com/2014/06/dynamics-of-leveraged-etfs-bgi-2009.pdf
  - https://doi.org/10.1111/j.1540-6261.1952.tb01525.x
  - https://www.nobelprize.org/uploads/2018/06/markowitz-lecture.pdf
  - http://solnik.people.ust.hk/Articles/A6-JoFLongin.pdf
  - https://amoreira2.github.io/alan-moreira.github.io/VolPortfolios_published.pdf
  - https://www.stat.berkeley.edu/~aldous/157/Papers/Good_Bad_Kelly.pdf
  - https://arxiv.org/pdf/1110.6289
  - https://ideas.repec.org/a/bla/mathfi/v19y2009i3p379-401.html
  - https://arxiv.org/pdf/2407.21148
  - https://ideas.repec.org/a/bla/jfinan/v79y2024i2p1405-1455.html
  - https://academic.oup.com/rof/article/28/6/1953/7749880
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC10289463/
  - https://www.researchgate.net/publication/366086109_Price_Limit_Change_and_Magnet_Effect_the_role_of_investor_attention
  - https://www.econbiz.de/Record/the-overnight-return-puzzle-and-the-t-1-trading-rule-in-chinese-stock-markets-qiao-kenan/10012866848
  - https://www.mdpi.com/1911-8074/15/11/534
  - https://www.ecassets.com/learn/gap-risk
status: stable
description: 汇总可参数化的长期配置、主动交易、总名义敞口与同驱动簇风险上限门禁、回撤恢复双曲方程、杠杆 ETF 二次方方差损耗边界与行为纪律运行规则。
aliases:
  - investment-operating-rules
  - personal-investment-operating-rules
  - 投资风险控制框架
  - 核心进攻双层风控规则
volatility: low
---

# Investment Risk Control Framework

## Summary
这一页把 [leontraveller-trading-and-investment-system](/concepts/leontraveller-trading-and-investment-system) 的交易纪律，与 [ordinary-investor-investment-system](/concepts/ordinary-investor-investment-system) 的长期系统观，压缩成可跨账户参数化的风险控制框架。它不保存真实账户、持仓或交易记录。

核心原则：**先保本金再争收益，先做配置再做进攻，先定规则再做判断。** 本页仅供教育与流程设计，不构成投资建议，所有参数须由采用者按法规、期限与风险承受力自行设定验证。

章节路由：`账户分层与不可破铁律（Account Structure & Non-Negotiables）` · `入场四问与退出契约（Entry, Exit & Thesis Stop）` · `风控优先级与强类型参数契约表（Single Source of Truth）` · `分散化、极端左尾相关性与波动率管理边界` · `分数凯利估计误差、回撤现金锁与微观结构滑点边界` · `行为防守与周度复盘清单（Behavioral & Weekly Review）` · `Relations`

## 账户分层与不可破铁律（Account Structure & Non-Negotiables）

- **双层隔离**：**核心仓**以 ETF / 大类资产配置承担长期复利、控制大回撤与费用换手，按既定配置与再平衡执行；**进攻仓**仅用小比例隔离资金捕捉趋势或个股 alpha（少做、只做看懂的强势延续结构、胜率与盈亏比至少占一头、亏小拿住），从资金、心理与规则上彻底拆开（分层裁决见 [combining-two-investment-frameworks](/queries/combining-two-investment-frameworks)）。
- **五条默认红线**：（1）不借钱做高波动投机；（2）不碰看不懂收益来源的产品（如 2x/3x 杠杆 ETF、伪分红衍生品、复杂多腿期权、侵蚀 NAV 的高分红或低流动性复杂条款品种）；（3）不拿情绪补仓冒充计划，核心仓制度化再平衡严禁临时篡改目标权重包装摊平；（4）无预设风险预算、仓位与退出条件不开仓；（5）不把主账户变高波动试验田。

## 入场四问与退出契约（Entry, Exit & Thesis Stop）

- **下单前必答四问**（任一答不出即不买）：（1）归属长期核心配置还是主动进攻交易？（2）依据客观趋势/系统还是情绪想象？（3）预设退出条件是什么（核心仓看再平衡或逻辑失效；进攻仓锁死价格止损、时间止损与结构破坏，盈利后上移止损禁让浮盈变亏损）？（4）若触发止损是否影响后续继续执行系统？
- **`[推论]` 基本面个股的账户归属契约**（尽调顺序见 [company-analysis-decision-map](/queries/company-analysis-decision-map)）：划入**进攻仓**时基本面仅作筛选器，须无条件服从 `1R` 与价格/时间止损，严禁跌破止损后借“估值低、现金流好”就地变长线死扛；事前获准划入**核心仓**时受单票集中度约束，买入前须书面记录可证伪假设（如 ROIC 超 WACC 壁垒、FCF 转化率）并设**基本面失效退出（Thesis Stop）**——若财报证伪护城河或盈利质量假设，按配置失效退出，注意区分正常周期回落与永久价值受损。年报前审计师主动辞任、披露公司层面内控重大缺陷或疑似强平式减持，是立即复核的信号，不是自动退出条件。按 [corporate-governance-and-agency-risk](/concepts/company-analysis/corporate-governance-and-agency-risk) 核查公告与审计意见；若证据确认已触及事前写明的治理底线（如控股股东违规占用上市公司资金），则执行退出。

### 杠杆 ETF 的路径依赖与二次方方差损耗（Cheng & Madhavan, 2009）

Cheng & Madhavan（2009，[*The Dynamics of Leveraged and Inverse ETFs*](https://buildingarks.files.wordpress.com/2014/06/dynamics-of-leveraged-etfs-bgi-2009.pdf)）指出每日重置产品净值 $A_N/A_0=\prod_{d=1}^N(1+kr_d)$ 具强路径依赖。连续重平衡近似下（$dS_t/S_t=\mu\,dt+\sigma\,dW_t$，忽略费率融资与跟踪误差）：
$$A_t = A_0 \left(\frac{S_t}{S_0}\right)^k \exp\!\left(-\frac{1}{2}k(k-1)\sigma^2 t\right), \qquad \frac{1}{t}\mathbb{E}\!\left[\ln\!\left(\frac{A_t}{A_0}\right)\right] = k\mu - \frac{1}{2}k^2\sigma^2$$

`[推论]` 两类方差项参照不同、不可叠加计损：（1）期望对数增长率方差拖累为 $-\frac{1}{2}k^2\sigma^2$（$2\times / 3\times$ 分别为 $1\times$ 的 4 倍与 9 倍）；（2）相对底层累计收益 $k$ 次幂的路径修正为 $-\frac{1}{2}k(k-1)\sigma^2t$——若一年后 $S_t=S_0$、$\sigma=30\%$，则 $3\times$ 净值 $e^{-0.27}A_0$ 亏损约 `23.7%`（另设 $\mu=0$ 时几何均值 $e^{-0.405}A_0 \approx 0.667A_0$，对应 `-33.3%` 并非“指数回原点”下的损失端点）。强单边趋势虽可抵消拖累，本框架默认不将其作长期被动指数替代品。

## 风控优先级与强类型参数契约表（Single Source of Truth）

风控优先级依次为：**防致命亏损 → 控年度回撤 → 控单笔仓位 → 控连错损伤 → 最后提收益**。设当前净值为正时，回撤 $DD \in [0, 1)$，回本所需后续收益率按双曲方程凸性发散：$G = \frac{DD}{1 - DD}$（回撤 `20% / 50% / 80%` 分别需涨 `25% / 100% / 400%`）。

`[推论]` 下表整合 [Van Tharp 固定比例模型](https://vantharpinstitute.com/tools/position-sizing-calculator/)、[Thorp (2006) 分数凯利边界](https://gwern.net/doc/statistics/decision/2006-thorp.pdf)、[Grossman & Zhou (1993) 回撤约束组合](https://econpapers.repec.org/RePEc:bla:mathfi:v:3:y:1993:i:3:p:241-276) 与 [Vanguard 再平衡框架](https://investor.vanguard.com/investor-resources-education/portfolio-management/rebalancing-your-portfolio)，供 [tactical-trading-execution-decision-map](/queries/tactical-trading-execution-decision-map)、[pre-trade-risk-checklist](/queries/pre-trade-risk-checklist)、[household-fund-layering-model](/concepts/household-fund-layering-model) 与 [position-sizing-method](/queries/position-sizing-method) 统一引用（无仓库默认值）：

| 参数符号 | 账户层与定义域 | 规范定义与核算公式 | 刚性不变量与门禁约束 |
| :--- | :--- | :--- | :--- |
| `T, H, L, D` | 家庭/目标层<br>$T,L,H>0,\;D\in(0,1)$ | 目标额 `T`、期限 `H`、流动性安全垫 `L`、目标池回撤容忍度 `D`（[household-fund-layering-model](/concepts/household-fund-layering-model)） | 配风险资产前先留足 `L` 与近期刚性桶（$H \le 2$ 年）；禁挪目标层补交易亏损 |
| `δ` | 核心仓<br>$\delta \in (0, 1)$ | 大类资产实际权重 $w_i$ 偏离目标 $w_i^*$ 的绝对百分点带宽（如 `0.05` = `±5` 个百分点，而非相对变动 `±5%`） | 检查窗口内 $\lvert w_i - w_i^*\rvert \ge \delta$ 触发调仓（优先用新增现金流/分红）；禁改 $w_i^*$ 包装摊平（[ordinary-investor-investment-system](/concepts/ordinary-investor-investment-system)） |
| `E, r, B` | 进攻仓<br>$E>0,\;r\in(0,1)$ | 隔离进攻仓净值 $E$、单笔风险率 `r`、计划风险上限 $B = E \times r$ | $E$ 禁混入 `L`、目标层或核心仓；$B$ 仅为按计划成交上限，非跳空/滑点亏损保证 |
| `N, d, 1R` | 进攻仓（线性工具）<br>$\ell,q,d>0,\;c\ge 0$ | 单位风险 $d = \lvert P_{\text{entry}} - P_{\text{stop}}\rvert q + c$；上限 $N_{\max} = \ell\lfloor B/(\ell d)\rfloor$，成交 $N \le N_{\max}$，$1R = Nd$ | $N$ 取最小批量 $\ell$ 整数倍（不足一批不开仓），满足 $0 < 1R \le B$ 且分母锁定不变；期权等非线性工具不直接套用（[position-sizing-method](/queries/position-sizing-method)） |
| `R_open` | 进攻仓<br>$R_{\text{open}} \in (0, 1)$ | 合并在途风险率 $\text{OpenRisk} = \frac{1}{E}\sum_k N_k(\lvert P_{\text{curr},k} - P_{\text{stop},k}\rvert q_k + c_{\text{exit},k})$ 上限 | 仅用于有有效保护性止损的线性头寸；$N_k$ 取绝对数量，$c_{\text{exit},k}$ 为单位剩余退出成本。按同币种、同范围当前净值 $E$ 计入新单后须 $\text{OpenRisk} < R_{\text{open}}$；禁拿他仓浮盈抵扣，保本止损仍有回吐在途风险（如成本 100 现价 120 止损 100 仍计 20），上移止损不自动放行加仓。无有效止损、止损触发未成交或工具不适用时不能按零风险放行 |
| `G_max` | 进攻仓/总览<br>$G_{\max} > 0$（现货 $\le 1$） | 总名义敞口率 $\text{GrossExposure} = \frac{1}{E}\sum_k \lvert N_k P_{\text{curr},k} q_k\rvert$ 上限（多空绝对值相加不互抵） | 计入新单后须 $\le G_{\max}$，封堵极窄止损换超额名义仓位的隔夜跳空穿仓风险 |
| `R_cluster` | 进攻仓<br>$0 < R_{\text{cluster}} < R_{\text{open}} < 1$ | 同宏观/行业/主题驱动簇 $C_m$ 合并在途风险上限：$\text{ClusterRisk}(C_m)$ 沿用 OpenRisk 公式，仅对 $k\in C_m$ 求和，分母仍为整个进攻仓净值 $E$ | **多对多归属**：跨多驱动头寸须同时计入每个相关簇且 $\forall m,\; \text{ClusterRisk}(C_m) \le R_{\text{cluster}}$，禁挑单标签绕过集中度门禁 |
| `D_max` | 进攻仓/总览<br>$D_{\max} \in (0, 1)$ | 触发强制降档缩 `r` 或停开新仓的回撤红线（受 $G = DD/(1-DD)$ 约束） | $DD \ge D_{\max}$ 即停开新仓并降档；须重新满足事前定义的回撤与风险门禁后方可恢复 |

- **跨域命名空间消歧**：联动 [lifeos-overview](/concepts/lifeos-overview) 与 [work-and-career-operating-model](/concepts/work-and-career-operating-model) 时，本页 `E`（进攻仓净值）与 `B`（单笔风险额）严格区别于职业域周工时上限 `E` 与现金流缓冲月数 `B`，风险资产持有额记 $E_{\text{risk}} = m(A - F)$，回撤严格区分 `D`、$DD$ 与 `D_max`。

## 分散化、极端左尾相关性与波动率管理边界

- **方差恒等式与三类风险量正交**：Markowitz（[1952，*The Journal of Finance* 7(1): 77–91](https://doi.org/10.1111/j.1540-6261.1952.tb01525.x)，2026-11-14 核对出版书目，原 PDF 返回 403 未逐页读；实际读取 [1990 年诺奖讲座《Foundations of Portfolio Theory》PDF](https://www.nobelprize.org/uploads/2018/06/markowitz-lecture.pdf) 协方差段落，不冒充已读 1952 全文且未据此刷新整页验证日期）给出 $\sigma_p^2 = \sum_i w_i^2\sigma_i^2 + 2\sum_{i<j}w_iw_j\sigma_i\sigma_j\rho_{ij}$。`[推论]` 分散化取决于底层经营/宏观共同驱动而非代码数量；计划止损风险（`r / R_open`）、组合收益标准差（$\sigma_p$）与路径最大回撤（`D_max`）三者定义域正交、严禁混用，压力情景参数未知时显式保留缺口。

- **熊市左尾相关性激增（[Longin & Solnik, 2001 JF PDF](http://solnik.people.ust.hk/Articles/A6-JoFLongin.pdf)，2026-11-15 全文核对）**：用极值理论（GPD + Gumbel 依赖）检验 1959–1996 年美英法德日 456 个月月度收益，强烈拒绝负尾二元正态渐近独立（$u\to\infty$ 相关性趋 `0`）假设：各国与美股极端下跌尾部平均相关性达 **`0.505`** vs 上涨尾部 **`0.124`**（英美常规 `0.519`、正尾 `0.226`、最优负尾 `0.578`、超 `-10%` 负尾 `0.676`；美法超 `-10%` 负尾达 **`0.845`**），证实**熊市下跌趋势本身推高跨市场同步性**——单笔止损缩放替代不了组合级 `G_max`、`R_cluster` 与 `D_max`。

- **时变波动率缩放边界（[Moreira & Muir, 2017 JF PDF](https://amoreira2.github.io/alan-moreira.github.io/VolPortfolios_published.pdf)，2026-11-15 全文核对）**：按上月已实现方差倒数缩放敞口 $f_{t+1}^{\sigma} = \frac{c}{\hat{\sigma}_t^2(f)}f_{t+1}$（因 $\operatorname{cov}(\mu_t/\sigma_t^2, \sigma_t^2) < 0$），在 1926–2015 美股样本产生 `4.86%` 年化 alpha（评估比 `0.34`，夏普升约 `25%`，NBER 衰退期 beta 由 `0.83` 降至 `0.32`，1 标准差方差冲击当期最优敞口缩约 `50%`）。注意原文常数 $c$ 含全样本标准差归一化，且常数缩放本身不改变无约束、未计成本组合的夏普比率；`[推论]` 实时应用须仅凭当期可得数据并另验杠杆与交易成本，核心仓仍执守长期配置再平衡，进攻仓可在高波动期按 [position-sizing-method](/queries/position-sizing-method) Step 6 缩减风险预算（原文未直接检验本框架的止损定仓或回撤熔断规则）。

## 分数凯利估计误差、回撤现金锁与微观结构滑点边界

- **无杠杆方差拖累与分数凯利估计误差收缩（[Thorp, 2006 PDF](https://gwern.net/doc/statistics/decision/2006-thorp.pdf)；[MacLean, Thorp & Ziemba, 2010 PDF](https://www.stat.berkeley.edu/~aldous/157/Papers/Good_Bad_Kelly.pdf)，2026-12-02 核对）**：在连续扩散模型下 $g_\infty(f) = r + f(\mu - r) - \frac{1}{2}\sigma^2 f^2$，最优仓位 $f^* = (\mu - r)/\sigma^2$。令 $f = 1$ 即得**无杠杆组合方差拖累** $g \approx \mu - \frac{1}{2}\sigma^2$——在算术期望收益不变时，降低波动可提高对数增速。对分数凯利 $f = c f^*$：**半凯利（$c = 0.5$）保留 `75%` 最优超额对数增速、削减 `75%` 方差**（零利率下腰斩概率由全凯利的 `50%` 降至 `12.5%`）；过度下注至 $c = 2.0$ 会使超额对数增速归零，$c > 2.0$ 时对数增速低于无风险利率；这不等于财富会在有限时间内归零。更重要的是，组合优化中均值估计误差带来的确定性等价损失相对方差与协方差误差高达约 **`20:2:1`**（若真实超额漂移仅为估计值的一半且方差估计准确，按估计的全凯利仓位下注会使超额对数增速归零），因此实务上不得按点估计执行全凯利。

- **回撤约束缓冲垫与 CPPI 跳空现金锁（[Grossman & Zhou, 1993](https://econpapers.repec.org/RePEc:bla:mathfi:v:3:y:1993:i:3:p:241-276)；[Cherny & Obłój, 2013 PDF](https://arxiv.org/pdf/1110.6289)；[Cont & Tankov, 2009](https://ideas.repec.org/a/bla/mathfi/v19y2009i3p379-401.html)；[Colaneri 等, 2024 PDF](https://arxiv.org/pdf/2407.21148)，2026-12-02 核对）**：Grossman & Zhou 证明连续时间下最大回撤约束（$W_t \ge \alpha M_t$）的最优风险敞口与超额缓冲垫 $W_t - \alpha M_t$ 成正比。但该连续解在离散调仓与价格跳空下失效：在 CPPI 规则 $E_t = m(V_t - F_t)^+$ 中，一旦单次向下跳空幅度 $d > 1/m$，净值即直接穿破底线 $F_t$，触发**现金锁（Cash-Lock / Monetization）**——组合被永久锁定在无风险资产中，彻底错失后续牛市反弹（如 2008 崩盘后错失 2009–2013 修复）。`[推论]` 进攻仓执行 `D_max` 熔断后，须事前约定复工验证条件（见 [tactical-trading-execution-decision-map](/queries/tactical-trading-execution-decision-map)），而核心仓不应机械套用高乘数 CPPI 底线。

- **涨跌停流动性锁死与 T+1 隔夜跳空对 `1R` 止损的冲击（2026-12-02 核对）**：[Chen 等 (2024, *JF*)](https://ideas.repec.org/a/bla/jfinan/v79y2024i2p1405-1455.html) 与 [Bongaerts 等 (2024, *RoF*)](https://academic.oup.com/rof/article/28/6/1953/7749880) 证明下跌价格限制/熔断会放大条件波动率与负偏态，并在关键价格边界附近推高向下不连续跳空概率。在中国 A 股微观结构下，[Bao Qi (2023, *PLOS ONE*)](https://pmc.ncbi.nlm.nih.gov/articles/PMC10289463/) 对比创业板 `10% → 20%` 改革发现，`10%` 跌停当日成交量萎缩至常态的 **`0.693` 倍**（流动性锁死致保护性止损无法成交），且次日平均异常续跌 **`-3.37%`**（改革后缩窄至 `-0.68%`）；注意磁吸效应存在口径分歧——日频分布未见显著磁吸（Bao Qi, 2023），而结合投资者关注度的研究报告放宽至 20% 后磁吸效应反而增强（[Zhang 等, 2023](https://www.researchgate.net/publication/366086109_Price_Limit_Change_and_Magnet_Effect_the_role_of_investor_attention)）。同时 [Qiao & Dam (2020)](https://www.econbiz.de/Record/the-overnight-return-puzzle-and-the-t-1-trading-rule-in-chinese-stock-markets-qiao-kenan/10012866848) 与 [An, Huang & Li (2022, *JRFM*)](https://www.mdpi.com/1911-8074/15/11/534) 显示 A 股 T+1 制度存在显著**非对称隔夜负收益**（`97.49%` 个股在日内下跌后次日开盘录得显著负隔夜收益）。`[推论]` `1R` 是按计划止损价和成本计算的亏损基准：提前退出可能亏损不足 `1R`，跳空或滑点也可能使亏损超过 `1R`（[EC Assets, 2026](https://www.ecassets.com/learn/gap-risk)）。`G_max` 限制总名义敞口，`R_cluster` 限制同一驱动簇按止损计算的合并在途风险，两者均不保证成交价格。

## 行为防守与周度复盘清单（Behavioral & Weekly Review）

- **五条行为防线**：不用事后视角神化历史机会；不因“特别像机会”破例放大仓位；不拿“基本面好”为弱势破位股找借口；不因短期赚钱自认系统已证成，也不因短期亏钱连续改规则。
- **每周五项巡检**：（1）是否触碰不可破红线？（2）核心仓偏离是否达重平衡带宽 `δ`？（3）进攻仓亏损是否均在预设 `1R` 内可解释？（4）有无情绪化交易？（5）实时回撤 $DD$ 是否安全低于 `D_max`？

## Relations

- depends_on: [household-fund-layering-model](/concepts/household-fund-layering-model), [ordinary-investor-investment-system](/concepts/ordinary-investor-investment-system), [leontraveller-trading-and-investment-system](/concepts/leontraveller-trading-and-investment-system)
- related: [money-as-tool-and-investment-vs-consumption-framework](/concepts/money-as-tool-and-investment-vs-consumption-framework), [portfolio-construction-and-multi-asset-diversification](/concepts/portfolio-construction-and-multi-asset-diversification), [leontraveller-vs-ordinary-investor-investment-system](/comparisons/leontraveller-vs-ordinary-investor-investment-system), [combining-two-investment-frameworks](/queries/combining-two-investment-frameworks), [company-analysis-decision-map](/queries/company-analysis-decision-map), [corporate-governance-and-agency-risk](/concepts/company-analysis/corporate-governance-and-agency-risk), [tactical-trading-execution-decision-map](/queries/tactical-trading-execution-decision-map), [position-sizing-method](/queries/position-sizing-method), [pre-trade-risk-checklist](/queries/pre-trade-risk-checklist), [lifeos-overview](/concepts/lifeos-overview), [work-and-career-operating-model](/concepts/work-and-career-operating-model)

