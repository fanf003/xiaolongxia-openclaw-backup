#!/bin/bash

# Notion 同步脚本 - 将聊天记录同步到 Notion 数据库（支持多行内容）
NOTION_TOKEN="${NOTION_TOKEN:-}"
DATABASE_ID="32ea9fb3663f8107a640e3c25d08c01a"

FILE_PATH="${1:-/root/.openclaw/workspace/memory/chat-$(date +%Y-%m-%d).md}"
FILTER_MODE="all"
FILTER_VALUE=""

if [ "$2" = "--section" ] && [ -n "$3" ]; then
    FILTER_MODE="section"
    FILTER_VALUE="$3"
elif [ "$2" = "--keyword" ] && [ -n "$3" ]; then
    FILTER_MODE="keyword"
    FILTER_VALUE="$3"
fi

if [ ! -f "$FILE_PATH" ]; then
    echo "错误: 文件不存在: $FILE_PATH"
    exit 1
fi

TITLE=$(head -1 "$FILE_PATH" | sed 's/^# //')
DATE=$(date +%Y-%m-%d)

# 构建 blocks
BLOCKS='['
BLOCKS+='{"object":"block","type":"heading_1","heading_1":{"rich_text":[{"text":{"content":"🦞 小龙虾 vs 于sir"}}]}},'
BLOCKS+='{"object":"block","type":"paragraph","paragraph":{"rich_text":[{"text":{"content":"📅 日期: '$DATE'"}}]}},'
BLOCKS+='{"object":"block","type":"divider","divider":{}},'

# 提取指定段落
if [ "$FILTER_MODE" = "section" ]; then
    SECTION_NUM="$FILTER_VALUE"
    echo "正在提取第 $SECTION_NUM 段对话..."
    
    # 提取段落（从 ## 对话 X：到下一个 ## 或文件结束）
    awk "/^## 对话 $SECTION_NUM：/{found=1;next} /^## 对话 [0-9]+：/{found=0} found" "$FILE_PATH" > /tmp/section.txt
    
    if [ ! -s /tmp/section.txt ]; then
        awk "/^## 对话 $SECTION_NUM:/{found=1;next} /^## 对话 [0-9]+:/{found=0} found" "$FILE_PATH" > /tmp/section.txt
    fi
    
    echo "提取内容行数: $(wc -l < /tmp/section.txt)"
    
    # 解析对话（处理多行）
    CURRENT_SPEAKER=""
    CURRENT_CONTENT=""
    
    while IFS= read -r line || [ -n "$line" ]; do
        # 检测说话人
        if [[ "$line" =~ ^\*\*于sir[：:]\*\* ]]; then
            # 保存上一个说话人的内容
            if [ -n "$CURRENT_SPEAKER" ] && [ -n "$CURRENT_CONTENT" ]; then
                MSG_ESCAPED=$(echo "$CURRENT_CONTENT" | sed 's/\\/\\\\/g' | sed 's/"/\\"/g' | tr '\n' ' ' | sed 's/  */ /g' | cut -c1-2000)
                if [ "$CURRENT_SPEAKER" = "于sir" ]; then
                    BLOCKS+='{"object":"block","type":"callout","callout":{"rich_text":[{"text":{"content":"👤 '$MSG_ESCAPED'"}}],"icon":{"emoji":"👤"},"color":"blue_background"}},'
                else
                    BLOCKS+='{"object":"block","type":"callout","callout":{"rich_text":[{"text":{"content":"🦞 '$MSG_ESCAPED'"}}],"icon":{"emoji":"🦞"},"color":"green_background"}},'
                fi
            fi
            CURRENT_SPEAKER="于sir"
            CURRENT_CONTENT=$(echo "$line" | sed 's/^\*\*于sir[：:]\*\*//')
            
        elif [[ "$line" =~ ^\*\*小龙虾[：:]\*\* ]]; then
            # 保存上一个说话人的内容
            if [ -n "$CURRENT_SPEAKER" ] && [ -n "$CURRENT_CONTENT" ]; then
                MSG_ESCAPED=$(echo "$CURRENT_CONTENT" | sed 's/\\/\\\\/g' | sed 's/"/\\"/g' | tr '\n' ' ' | sed 's/  */ /g' | cut -c1-2000)
                if [ "$CURRENT_SPEAKER" = "于sir" ]; then
                    BLOCKS+='{"object":"block","type":"callout","callout":{"rich_text":[{"text":{"content":"👤 '$MSG_ESCAPED'"}}],"icon":{"emoji":"👤"},"color":"blue_background"}},'
                else
                    BLOCKS+='{"object":"block","type":"callout","callout":{"rich_text":[{"text":{"content":"🦞 '$MSG_ESCAPED'"}}],"icon":{"emoji":"🦞"},"color":"green_background"}},'
                fi
            fi
            CURRENT_SPEAKER="小龙虾"
            CURRENT_CONTENT=$(echo "$line" | sed 's/^\*\*小龙虾[：:]\*\*//')
            
        elif [ -n "$CURRENT_SPEAKER" ] && [ -n "$line" ] && [[ ! "$line" =~ ^--- ]]; then
            # 继续当前说话人的内容
            CURRENT_CONTENT+=" $line"
        fi
    done < /tmp/section.txt
    
    # 保存最后一个说话人的内容
    if [ -n "$CURRENT_SPEAKER" ] && [ -n "$CURRENT_CONTENT" ]; then
        MSG_ESCAPED=$(echo "$CURRENT_CONTENT" | sed 's/\\/\\\\/g' | sed 's/"/\\"/g' | tr '\n' ' ' | sed 's/  */ /g' | cut -c1-2000)
        if [ "$CURRENT_SPEAKER" = "于sir" ]; then
            BLOCKS+='{"object":"block","type":"callout","callout":{"rich_text":[{"text":{"content":"👤 '$MSG_ESCAPED'"}}],"icon":{"emoji":"👤"},"color":"blue_background"}},'
        else
            BLOCKS+='{"object":"block","type":"callout","callout":{"rich_text":[{"text":{"content":"🦞 '$MSG_ESCAPED'"}}],"icon":{"emoji":"🦞"},"color":"green_background"}},'
        fi
    fi
    
    TITLE="${TITLE} - 对话${SECTION_NUM}"
fi

BLOCKS+='{"object":"block","type":"divider","divider":{}}'
BLOCKS+=']'

# 检查是否有内容
if [ "$BLOCKS" = '[{"object":"block","type":"heading_1","heading_1":{"rich_text":[{"text":{"content":"🦞 小龙虾 vs 于sir"}}]}},{"object":"block","type":"paragraph","paragraph":{"rich_text":[{"text":{"content":"📅 日期: '$DATE'"}}]}},{"object":"block","type":"divider","divider":{}},{"object":"block","type":"divider","divider":{}}' ]; then
    echo "警告: 没有提取到任何对话内容！"
    exit 1
fi

# 创建页面
curl -X POST https://api.notion.com/v1/pages \
  -H "Authorization: Bearer $NOTION_TOKEN" \
  -H "Content-Type: application/json" \
  -H "Notion-Version: 2022-06-28" \
  -d "{
    \"parent\": { \"database_id\": \"$DATABASE_ID\" },
    \"properties\": {
      \"Name\": { \"title\": [{ \"text\": { \"content\": \"$TITLE\" } }] },
      \"Timestamp\": { \"date\": { \"start\": \"$DATE\" } },
      \"类型\": { \"select\": { \"name\": \"Configuration\" } }
    },
    \"children\": $BLOCKS
  }"

echo ""
echo "同步完成!"
