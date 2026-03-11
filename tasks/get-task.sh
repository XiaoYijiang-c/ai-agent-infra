#!/bin/bash

TASKS_FILE="tasks/tasks.json"
TASK_ID="${1:-}"

if [ -z "$TASK_ID" ]; then
    echo "Usage: $0 <task-id>"
    exit 1
fi

python3 << PYTHON
import json

with open('$TASKS_FILE', 'r') as f:
    tasks = json.load(f)

for t in tasks:
    if t['id'] == '$TASK_ID':
        print(json.dumps(t, indent=2, ensure_ascii=False))
        break
else:
    print(f"Task not found: $TASK_ID")
    exit(1)
PYTHON
