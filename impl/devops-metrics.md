---
name: impl-devops-metrics
docType: ImplDoc
scope: devops
ownerRefs: [{kind: ServiceDesc, name: devops}]
---
# DevOps 指标数据契约

指标定义见 core_system 的 `systems/devops/docs/devops-service-design.md` 第四节和 `systems/devops/docs/metrics.md`。

## how

| Desc 条款 | 实现（声明侧） |
|---|---|
| scope=devops 六项指标 | 建**一个** MetricsInfo 对象：`store: tsdb/prometheus-main` + `queries` map 六项；key 与 `system.yaml:17 spec.concepts.metrics` 一一对应 |
| 字段格式对齐 adapter | `scheme.yaml` 的 `ServiceInstance.fields.metricsInfo: "{store: ref, queries: map}"`；与 I 仓 `instance.yaml:24`、`examples/developer-system/instances/ci/instance.yaml:13` 同形 |
| Status 取 k8s phase | 直接投影 Running/Pending/Failed/Unknown 四相位，不另造状态机；映射与数值投影见 metrics.md §thresholds 1 |
| 异常告警 reason | 闭集 kebab-case（phase-failed / phase-unknown / service-down / cpu-saturation / memory-saturation / session-not-started-after-grace / runtime-stale），与 Escalate `<reason>` 同形态 |
|  dedup 稳定键 | Escalate dedup=`<workflow>:<reason>`，workflow 固定 `builtin-devops-core`；同因刷新 payload（run 号入列表）不新建 run |
|  10min 宽限 | T0=cored ready 时刻；T0+10min 内 session 未启动不判异常，超时才进 judge A/B |
| SRE 四区 | 运行状态 / runtime / 异常告警 / 资源占用 → 六项 query 的映射见 §mapping |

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

| SRE 区 | 绑定 query key | 读面字段 | 判定/形态来源 |
|---|---|---|---|
| 运行状态 | `service-up`, `service-status` | 0/1 + `phase` label | phase 四值直取 k8s；`service-down` 受宽限约束 |
| runtime | `service-runtime` | 秒数（启动至今） | `session-not-started-after-grace`（T0+10min）/ `runtime-stale`（心跳陈旧） |
| 资源占用 | `service-cpu`, `service-memory` | 核 / byte | `cpu-saturation` / `memory-saturation` |
| 异常告警 | `service-abnormal` | 0/1 + `reason` label | 七项闭集 reason 原值透传，dedup 按 `<workflow>:<reason>` |

数据链：`connector/watchsrc 采样 → MetricsInfo 样本（scope=devops）→ /v1/metrics 读面 → SRE 四区渲染`；判定链：`阈值桥(MetricThreshold, <metric>:<window>) → service-abnormal.reason → judge → Escalate(<workflow>:<reason>)`。两链分离：数据面不带判定，信号面不持数据。

## 数据来源

指标键以 `system.yaml` 的 `spec.concepts.metrics` 为准。运行时按 `metricsInfo.store` 与 `queries` 查询 TSDB。没有样本时返回空集合，缺失数据不得显示为健康。
