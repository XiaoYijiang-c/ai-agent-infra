#!/bin/bash
# monitor-tasks.sh - 监控任务状态

TASKS_FILE="${1:-tasks.json}"
OUTPUT_FILE="${2:-monitor-result.json}"
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

echo "Monitoring tasks from: $TASKS_FILE"

# 如果任务文件不存在，创建一个空数组
if [ ! -f "$TASKS_FILE" ]; then
    echo "Tasks file not found, creating empty..."
    echo '{"tasks": []}' > "$TASKS_FILE"
fi

# 读取任务并检查状态
TASKS=$(cat "$TASKS_FILE")
TASK_COUNT=$(echo "$TASKS" | grep -o '"id"' | wc -l)

if [ "$TASK_COUNT" -eq 0 ]; then
    echo "No tasks to monitor"
    echo "{\"timestamp\": \"$TIMESTAMP\", \"tasks\": []}" > "$OUTPUT_FILE"
    exit 0
fi

# 对每个任务检查状态
RESULT='{"timestamp": "'"$TIMESTAMP"'", "tasks": ['

# 简单检查 tmux 会话（如果有的话）
# 这里只是一个框架，实际需要根据任务记录动态检查

echo "$TASKS" | python3 -c "
import json
import sys
import subprocess
from datetime import datetime

data = json.load(sys.stdin)
tasks = data.get('tasks', [])

results = []
for task in tasks:
    task_id = task.get('id', '')
    status = 'unknown'
    tmux_alive = False
    pr_created = False
    ci_status = 'unknown'
    
    # 检查 tmux 会话
    try:
        result = subprocess.run(['tmux', 'has-session', '-t', task_id], 
                              capture_output=True, timeout=2)
        tmux_alive = (result.returncode == 0)
        status = 'running' if tmux_alive else 'stopped'
    except:
        status = 'no_session'
    
    # 检查是否有 PR（需要 GitHub CLI）
    # 这里留作扩展
    
    results.append({
        'id': task_id,
        'status': status,
        'tmux_alive': tmux_alive,
        'pr_created': pr_created,
        'ci_status': ci_status
    })

print(json.dumps({
    'timestamp': datetime.utcnow().isoformat() + 'Z',
    'tasks': results
}))
" > "$OUTPUT_FILE"

echo "Monitor result saved to: $OUTPUT_FILE"
cat "$OUTPUT_FILE"
