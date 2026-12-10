# GH 循环运行手册（实例层）

概念定义：core_system rule/gh-loop.md（互指）。实现：connectops-gh。

- trigger：gh-watch `--repos core_system_workservice --cored http://127.0.0.1:36711 --state-file seen.json --loop`（GH_TOKEN 必备；--once 单拍验收）
- 计分板巡检：search API 单次普查（代理 https_proxy=http://10.10.32.14:7890）防限流；open 数/关闭数/站位统计
- bug 处置：默认提 issue（带实测证据、先查重、先文档后代码——2026-12-09 用户令，rule/gh-loop.md 同源）；收敛类例外直接修
- bug 修法顺序=**core_system rule/rule_doc.md R-DOC-12 文档先行**（互指，2026-12-09 用户令）：领单第一步核对对应域设计文档/规则→矛盾=修文档/缺席=补文档框架→文档过关再改代码；领单/提交留「文档已核/已修/无需改 <doc>」注记，提单描述带「设计文档核对结果」（缺席=领单后第一步自补）
- 已知冻结口径：timer.enabled=false 期间不恢复 trigger（恢复=用户指示或 #349 验收后），计分板标「冻结期」
