---
name: impl-feedback-workflow
docType: ImplDoc
scope: builtin
ownerRefs: [{kind: ServiceDesc, name: self-recursive-core}]
---
# 反馈与开发交接

受理事件后先核对版本、授权和可复验条件。按[开发循环的分支](../runtime/workflows/core-system-developer-loop-design.md)选择开发、运维或关闭。上游按本次事件关联子运行，子流程保留工作输入、变更和验证回执。

开发分支进入[代码开发](../runtime/workflows/main-codex-development-design.md)时先经过审批。实例示例也可以调用[开发执行流程](../runtime/workflows/builtin-devops-core-design.md)，此时按实例的入口与汇聚条件处理。父流程等待对应子运行结果，汇聚完成后归档。未通过审批、缺少产物或执行失败都要保留原因与原始运行关联。

完成条件包括目标版本、修改记录和独立复验。只有发布流程产生版本及健康证据才能确认已部署。
