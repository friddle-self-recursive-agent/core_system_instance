# ServiceDesc 示例（最小合法实例）

来源：scheme.yaml `kind: ServiceDesc` 注册项（systems/<name>/system.yaml）。

```yaml
apiVersion: core/v1
kind: ServiceDesc
metadata:
  name: deploy-system
  scope: deploy-system
spec:
  goalRef: ref/goal-deploy-system       # 必填
  descRef: ref/desc-deploy-system       # 必填
  provides:
    - interface: systems/builtin/deploy-system/interfaces/deploy
      version: "1"
      impl: ops                         # builtin=进程内直调 | ops=外部接入实现同一契约
  requires:
    - {type: cli, name: kubectl, level: must}          # apply 时 which+version 探活
    - {type: connectOps, name: github.friddle/ops, level: optional}   # 裸名=拒绝
  instances:
    - name: deploy-prod
      agentRefs: [agent/deploy-exec]
  permissionRole: role/deploy-operator  # 权限随文档（P7）
```

## 反例

```yaml
# ✗ goalRef/descRef 缺失——双必填，准入拒绝
# ✗ requires[].type=connectOps 而 name=ops（裸名）——定位不到来源，安装器无从 clone
```
