# 验收清单 — devops MetricsInfo 数据面声明（2026-11-29）

> 本轮交付为**声明侧**（D 契约 + I ImplDoc + 本清单），零 Go/web 代码改动、零禁用文件触碰。静态项本轮可执行；装配项（B1–B7）在 W/internal 装配完成后由主 agent 执行，当前标记待验。

## 结论

交付三份声明文档：`D/systems/devops/docs/metrics.md`（Metrics 契约）、`I/impl/devops-metrics.md`（ImplDoc）、本验收清单。六项 MetricsInfo query、k8s phase 映射、异常 reason 闭集、#88 dedup 与 #90 宽限对齐均已落文档；数据面装配点以 notes 交主 agent。

## A. 静态验收（本轮可执行）

| # | 检查项 | 判据 | 结果 |
|---|---|---|---|
| A1 | D 契约存在且结构合法 | `metrics.md` frontmatter `docType: Metrics`、`scope: devops`、`ownerRefs` 指 devops；含 `indicators`/`thresholds` 两段（`scheme.yaml docTypes[]` 注册段） | PASS |
| A2 | 六项 query key 与 system.yaml 一致 | `service-up`/`service-status`/`service-runtime`/`service-cpu`/`service-memory`/`service-abnormal` 与 `D/systems/devops/system.yaml:17` 逐字相同 | PASS |
| A3 | MetricsInfo 字段对齐 adapter | `{store: ref, queries: map}`，与 I 仓 `instance.yaml:24` / `examples/developer-system/instances/ci/instance.yaml:13` 同形（store + PromQL 字符串 map） | PASS |
| A4 | status 不另造状态机 | 映射表值域恰为 Running/Pending/Failed/Unknown 四值；无第五相位；数值 0/1/2/3 仅投影，`phase` label 权威 | PASS |
| A5 | reason 闭集词形稳定 | 七项 kebab-case 小写（phase-failed / phase-unknown / service-down / cpu-saturation / memory-saturation / session-not-started-after-grace / runtime-stale）；与 I 仓 `bootstrap-not-run` 等既有词形同构 | PASS |
| A6 | #88 dedup 对齐 | Escalate dedup `<workflow>:<reason>`（`scheme.yaml eventTypes.Escalate.dedup`），workflow=`builtin-devops-core`；同因刷新 payload、run 号入列表不新建 run；与 MetricThreshold `eventTypes.MetricThreshold.dedup` 的 `<metric>:<window>` 分层 | PASS |
| A7 | #90 宽限对齐 | T0=cored ready；10min 内 Pending/0 不判异常；超时 reason=`session-not-started-after-grace` 进 judge；Failed/Unknown 不豁免 | PASS |
| A8 | 占用文件零触碰 | 未改 `W/internal/**`、`B/specs/`、`I/examples/workflows/`、`D/systems/builtin/**`、`D/concepts/**`、`D/core/scheme.yaml`、`W/web/src/**`；只新增三份分配前缀文档 | PASS |
| A9 | yaml/md 语法 | 三份文档 frontmatter YAML 可解析、Markdown 表格列数一致、代码块闭合 | PASS |
| A10 | notes 落点齐备 | ImplDoc 与 D 契约均列出 metricsinfo/metricsrc+watchsrc/eventbus/patrol+workflow/scheme/apiserver/系统 docs/前端页 八类落点 | PASS |

## B. 装配后验收（待主 agent 执行）

| # | 检查项 | 判据 |
|---|---|---|
| B1 | `/v1/metrics` 出数 | 请求 scope=devops 返回六项 query，`total >= 6`，不再空 `{"metrics":[],"total":0}` |
| B2 | `/v1/metrics/query` 可按 key 查 | 六个 key 分别可查；标签含 `scope=devops`、`service`、`namespace`、`pod` |
| B3 | SRE 四区有数 | 运行状态/ runtime / 异常告警 / 资源占用四区分别绑定 `service-up`+`service-status` / `service-runtime` / `service-abnormal` / `service-cpu`+`service-memory`；`defaultOn: true` 生效 |
| B4 | phase 映射正确 | 注入 Running/Pending/Failed/Unknown 四相位，`service-status.phase` label 直取不改写；数值投影 0/1/2/3 一致 |
| B5 | reason 闭集透传 | 七类异常分别产生对应 reason，无闭集外词形；`service-abnormal` 的 `reason` label 与 Escalate 的 `<reason>` 一致 |
| B6 | #88 dedup 生效 | 同 `<workflow>:<reason>` 连续触发只刷新既有 run 的 payload（run 号列表增长），不新建 run；不同 reason 各成一行 |
| B7 | #90 宽限生效 | cored ready 后 10min 内 session 未拉起不产生 abnormal、不进 judge；超时产生 `session-not-started-after-grace` 并走 A/B；Failed/Unknown 即时告警 |

## 诚实注记

1. 本轮无活体验证：数据面装配在 W/internal 占用区，B1–B7 未执行；不伪造样本数据或截图充数。
2. D 契约与 I ImplDoc 中的 PromQL 表达式是**声明式查询入口**，采集侧字段名（`container_cpu_usage_seconds_total` 等）由 W/internal/metricsrc 装配时对齐；若实际采集源不同，改装配映射，不改本文 query key 与 reason 词形（dedup 稳定性依赖词形不变）。
3. `D/systems/devops/system.yaml` 的 `docs:` 段本轮未获授权追加 `docs/metrics.md`，已列入 notes 第 7 项；在补上之前，新契约虽在仓库中但不进 DocIndex / Apply 范围。
4. 三份文档均为新增文件，未覆盖或改写任何既有文档；既有 impl/acceptance 文档的侧车（`.md.metadatainfo`）本轮未新增（与 `acceptance/console/approval-verdict-render-20261128.md` 等无侧车文档同例）。
