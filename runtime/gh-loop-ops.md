# GH 循环运行手册（实例层）

概念定义：core_system rule/gh-loop.md（互指）。实现：connectops-gh。

- trigger：gh-watch `--repos core_system_workservice --cored http://127.0.0.1:36711 --state-file seen.json --loop`（GH_TOKEN 必备；--once 单拍验收）
- 计分板巡检：search API 单次普查（代理 https_proxy=http://10.10.32.14:7890）防限流；open 数/关闭数/站位统计
- bug 处置：默认提 issue（带实测证据、先查重、先文档后代码——2026-12-09 用户令，rule/gh-loop.md 同源）；收敛类例外直接修
- 已知冻结口径：timer.enabled=false 期间不恢复 trigger（恢复=用户指示或 #349 验收后），计分板标「冻结期」
