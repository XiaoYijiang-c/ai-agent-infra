# AI Agent Infrastructure

AI Agent 开发基础设施脚本。

## 脚本列表

| 脚本 | 功能 |
|------|------|
| create-worktree.sh | 创建隔离的 git worktree |
| monitor-tasks.sh | 监控任务执行状态 |
| learn-from-failure.sh | 从失败中学习并调整 prompt |
| cleanup-worktrees.sh | 清理孤立的 worktree |

## 使用方法

### 1. 创建 Worktree

```bash
./create-worktree.sh <repo-path> <branch-name> <worktree-path>

# 示例
./create-worktree.sh /home/luo/zotero_agent/codescholar feat/test /home/luo/worktrees/feat-test
```

### 2. 监控任务

```bash
./monitor-tasks.sh [tasks-file] [output-file]

# 示例
./monitor-tasks.sh tasks.json monitor-result.json
```

### 3. 学习失败

```bash
./learn-from-failure.sh <task-id> <failure-reason> [original-prompt]

# 示例
./learn-from-failure.sh "feat-test" "API not found" "Implement feature X"
```

### 4. 清理 Worktree

```bash
./cleanup-worktrees.sh [days-old]

# 示例 (清理 7 天前的)
./cleanup-worktrees.sh 7
```

## 目录结构

```
ai-agent-infra/
├── create-worktree.sh
├── monitor-tasks.sh
├── learn-from-failure.sh
├── cleanup-worktrees.sh
├── templates/
│   └── task-template.json
├── patterns/
│   └── failure-patterns.json
└── README.md
```

## 许可证

MIT
