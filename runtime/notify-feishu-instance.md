# 通知/审批 IM 实例配置（实例层）

接口定义：core_system rule/notify-approval-interface.md（互指）。实现仓：connectops-feishu（#439）、connectops-lark（#444）。

现行（拆仓前过渡态）：
- 出站通知/寻址逻辑暂在 cored 内嵌（cmd/cored/main.go req-approval-bind-user-feishu 段）——拆仓后本篇更新为声明面配置实录
- 凭据：secret://feishu/app-id | secret://feishu/app-secret（引用式，零明文）
- cli 通道：lark-cli 子进程按同一引用口径解析；http 通道：注册实例注入秘密库
