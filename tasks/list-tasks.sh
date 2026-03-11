#!/bin/bash

TASKS_FILE="tasks/tasks.json"

python3 << PYTHON
import json

with open('$TASKS_FILE', 'r') as f:
    tasks = json.load(f)

if not tasks:
    print("No tasks found")
    exit(0)

print(f"{'ID':<25} {'NAME':<30} {'STATUS':<12} {'CREATED'}")
print("-" * 80)
for t in tasks:
    print(f"{t.get('id',''):<25} {t.get('name',''):<30} {t.get('status',''):<12} {t.get('created_at','')[:19]}")
PYTHON
