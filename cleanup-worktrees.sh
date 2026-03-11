#!/bin/bash
# cleanup-worktrees.sh - 清理孤立的 worktree

set -e

# 配置
WORKTREES_BASE="${WORKTREES_BASE:-/home/luo/worktrees}"
DAYS_OLD="${1:-7}"  # 默认清理 7 天前的

echo "Cleaning worktrees older than $DAYS_OLD days in $WORKTREES_BASE"

if [ ! -d "$WORKTREES_BASE" ]; then
    echo "Worktrees directory does not exist: $WORKTREES_BASE"
    exit 0
fi

# 查找孤立的 worktree
CLEANED=0
for worktree in $(find "$WORKTREES_BASE" -maxdepth 1 -type d -mtime +$DAYS_OLD 2>/dev/null); do
    worktree_name=$(basename "$worktree")
    
    # 跳过 . 和 ..
    [ "$worktree_name" = "$WORKTREES_BASE" ] && continue
    [ "$worktree_name" = "." ] && continue
    
    echo "Found old worktree: $worktree_name"
    
    # 检查是否还有 tmux 会话
    if tmux has-session -t "$worktree_name" 2>/dev/null; then
        echo "  - Skipping: tmux session still active"
        continue
    fi
    
    # 从 worktree 移除分支
    cd "$(echo ~)"  # 回到主目录
    
    # 尝试移除 worktree
    echo "  - Removing worktree..."
    git worktree remove "$worktree" --force 2>/dev/null || true
    
    # 尝试删除分支
    echo "  - Removing branch..."
    git branch -D "$worktree_name" 2>/dev/null || true
    
    CLEANED=$((CLEANED + 1))
done

echo "Cleanup complete. Removed $CLEANED worktrees."
