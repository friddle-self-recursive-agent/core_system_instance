# Proposal 示例（最小合法实例）

来源：scheme.yaml `kind: Proposal` 注册项（支持 YAML frontmatter + Markdown 需求正文）。

```yaml
apiVersion: core/v1
kind: Proposal
metadata:
  name: proposal-add-ldap-login
  scope: global
spec:
  title: "接入 LDAP 登录"
  summary: "为用户系统增加 ldap 身份源（UserBinding kind=ldap）"   # 必填
  acceptance:                              # 可验证条目（Goal.acceptance 同词汇）
    - ldap-user-system 以 provider 接入
    - UserBinding dsh-token → ldap 迁移可回退
  impact: "涉及 user-system builtin 单用户假设；风险=登录链路切换"
  priority: high
  proposer: friddle                        # 主体标识（审计回链 apply_log.subject）
  origin: console
  status: submitted   # draft|submitted|approved|rejected|landed（闭合集）
  landing:
    target: doc
    ref: systems/builtin/user-system/system.yaml
    docsUpdate: true                       # 缺省 true——不回写文档不得 landed
```

## 反例

```yaml
# ✗ summary 缺失——必填（批准后随派单载荷交给执行体）
# ✗ status 写 done——闭合集外词形，checker 拒绝
# ✗ docsUpdate=false 且想置 landed——不回写文档不得 landed
```
