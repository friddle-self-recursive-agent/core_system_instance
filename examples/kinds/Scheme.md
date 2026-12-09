# Scheme 示例（最小合法实例）

来源：`core_design/core/scheme.yaml` 根入口（aspect: root）；单文件单 Scheme（R-DOC-8）。

```yaml
apiVersion: core/v1
kind: Scheme
metadata:
  name: default
  scope: builtin
  tags: ["domain:scheme"]
spec:
  version: core/v1
  aspect: root            # 方面标识：root|kinds|docTypes|eventTypes|dispatch|runtime|context|…
  imports: []             # 可选：按 aspect 拆分的分册（core/schemes/scheme_<aspect>.yaml）
  kinds:
    - {kind: Agent, storage: global/agents/<name>/agent.yaml}
  docTypes:
    - {name: Goal, mandatory: per-system, appliesTo: ServiceDesc}
  eventTypes:
    - {type: DocApplied, source: core, route: owner-workflow}
  dispatch:
    - {on: ExternalChanged, for: workservice/gitlab, dispatch: instances/*/workflows/*}
```

## 反例

```yaml
# ✗ 两个 Scheme 挤一个文件（导入除外）——违 R-DOC-8，落库必拆单文件
# ✗ spec.version 缺失——必填项，启动自检拒绝
# ✗ kind 注册缺 storage 模板——机器不可寻址，拒绝启动
```
