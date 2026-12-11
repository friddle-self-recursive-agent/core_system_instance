# Interface 示例（最小合法实例）

来源：scheme.yaml `kind: Interface` 注册项（契约归所属 builtin 系统所有）。

```yaml
apiVersion: core/v1
kind: Interface
metadata:
  name: deploy
  scope: systems/builtin/deploy-system
spec:
  version: "1"                            # name 不变 version 递增；破坏性变更升 major
  semantics: "部署一个 ServiceInstance 到目标环境"
  invocation: cli                         # cli|web|api（多通道同 op 语义同实现）
  protocolDoc: systems/builtin/deploy-system/docs/ops-protocol.md   # implements 前置条件 R4
  ops:
    - op: deploy.apply
      params: {instance: string, env: string}
      idempotent: true
    - op: deploy.rollback
      params: {instance: string}
      idempotent: false
status: {}                                # 无 Status（P2）；消费对账走 Lint
```

## 反例

```yaml
# ✗ 契约文件放 global/interfaces/——契约只住 systems/builtin/<s>/interfaces/
# ✗ 接入方 ops 集少了 interface.ops 里的条目——可多不可少，Lint 对账拒绝
# ✗ version 缺失——scheme 版本化必填
```
