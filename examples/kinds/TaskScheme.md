# TaskScheme 示例（最小合法实例）

来源：scheme.yaml `kind: TaskScheme` 注册项（单文件单 TaskScheme，R-DOC-8）。

```yaml
apiVersion: core/v1
kind: TaskScheme
metadata:
  name: scheme-build
  scope: systems/deploy-system
spec:
  aspect: build                           # build|verify|reconcile|notify|deploy|...
  trigger:
    events: [ExternalChanged]
    match: {repo: core_system}
  steps:
    - id: checkout
      connector: connector-ops/gitlab-issue-ops
      op: repo.checkout
      args: {branch: main}
    - id: package
      connector: connector-ops/deploy-tool
      op: image.build
      args: {tag: latest}
      rollback:                           # 四类回滚方式 + 强制文档描述
        policy: auto
        type: code
        description: "删除本次构建产物镜像标签"
        inverseOp: image.delete
  params: [branch, tag]
  onFailure:
    retry: 2
    backoff: 1m
    rollbackPolicy: by-step
    then: escalate                       # 收口必须 escalate，不静默
```

## 反例

```yaml
# ✗ rollback: {policy: manual}——policy 闭合集 never|auto|ask|optional
# ✗ 同文件放 build+verify 两个 TaskScheme——违 R-DOC-8，落库必拆单文件
```
