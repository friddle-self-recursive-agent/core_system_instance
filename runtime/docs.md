# 文档版本与同步

| 阅读来源 | 持久化位置 | 对照单位 |
| --- | --- | --- |
| core_design | [core_system](https://github.com/friddle-self-recursive-agent/core_system/blob/main/README.md) 对应的 Git 工作树 | 同路径正文和 .md.metadatainfo |
| core_system_instance | 实例仓 Git 工作树 | 同路径实现文档、示例与元数据 |
| cored-builtin | [构建内置文件](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/apiserver/builtin_docs/README.md)及版本库 | 路径、当前正文和初始化内容 |
| 已部署的策略和 Workflow | 对象存储和 Run 快照 | kind、scope、name、resourceVersion |

## 一次一致性检查

1. 固定两个 Git 提交和程序构建版本。按仓库和相对路径列出设计文档，区分新增、缺失和正文变化。
2. 用 `GET /v1/design-docs` 和 `GET /v1/design-docs/<repo>/<path>` 读取实际正文。默认 Scheme 页面还会拼入构建的 YAML，比较时包含这部分。元数据单独核对。
3. 核对运行时对象的引用、版本、有效规则和相位表。区分出厂默认、实例覆盖和单次运行。保留有效的实例选择。
4. Git 文档更新后对照服务读出的正文。内置文档启动时只补缺，需按当前 baseSha 预检并追加版本。冲突时停止覆盖，复核两边变化。按路径回读，检查是否出现额外运行。

[文档存储实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/docrepo/builtin.go) · [内置快照生成](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/apiserver/builtin_design_docs.go) · [会话有效值](session-policy.md)
