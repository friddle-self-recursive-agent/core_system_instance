---
name: impl-devops-metrics
docType: ImplDoc
scope: devops
ownerRefs: [{kind: ServiceDesc, name: devops}]
---
# ImplDoc — devops MetricsInfo 数据面声明（P5，声明侧，不装配）

> 权威：`systems/devops/docs/devops-service-design.md` §4 + `systems/devops/docs/metrics.md`（Metrics 契约，D 仓本轮新增）。本文件是**声明侧实现说明**（I 仓），数据面装配在 W/internal 占用区，本轮不改任何 Go/web 代码；装配落点见 §notes。

## how

| Desc 条款 | 实现（声明侧） |
|---|---|
| scope=devops 六项指标 | 建**一个** MetricsInfo 对象：`store: tsdb/prometheus-main` + `queries` map 六项；key 与 `system.yaml:17 spec.concepts.metrics` 一一对应 |
| 字段格式对齐 adapter | `scheme.yaml` 的 `ServiceInstance.fields.metricsInfo: "{store: ref, queries: map}"`；与 I 仓 `instance.yaml:24`、`examples/developer-system/instances/ci/instance.yaml:13` 同形 |
| Status 取 k8s phase | 直接投影 Running/Pending/Failed/Unknown 四相位，不另造状态机；映射与数值投影见 metrics.md §thresholds 1 |
| 异常告警 reason | 闭集 kebab-case（phase-failed / phase-unknown / service-down / cpu-saturation / memory-saturation / session-not-started-after-grace / runtime-stale），与 Escalate `<reason>` 同词形 |
| #88 dedup 稳定键 | Escalate dedup=`<workflow>:<reason>`，workflow 固定 `builtin-devops-core`；同因刷新 payload（run 号入列表）不新建 run |
| #90 10min 宽限 | T0=cored ready 时刻；T0+10min 内 session 未拉起不判异常，超时才进 judge A/B |
| SRE 四区 | 运行状态 / runtime / 异常告警 / 资源占用 → 六项 query 的映射见 §mapping |
| 不改 Go/web | 本轮只落 D 契约 + 本 ImplDoc + 验收清单；装配点列 notes 交主 agent |

MetricsInfo 声明实例（与 metrics.md §indicators 一致，直接在 I 仓复述以便装配侧引用）：

```yaml
metricsInfo:
  store: tsdb/prometheus-main
  queries:
    service-up:      'max(devops_service_up{scope="devops"})'
    service-status:  'max(devops_service_status{scope="devops"})'
    service-runtime: 'time() - min(devops_service_start_time_seconds{scope="devops"})'
    service-cpu:     'sum(rate(container_cpu_usage_seconds_total{scope="devops"}[5m]))'
    service-memory:  'sum(container_memory_working_set_bytes{scope="devops"})'
    service-abnormal: 'sum(devops_service_abnormal{scope="devops"})'
```

## mapping

| SRE 区 | 绑定 query key | 读面字段 | 判定/词形来源 |
|---|---|---|---|
| 运行状态 | `service-up`, `service-status` | 0/1 + `phase` label | phase 四值直取 k8s；`service-down` 受宽限约束 |
| runtime | `service-runtime` | 秒数（启动至今） | `session-not-started-after-grace`（T0+10min）/ `runtime-stale`（心跳陈旧） |
| 资源占用 | `service-cpu`, `service-memory` | 核 / byte | `cpu-saturation` / `memory-saturation` |
| 异常告警 | `service-abnormal` | 0/1 + `reason` label | 七项闭集 reason 原值透传，dedup 按 `<workflow>:<reason>` |

数据链：`connector/watchsrc 采样 → MetricsInfo 样本（scope=devops）→ /v1/metrics 读面 → SRE 四区渲染`；判定链：`阈值桥(MetricThreshold, <metric>:<window>) → service-abnormal.reason → judge → Escalate(<workflow>:<reason>)`。两链分离：数据面不带判定，信号面不持数据。

## 边界与诚实注记

1. 本轮只声明，不产生样本数据：`metrics/` 数据区与 TSDB 序列由装配层产出，文档不写指标序列表（concepts/serviceinstance.md §7 风险项）。
2. `store: tsdb/prometheus-main` 沿用 I 仓既有 ref，未新增 store 类型；读面 `/v1/metrics` 当前空 `{"metrics":[],"total":0}` 属装配前状态，不以文档伪造"有数"。
3. 未注册新 DocType、新 Event type、新 unit：`metricsInfo` / `MetricThreshold` / `Escalate` 均为 scheme 既有契约（`ServiceInstance.fields.metricsInfo` / `eventTypes.MetricThreshold.dedup` / `eventTypes.Escalate.dedup`）。
4. 设计文档 §4 短写 `status/runtime/cpu/memory/abnormal` 与本文六个 key 的对应关系以 `system.yaml:17` 全名为准，非两套词表。

## notes — 主 agent 后续装配落点（本轮不执行）

| # | 落点（W/internal，占用区） | 动作 |
|---|---|---|
| 1 | `metricsinfo/` | 注册 scope=devops 的 MetricsInfo 对象（store + 六 query），接通 `/v1/metrics` 读面 |
| 2 | `metricsrc/` + `watchsrc/` | 采 k8s phase/readiness/startTime/metrics-server，`scope=devops` + `service/namespace/pod` 标签；status 同时写 `phase` label |
| 3 | `eventbus/`（MetricThreshold 桥） | 阈值谓词按 metrics.md §thresholds，dedup `<metric>:<window>`；判定在服务侧 |
| 4 | `patrol/` + `workflow/`（builtin-devops-core judge） | reason 闭集 → `<workflow>:<reason>` Escalate，同因刷新 payload（#88）；10min 宽限锚 cored ready（#90） |
| 5 | `scheme/` | 解析 `metricsInfo.store` ref 到 devops scope；禁改 `core/scheme.yaml` |
| 6 | `apiserver/` | `/v1/metrics` 与 `/v1/metrics/query` 的 scope=devops 过滤生效 |
| 7 | `D/systems/devops/system.yaml`（未获授权改） | `docs:` 追加 `docs/metrics.md` 以纳入 DocIndex / Apply |
| 8 | `W/web/src/screens/` devops SRE 页（G1/G6 占用，仅 notes） | 四区绑定六 query key；`defaultOn: true` 已在 `system.yaml:26` |
