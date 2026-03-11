#!/bin/bash
set -e

TASKS_FILE="tasks/tasks.json"
NAME="${1:-}"
DESCRIPTION="${2:-}"

if [ -z "$NAME" ]; then
    echo "Usage: $0 <name> [description]"
    exit 1
fi

TASK_ID="task-$(date +%Y%m%d-%H%M%S)"
CREATED_AT=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

python3 << PYTHON
import json

task = {
    "id": "$TASK_ID",
    "name": "$NAME",
    "description": "$DESCRIPTION",
    "status": "pending",
    "created_at": "$CREATED_AT"
}

with open('$TASKS_FILE', 'r') as f:
    tasks = json.load(f)

tasks.append(task)

with open('$TASKS_FILE', 'w') as f:
    json.dump(tasks, f, indent=2)

print(f"Created task: $TASK_ID")
PYTHON
