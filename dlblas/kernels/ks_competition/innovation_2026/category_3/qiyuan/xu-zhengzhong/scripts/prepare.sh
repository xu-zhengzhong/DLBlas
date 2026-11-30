#!/usr/bin/env bash
set -euo pipefail

SUBMISSION_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"

fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

if [[ $# -ne 2 || -z ${2-} ]]; then
    fail '用法：bash scripts/prepare.sh <T1|T2|T3|T4|all> <新的工作目录>'
fi

selection="$1"
case "${selection}" in
    T1|T2|T3|T4|all) ;;
    *) fail "未知赛题：${selection}" ;;
esac

locked_value() {
    awk -v key="$1" '$1 == key { print $2; count++ } END { if (count != 1) exit 1 }' \
        "${SUBMISSION_DIR}/sources.lock"
}

url="$(locked_value ntops.url)"
ref="$(locked_value ntops.ref)"
base="$(locked_value ntops.base)"
tree_key="ntops.${selection}.tree"
expected="$(locked_value "${tree_key}")"

work_dir="$2"
mkdir -- "${work_dir}" || fail "无法创建新目录（父目录须存在，目标不得存在）：${work_dir}"
ntops_dir="$(cd -- "${work_dir}" && pwd -P)/ntops"

git init --quiet --template= "${ntops_dir}"
git -C "${ntops_dir}" config --local core.autocrlf false
git -C "${ntops_dir}" config --local core.eol lf

if fetch_error="$(git -C "${ntops_dir}" -c gc.auto=0 fetch --quiet --no-tags --no-auto-gc --depth=1 "${url}" "${base}" 2>&1)"; then
    [[ $(git -C "${ntops_dir}" rev-parse FETCH_HEAD) == "${base}" ]] || fail 'ntops 上游基线不匹配'
else
    # 部分 Git 服务拒绝按 SHA 获取未公开为引用的提交。
    if ! git -C "${ntops_dir}" -c gc.auto=0 fetch --quiet --no-tags --no-auto-gc "${url}" "${ref}"; then
        fail "无法获取 ntops 基线 ${base}：${fetch_error}"
    fi
    git -C "${ntops_dir}" merge-base --is-ancestor "${base}" FETCH_HEAD || fail '交付分支不包含锁定的 ntops 基线'
fi
git -C "${ntops_dir}" update-ref --no-deref HEAD "${base}"
git -C "${ntops_dir}" read-tree "${base}"

apply_patch() {
    git -C "${ntops_dir}" apply --cached --whitespace=nowarn "$@"
}

apply_patch "${SUBMISSION_DIR}/shared/ntops-common.patch"
case "${selection}" in
    all)
        for task in T1 T2 T3 T4; do
            apply_patch --exclude='src/ntops/kernels/__init__.py' \
                --exclude='src/ntops/torch/__init__.py' \
                "${SUBMISSION_DIR}/tasks/${task}/ntops.patch"
        done
        apply_patch "${SUBMISSION_DIR}/shared/ntops-all.patch"
        ;;
    T2)
        apply_patch "${SUBMISSION_DIR}/tasks/T1/ntops.patch"
        apply_patch "${SUBMISSION_DIR}/tasks/T2/ntops.patch"
        ;;
    *)
        apply_patch "${SUBMISSION_DIR}/tasks/${selection}/ntops.patch"
        ;;
esac

actual="$(git -C "${ntops_dir}" write-tree)"
[[ ${actual} == "${expected}" ]] || fail "${tree_key} 期望 ${expected}，实际 ${actual}"
git -C "${ntops_dir}" checkout-index --all --index
git -C "${ntops_dir}" diff-files --quiet || fail "${tree_key} 的工作区与已校验的索引不一致"
printf '%s %s\n' "${tree_key}" "${actual}"
