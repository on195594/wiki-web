---
title: Public Info Monitoring Automation Methodology
created: 2026-05-06
updated: 2026-12-02
type: concept
tags:
  - monitoring
  - automation
  - research
  - cron
  - tool
  - agent
  - workflow
sources:
  - concepts/agent-development-lifecycle.md
  - concepts/stateful-agent-environments-and-grounded-verification.md
  - concepts/deterministic-analytics-llm-reasoning-boundary.md
  - https://academic.oup.com/biomet/article-abstract/41/1-2/100/456627
  - https://www.itl.nist.gov/div898/handbook/pmc/section3/pmc323.htm
  - https://dl.acm.org/doi/10.1145/357830.357849
  - https://doi.org/10.1145/319709.319710
  - https://www.andrew.cmu.edu/course/18-330/2026s/reading/Axelsson_1999_The%20base-rate%20fallacy%20and%20its%20implications%20for%20the%20difficulty%20of%20intrusion%20detection.pdf
  - https://snafucatchers.github.io/
  - http://csel.eng.ohio-state.edu/productions/xcta/downloads/automation_surprises.pdf
status: stable
volatility: low
review_by: 2027-10-24
description: 结合最后成功基线投影（LKG）、Page 累积和变点检测（CUSUM）、迟滞去重转换器与 Axelsson
  基率谬误（PPV），总结只读公共信息监控自动化的范围、验证和推广方法。
aliases:
  - public-info-monitoring
  - monitoring-automation-methodology
  - 公开信息只读监控方法论
  - 变点检测与低基率告警降噪
verified_at: 2026-11-02
---

# Public Info Monitoring Automation Methodology

## Summary

本页总结**免登录公开信息只读监控自动化**从信号定义、信息源建模、fixture 驱动采集、LKG 状态演进、变点与低基率告警降噪到健康隔离和知识沉淀的最小可审计流程（价格监控等仅作合成示例，不代表任何站点、通道或 Cron 已部署，真实采用须经目标项目 fixture、测试、回读与权限审批）。

章节路由：`Decision card & 适用边界` · `1–3. 信号契约、信息源建模与 Fixture 先行` · `4–5. 最小分层架构与可审计状态保存` · `6. 变化判断与形式化检测（LKG / 迟滞去重 / CUSUM）` · `7. 低噪通知契约、贝叶斯基率边界与四维验证矩阵` · `8–10. Runtime 包装器、独立健康隔离与知识沉淀` · `网页价格监控示例的关键教训` · `更高风险监控的边界` · `新监控项目启动 checklist` · `Relations`

## Decision card & 适用边界

- **默认路线**：（1）写代码前先锁定经用户批准的可行动信号与不提醒条件；（2）先建模公开源并固化正常/异常 fixture，测试通过后再接实时抓取；（3）严格拆分 `parser / scraper / diff / storage / notify / health / cli` 七层；（4）日常运行由确定性无 LLM Worker 执行，AI Agent 仅承担构建辅助、获批调度投递与复盘沉淀；（5）跑通真实周期与失败回归后再评估推广。
- **适用 vs. 硬禁区（Hard Stops）**：适合公开商品价格/库存、政策/机构公告、竞品定价页、内容更新、金融产品规则公告与本地系统健康；**默认严禁**抓取需登录/Cookie/隐私态或需绕过 CAPTCHA/反爬的目标，严禁高频大规模爬取，严禁自动下单/交易/填表改外部状态，严禁未经单独审批把项目私有业务阈值写入 memory、runtime 或通用 skill。
- **快速导航**：§1–3 信号与 fixture 建模 · §4–5 分层架构与状态 · §6 变化判断与形式化检测 · §7 低噪通知与贝叶斯基率边界 · §8–10 运行时、健康隔离与沉淀 · [Web price monitoring](#网页价格监控示例的关键教训) · [Higher-risk monitoring](#更高风险监控的边界) · [新监控项目启动 checklist](#新监控项目启动-checklist)。

## 1–3. 信号契约、信息源建模与 Fixture 先行

标准闭环：`目标识别 → 信息源建模 → 采集 → 结构化快照 → 状态保存 → 变化判断 → 通知 → 健康检查 → 复盘 → 推广`。

1. **信号定义契约（写采集前必填）**：明确监控对象、公开 URL、采集字段、业务提醒条件（如现价低于上次成功价）、静默记录条件（价格不变或上涨）、运维异常条件（抓取失败/不可观测/健康超期）、低频周期、获批通道及人工处理动作（用户自行决策，系统不自动下单）。
2. **信息源建模（`docs/source-analysis/<source>.md`）**：逐项核查 URL 稳定性、登录/CAPTCHA 风险、字段宿主层（静态 HTML / JS / API / RSS）、拥有该字段的窄 DOM 语义区域、邻近干扰数字、失败返回态与所需 fixture 清单。
3. **先 Fixture 后 Live Scrape**：依次固化脱敏正常页与缺字段/下架/CAPTCHA 异常 fixture → 通过离线 `parser` 单测 → 再接 HTTP/Playwright 适配器（实时失败调试证据写入 gitignore 目录）。严禁取整页首个数字或全页关键词判态；找不到可信语义区域须返回 `unknown` 或显式报错，新标记变体须补入回归 fixture。

## 4–5. 最小分层架构与可审计状态保存

```text
monitoring-project/
  AGENTS.md  README.md
  config/   watchlist.example.json | watchlist.json (local ignored)
  data/     snapshots.jsonl | latest.json | runs/ | debug/ (local ignored)
  docs/     plans/ | methodology/ | source-analysis/
  src/<pkg>/ models.py config.py scraper.py parser.py storage.py diff.py notify.py health.py cli.py
  tests/    fixtures/ test_parser.py test_storage.py test_diff.py test_notify.py test_health.py
```

- **单向职责边界**：`parser` 纯离线解析；`scraper` 采集适配；`diff/policy` 纯内存变化裁决（无文件 I/O、无外发）；`notify` 确定性文本格式化；`storage` 管 `snapshots.jsonl`（只追加审计真源）与 `latest.json`（原子替换最新索引）及 `runs/*.json`；`health` 独立判活；`cli` 守 `stdout / exit-code` 契约。
- **状态铁律**：金额等精确值禁存 `float`（JSON 存字符串转 `Decimal`）；缺失或损坏状态显式报 `unhealthy` 禁静默重置；`latest.json` 为失败快照时，`diff` 必须回溯历史找回最近成功基线。

## 6. 变化判断与形式化检测（LKG / 迟滞去重 / CUSUM）

业务差分独立于采集与通知（异常态走运维告警、无历史成功态仅建基线、满足业务触发条件才发提醒、其余静默记录，并明确防重复打扰规则）：

1. **最后成功基线投影（LKG Baseline Projection）**：`[推论]` 设单对象追加日志 $\mathcal{H}_t = [o_1, \dots, o_t]$，观测 $o_k = (\tau_k, s_k, \mathbf{v}_k, h_k)$ 含时间戳、状态 $s_k \in \{\texttt{ok}, \texttt{parse\_error}, \texttt{network\_error}, \texttt{blocked}\}$、`Decimal`/类型化字段 $\mathbf{v}_k$ 与内容指纹 $h_k$。差分算子严禁对比 $o_t$ 与 $o_{t-1}$，必须投影至最近成功观测 $t^*(t) = \max\{k < t : s_k = \texttt{ok}\}$（空集记 $\bot$，$\mathbf{b}_t^* = \mathbf{v}_{t^*(t)}$ 或 `None`）：
   - 首轮成功仅初始化基线（无基线时显式报缺，禁当零或正常）；当次失败（$s_t \ne \texttt{ok}$）仅追加异常并保持 $\mathbf{b}_{t+1}^* = \mathbf{b}_t^*$，防止失败快照抹除真实价格/公告跳变或将解析修复伪装成业务恢复。

2. **阶跃迟滞防抖与幂等抑制（Hysteresis & Suppression）**：离散事件按批准的稳定身份/版本指纹去重；阈值数值信号可选配双阈值死区 $(\theta_{\text{enter}}, \theta_{\text{reset}})$（如跌破 $\theta_{\text{enter}}$ 触发撤防，回升至 $\theta_{\text{reset}} > \theta_{\text{enter}}$ 才重新布防；若选择历史新低策略，仅在有成功历史且 $v_t < \min\{v_k : k<t,\ s_k=\texttt{ok}\}$ 时再报）：
   $$\text{Fire}_{\text{step}}(o_t, \mathbf{b}_t^*, \mathcal{S}_{t-1}^{\text{notified}}) = \mathbb{I}[s_t = \texttt{ok}] \cdot \mathbb{I}[\mathcal{P}_{\text{trigger}}(\mathbf{v}_t, \mathbf{b}_t^*) = 1] \cdot \mathbb{I}[\text{sig}(o_t) \notin \mathcal{S}_{t-1}^{\text{notified}}]$$
   迟滞策略的触发谓词还须检查持久化的布防状态；未达重置阈值，不因重复观测低价重发。$\mathcal{S}^{\text{notified}}$ 仅记录已成功投递的带周期标识事件（投递失败禁标已发，重试受通道幂等契约约束）。

3. **连续漂移累积和变点检测（CUSUM）**：对含噪连续指标（延迟、消耗率、费率滑点），采用 E. S. Page（1954，[*Continuous Inspection Schemes*](https://academic.oup.com/biomet/article-abstract/41/1-2/100/456627)，付费墙摘要；递推校准见 [NIST e-Handbook 第 6 章 3.2.3 节](https://www.itl.nist.gov/div898/handbook/pmc/section3/pmc323.htm)）双侧递推：
   $$S_t^+ = \max\!\bigl(0,\; S_{t-1}^+ + (x_t - \mu_0 - k)\bigr), \qquad S_t^- = \max\!\bigl(0,\; S_{t-1}^- + (\mu_0 - k - x_t)\bigr)$$
   初始化 $S_0^+ = S_0^- = 0$，基线均值 $\mu_0$、容差裕度 $k \approx \delta/2$，突破 $\max(S_t^+, S_t^-) > h$ 触发告警；注意单点极端离群值同样可越过 $h$ 故不自动保证滤除单点毛刺，须按受控误报间隔 $\text{ARL}_0$ 与偏移检测延迟 $\text{ARL}_1$ 历史样本校准 $(k, h)$，并显式规定缺测、告警重置与离群值截断规则。

## 7. 低噪通知契约、贝叶斯基率边界与四维验证矩阵

通知须低噪可行动、不含调试日志、稳定排序分隔，且严格分离业务提醒与运行异常；包装器 `stdout` 契约示例（须按目标调度器实测核验）：`空 stdout = 静默不发`、`非空 stdout = 投递获批通道`、`exit 0 = 本轮正常完成（含提醒）`、`非 0 exit = 运行失败交调度层告警`。

- **告警疲劳的基率谬误边界（Axelsson 1999/2000）**：Axelsson（[2000 ACM TISSEC](https://dl.acm.org/doi/10.1145/357830.357849) 付费墙摘要；核对 [1999 CCS DOI:10.1145/319709.319710](https://doi.org/10.1145/319709.319710) 与 [公开全文 PDF](https://www.andrew.cmu.edu/course/18-330/2026s/reading/Axelsson_1999_The%20base-rate%20fallacy%20and%20its%20implications%20for%20the%20difficulty%20of%20intrusion%20detection.pdf) 式 9–10 及图 1 重算）在基率 $P(I)=2\times 10^{-5}$（日均 $10^6$ 条含 20 条入侵）算例中证明：即便灵敏度达理想上界 $1.0$，误报率 $\alpha=10^{-5}$（日均 10 误报）时贝叶斯检测率约 $66.7\%$（灵敏度 `0.7` 下约 $58.3\%$，欲超 `90%` 需压至 $\alpha \approx 10^{-6}$ 即日均约 1 次误报）；一旦放宽至 $\alpha=10^{-4}$（日均 100 误报）与 $\alpha=10^{-3}$（`0.001`，日均 1,000 误报），阳性预测值即骤跌至 $\frac{2\times 10^{-5}}{2\times 10^{-5}+0.99998\times 10^{-4}} \approx 16.7\%$ 与约 $1.96\%$（原文对日均 100 次误报的文字说明与算例参数不一致，以上百分比按贝叶斯公式重算）。

- **`[推论]` 公共监控阳性预测值（PPV）**：设真实批准变化先验基率 $\pi \ll 1$、灵敏度 $1-\beta$、误报率 $\alpha$：
  $$\text{PPV} = \Pr(\Delta_{\text{true}} = 1 \mid \text{Alert} = 1) = \frac{(1 - \beta)\pi}{(1 - \beta)\pi + \alpha(1 - \pi)}$$
  若季度级变化（$\pi = 0.01$）因宽泛选择器或网络抖动混入致 $\alpha = 0.05$，即便 $1-\beta=1.0$，有效信噪比亦仅 $\frac{0.01}{0.01 + 0.05 \times 0.99} \approx 16.8\%$（逾 $83\%$ 为噪音）；须靠窄语义解析 + LKG 隔离 + 业务/运维双通道分离压低 $\alpha$，并按 [ai-agent-human-outcome-design-principle](/concepts/ai-agent-human-outcome-design-principle) 同查已报与未报样本（高频线上 SLO 燃烧率见 [google-sre-gemini-cli-incident-response](/concepts/google-sre-gemini-cli-incident-response)）。

结合 [agent-development-lifecycle](/concepts/agent-development-lifecycle)、[stateful-agent-environments-and-grounded-verification](/concepts/stateful-agent-environments-and-grounded-verification) 与 [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary) 的四参数契约矩阵：

| 参数维度 | 形式化定义 | 拦截故障模式 | 确定性防御与降级策略 |
| :--- | :--- | :--- | :--- |
| **解析结构保真度** $T_{\text{teds}}$ | $1 - \frac{\text{EditDist}(T_{\text{gold}}, T_{\text{pred}})}{\max(\|T_{\text{gold}}\|, \|T_{\text{pred}}\|)}$（仅在有黄金表树时辅助语义断言） | 改版或展平致数字未丢但表头/量纲错配 | 正常/异常 fixture 双验窄语义区与 `Decimal`；缺可信区返 `parse_error` |
| **LKG 基线不变量** $B_{\text{lkg}}$ | $\mathbf{b}_t^* = \mathbf{v}_{t^*(t)}$（无成功历史时为 `None`） | CAPTCHA/超时失败覆盖 `latest.json` 抹除历史基线 | `snapshots.jsonl` 只追加；$s_t \ne \texttt{ok}$ 禁刷新成功基线指针 |
| **信道阳性预测值** $\text{PPV}_{\text{alert}}$ | $\frac{(1-\beta)\pi}{(1-\beta)\pi + \alpha(1-\pi)}$ 配已投递集合去重 | 同态日推、边界抖动或报错混入业务提醒 | 迟滞死区或事件版本去重；无批准变化输出空 `stdout` |
| **新鲜度与连错门限** $H_{\text{stale}}$ | $\mathbb{I}[\hat t = \bot \lor \tau_{\text{now}} - \tau_{\hat t} > \Delta\tau_{\max} \lor \ell_t \ge m_{\text{fail}}]$（$\hat t$ 含本轮最近成功索引，$\ell_t$ 末尾连错数） | 采集器长期静默失明，或混淆累计失败与连续失败 | 独立 `health` 检成功账龄与连错计数走运维通道告警；无成功记录直判 unhealthy |

## 8–10. Runtime 包装器、独立健康隔离与知识沉淀

- **No-Agent 定时包装器**：日常巡检用固定脚本（如 `scripts/project-uv run <worker> run --config config/watchlist.json` 及 `--max-age-hours 30` 健康检查），先手动 dry-run 与实跑通过再挂 cron；核心代码不绑死通知服务，包装器内禁递归建 cron。
- **健康检查与认知工程双隔离**：最低必检配置非空、各对象有未过期成功快照、最新态非 block/error、近期非全败且 JSON/JSONL 可读（健康静默、异常可行动）。`[推论]` 对照**自锁怪圈**（[STELLA 2017](https://snafucatchers.github.io/)）与**失代偿**（[Sarter, Woods & Billings 1997 PDF](http://csel.eng.ohio-state.edu/productions/xcta/downloads/automation_surprises.pdf)；详见 [google-sre-gemini-cli-incident-response](/concepts/google-sre-gemini-cli-incident-response)、[hermes-vs-google-sre-agentic-incident-response](/comparisons/hermes-vs-google-sre-agentic-incident-response)）：（1）`health` 禁复用采集器的浏览器、代理池或阻塞锁；（2）显式暴露连续退化轮数与成功基线账龄，防后台兜底掩盖劣化直至断流。
- **分层沉淀六道门禁**（路由见 [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules)、[hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist)、[wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow)）：项目 docs 存具体源分析与复盘、wiki 存通用方法、skill 存可执行流程与 gate、memory 仅存稳定环境事实、cron 仅存调度；须经“实跑通过 + 失败固化为 fixture + stdout/health 合约完备 + 剥离站点特例 + 项目门禁全绿”后方可晋升。

## 网页价格监控示例的关键教训

语义区域外禁抓首个 `¥`；`Decimal("0.00")` 属合法值故判空必须用 `is None`；失败快照禁抹成功价格基线；`health` 禁对缺状态静默放行；Runner 须隔离环境日志防污染 `stdout` 合约（仓库未附商业站点公开 fixture，不宣称特定站点已验证）。

## 更高风险监控的边界

输出若涉及投资、医疗或法律等高风险参考，只读采集不足以保安全：须先将业务逻辑收敛为独立项目并建立 typed contract、`read-only / warning-only` 强约束文案与来源时效核验；严禁将私有投资阈值/权重推广为通用建议，严禁将风控再平衡或信号复盘自动转为外部执行动作，亦严禁把阶段行情、持仓或单次 smoke 写入 memory。

## 新监控项目启动 checklist

- [ ] 锁定批准提醒/不提醒契约并完成 `docs/source-analysis/<source>.md` 建模
- [ ] 固化正常与异常 fixture，跑通离线 `parser` 单测与 typed snapshot 模型
- [ ] 实现采集 adapter、只追加 `snapshots.jsonl` + 原子 `latest.json` 及纯函数 `diff/policy`
- [ ] 实现确定性 `notify` 格式化与健康静默的独立 `health` 命令并跑通全量测试门禁
- [ ] 手动完成 dry-run、real run 与 wrapper 校验后再注册定时调度，复盘达标后再评估沉淀

## Relations

- depends_on: [agent-development-lifecycle](/concepts/agent-development-lifecycle), [stateful-agent-environments-and-grounded-verification](/concepts/stateful-agent-environments-and-grounded-verification), [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary)
- related: [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules), [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist), [wiki-ingestion-workflow](/concepts/wiki-ingestion-workflow), [ai-agent-human-outcome-design-principle](/concepts/ai-agent-human-outcome-design-principle), [google-sre-gemini-cli-incident-response](/concepts/google-sre-gemini-cli-incident-response), [hermes-vs-google-sre-agentic-incident-response](/comparisons/hermes-vs-google-sre-agentic-incident-response)

