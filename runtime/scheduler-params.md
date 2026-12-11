# 调度现行参数（实例层）

概念模型：core_system rule/scheduler-model.md（互指）。本篇=当前实现真账（2026-12-09）。

| 参数 | 值 | 出处 |
|---|---|---|
| childStaleJoinTimeout | 25min | internal/workflow/fanout.go:576 |
| brakes（示例 run） | cooldown=2m, maxMutationsTick=10 | run 声明面 brakes 字段 |
| fanout-deferred 限速 | 1min/30 个嵌套子 run 受理 | #30664 实例（超限=escalate 挂起） |
| agentcli 登录等待 | loginRequired 回执后阈值（agentcli_bridge）→ 超时失败终态 | #324/#299 |
| verify-retry | 不可修复类短路收口（#320 修复 commit 10c4db8） | verifygate |

站位诊断顺序：领单（spawned 无 Session=桥断）→ Executing（>55min 近预算）→ Verifying（verify 闸）→ Reporting（release 判定）→ 合并（repo-push 批次）。
