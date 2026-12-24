#!/usr/bin/env bash
# R-DOC-1、R-DOC-2。使用仓库根目录检查公开设计与验收基线。
# 用法 tools/docs-lint/doc-final-state.sh [core_system 或 core_system_instance 根目录]
set -euo pipefail
cd "${1:-$(dirname "$0")/../..}"

fail=0
count=0

check() {
  # $1=标签 $2=正则 $3=附加排除正则（可为空）
  local label="$1" re="$2" filter="${3:-}"
  local hits
  [ -d concepts ] || [ -d rule ] || return 0
  if [ -n "$filter" ]; then
    hits=$(grep -rnE --include='*.md' -e "$re" concepts rule 2>/dev/null | grep -vE "$filter" || true)
  else
    hits=$(grep -rnE --include='*.md' -e "$re" concepts rule 2>/dev/null || true)
  fi
  if [ -n "$hits" ]; then
    echo "✗ 终态制命中 [$label]:"
    echo "$hits" | cut -c1-200
    count=$((count + $(echo "$hits" | wc -l)))
    fail=1
  fi
}

# ① 用户裁决类形态 + 审阅标注区（含节标题）
check "裁决形态"   '用户裁决|用户令|用户原话|审阅标注区' ''
# ② 裸日期
check "裸日期"     '202[0-9]-[01][0-9]-[0-3][0-9]' ''
# ③ 版本标签
check "版本标签"   'v0\.[0-9]+' ''
# ④ 裸 issue 引用（github.com 链接内不拦）
check "issue引用"  '#[0-9]{2,3}\b' 'github\.com'

# 只检查跟踪的文件。运行时在工作树中保存的私有数据不参与发布。
pattern='^#{1,6}[[:space:]]+([0-9.]+[[:space:]]*)?(可行性|[Ff]easibility|待决问题|未决/交接|待办账|退役账|落地进度登记表|审阅标注区|落地状态|修复流水|本轮新落|接线缺口|技术债清单|Review annotation area|Open questions)|未 commit|交主 agent|本轮只落|--verify-target|verifyGate'
rc=0
hits=$(git grep -nE -e "$pattern" -- '*.md' '*.md.metadatainfo' '*.yaml' '*.yml') || rc=$?
if [ "$rc" -gt 1 ]; then exit "$rc"; fi
if [ -n "$hits" ]; then
  echo "以下内容不属于公开设计"
  printf '%s\n' "$hits" | cut -c1-200
  fail=1
fi
if [ "$fail" -ne 0 ]; then
  echo "请将过程记录和运行证据保存在 agent-core，公开仓保留有效契约和验收标准。"
  exit 1
fi
echo "✓ doc-final-state lint 通过"
