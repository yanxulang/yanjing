#!/bin/sh
# 对照：同一篇源码，一付宿主，一付言镜，较其所言。
# 言镜之的，正在于此——凡例中之篇，两者所言须一字不差。
#
#   脚本/对照.sh [yanxu 之路]
#
# 壳中之名限于半角，故此篇之变量不用汉名。

set -eu

export YANXU_MAX_STEPS="${YANXU_MAX_STEPS:-10000000}"

host=${1:-yanxu}
root=$(dirname "$0")/..

if ! command -v "$host" >/dev/null 2>&1; then
    echo "未得宿主之 yanxu：$host"
    echo "用法：脚本/对照.sh [yanxu 之路]"
    exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

total=0
failed=0

for src in "$root"/例/*.yx; do
    total=$((total + 1))
    "$host" "$src" >"$tmp/host" 2>&1 || true
    "$host" "$root"/主.yx -- "$src" >"$tmp/mirror" 2>&1 || true
    if diff -q "$tmp/host" "$tmp/mirror" >/dev/null 2>&1; then
        echo "  ✓ ${src#"$root"/}"
    else
        failed=$((failed + 1))
        echo "  ✗ ${src#"$root"/}"
        diff "$tmp/host" "$tmp/mirror" | sed 's/^/      /'
    fi
done

echo ""
if [ "$failed" -eq 0 ]; then
    echo "对照皆合：${total} 篇"
else
    echo "对照有异：${failed}／${total} 篇"
    exit 1
fi
