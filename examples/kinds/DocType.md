# DocType 示例（最小合法实例）

来源：scheme.yaml `kind: DocType` 注册项 + `internal/scheme` DocType 结构（本系统的 CRD 机制）。

```yaml
apiVersion: core/v1
kind: DocType
metadata:
  name: verify-doc
  scope: builtin
spec:
  docTypes:
    - name: VerifyDoc
      mandatory: per-change            # 何时必须存在
      category: design                 # design | runtime（缺省 design）
      appliesTo: ServiceInstance       # 挂在哪类对象上
      sections: [scope, steps, evidence]
      writers: [verify-workflow]
      admission: lint                  # 准入口径
# 运行期文档（BugDoc/DriftReport/SessionLog…）声明 category: runtime 或
# exportDefault: false——不进默认导出（绝不在导出器代码硬编码过滤）。
```

## 反例

```yaml
# ✗ appliesTo 缺失——必填，注册表载入拒绝
# ✗ 在导出器代码里硬编码跳过某 DocType——过滤唯一权威=声明面 exportDefault
```
