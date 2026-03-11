#!/bin/bash
# create-worktree.sh - 创建隔离的 git worktree

set -e

REPO_PATH="$1"
BRANCH_NAME="$2"
WORKTREE_PATH="$3"

if [ -z "$REPO_PATH" ] || [ -z "$BRANCH_NAME" ] || [ -z "$WORKTREE_PATH" ]; then
    echo "Usage: $0 <repo-path> <branch-name> <worktree-path>"
    echo "Example: $0 /home/luo/zotero_agent/codescholar feat/faiss-test /home/luo/worktrees/feat-faiss-test"
    exit 1
fi

cd "$REPO_PATH"

# 检查 worktree 是否已存在
if [ -d "$WORKTREE_PATH" ]; then
    echo "Error: Worktree path already exists: $WORKTREE_PATH"
    exit 1
fi

# 创建分支
git branch "$BRANCH_NAME" 2>/dev/null || git checkout -b "$BRANCH_NAME"

# 创建 worktree
git worktree add "$WORKTREE_PATH" "$BRANCH_NAME"

# 安装依赖（如果有）
if [ -f "$WORKTREE_PATH/package.json" ]; then
    echo "Installing dependencies..."
    cd "$WORKTREE_PATH" && npm install
fi

# 输出结果
echo "Worktree created successfully!"
echo "{\"worktree_path\": \"$WORKTREE_PATH\", \"branch\": \"$BRANCH_NAME\", \"status\": \"ready\"}"
