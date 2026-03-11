#!/bin/bash
set -e

TASKS_FILE="tasks/tasks.json"
TASK_ID="${1:-}"
STATUS="${2:-}"
RESULT="${3:-}"

if [ -z "$TASK_ID" ] || [ -z "$STATUS" ]; then
    echo "Usage: $0 <task-id> <status> [result]"
    exit 1
fi

python3 << PYTHON
import json
from datetime import datetime

with open('$TASKS_FILE', 'r') as f:
    tasks = json.load(f)

updated = False
for t in tasks:
    if t['id'] == '$TASK_ID':
        t['status'] = '$STATUS'
        if '$STATUS' == 'running' and not t.get('started_at'):
            t['started_at'] = datetime.utcnow().isoformat() + 'Z'
        if '$STATUS' in ['completed', 'failed']:
            if not t.get('completed_at'):
                t['completed_at'] = datetime.utcnow().isoformat() + 'Z'
            if '$RESULT' and '$RESULT' != '':
                t['result'] = '$RESULT'
        updated = True
        break

if updated:
    with open('$TASKS_FILE', 'w') as f:
        json.dump(tasks, f, indent=2)
    print(f"Updated task: $TASK_ID -> $STATUS")
else:
    print(f"Task not found: $TASK_ID")
    exit(1)
PYTHON
