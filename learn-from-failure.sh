#!/bin/bash
# learn-from-failure.sh - 从失败中学习并调整 prompt

set -e

TASK_ID="$1"
FAILURE_REASON="$2"
ORIGINAL_PROMPT="$3"

if [ -z "$TASK_ID" ] || [ -z "$FAILURE_REASON" ]; then
    echo "Usage: $0 <task-id> <failure-reason> [original-prompt]"
    exit 1
fi

PATTERNS_FILE="patterns/failure-patterns.json"

# 确保 patterns 目录存在
mkdir -p patterns

# 初始化 patterns 文件
if [ ! -f "$PATTERNS_FILE" ]; then
    echo '{"patterns": []}' > "$PATTERNS_FILE"
fi

# 分析失败原因并生成改进的 prompt
IMPROVED_PROMPT=$(python3 -c "
import json
import sys

failure_reason = '$FAILURE_REASON'
original_prompt = '$ORIGINAL_PROMPT' or 'No original prompt provided'

# 简单的原因分析和改进策略
improved = original_prompt

if 'not found' in failure_reason.lower() or 'cannot find' in failure_reason.lower():
    improved = original_prompt + '\n\nNote: Some files were not found. Check the exact file paths before implementing.'
elif 'api' in failure_reason.lower() or 'error' in failure_reason.lower():
    improved = original_prompt + '\n\nNote: There was an API error. Make sure to handle errors properly and check API documentation.'
elif 'permission' in failure_reason.lower() or 'denied' in failure_reason.lower():
    improved = original_prompt + '\n\nNote: Permission issue detected. Check file permissions before proceeding.'
else:
    improved = original_prompt + '\n\nNote: Previous attempt failed. Review the error carefully and try a different approach.'

print(improved)
")

# 记录到学习库
python3 -c "
import json
from datetime import datetime

pattern = {
    'task_id': '$TASK_ID',
    'failure_reason': '$FAILURE_REASON',
    'original_prompt': '$ORIGINAL_PROMPT',
    'improved_prompt': '''$IMPROVED_PROMPT''',
    'timestamp': datetime.utcnow().isoformat() + 'Z'
}

try:
    with open('$PATTERNS_FILE', 'r') as f:
        data = json.load(f)
except:
    data = {'patterns': []}

data['patterns'].append(pattern)

with open('$PATTERNS_FILE', 'w') as f:
    json.dump(data, f, indent=2)

print('Pattern recorded successfully')
"

echo "Improved prompt:"
echo "$IMPROVED_PROMPT"
