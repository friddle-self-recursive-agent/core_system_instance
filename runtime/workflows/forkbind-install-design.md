# forkbind-install

检查安装依赖，执行绑定、安装与探测，记录失败和恢复结果。

## 实例示例的相位移动

[示例声明](../../examples/workflows/forkbind-install.yaml)。表中空栏表示未显式声明该字段。审批与子流程汇聚都要等对应回执。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| Idle | install-confirm | gate | — | — |
| Deploying | service-install | service | template, sourceCommit | — |
| Delivering | page-import | gate | — | — |
| AwaitingApproval | ask-fork | gate | — | — |
| Forking | fork-repo | connectops | — | — |
| Executing | mount-fork | connectops | — | — |
| AwaitingApproval | rebind-apply | gate | — | — |
| Verifying | fork-verify | connectops | rebindTarget, forkRepo | — |
| Reporting | finish | gate | — | — |

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Idle | advance | Deploying |
| Idle | ApprovalRejected | Failed |
| Deploying | advance | Delivering |
| Deploying | install-blocked | Failed |
| Delivering | advance | AwaitingApproval |
| AwaitingApproval | fork | Forking |
| AwaitingApproval | keep-builtin | Reporting |
| Forking | advance | Executing |
| Forking | fork-failed | Failed |
| Executing | advance | AwaitingApproval |
| AwaitingApproval | ApprovalGranted | Verifying |
| AwaitingApproval | ApprovalRejected | Failed |
| Verifying | advance | Reporting |
| Verifying | verify-blocked | Failed |

[运行时如何选表和交接](../workflow-runtime.md) · [流程索引](../workflow.md)
