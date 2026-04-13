#!/bin/bash

# 创建合并的 OpenClaw 指南页面

NOTION_TOKEN="${NOTION_TOKEN:-}"
DATABASE_ID="32ea9fb3663f8107a640e3c25d08c01a"

# 创建页面
curl -X POST https://api.notion.com/v1/pages \
  -H "Authorization: Bearer $NOTION_TOKEN" \
  -H "Content-Type: application/json" \
  -H "Notion-Version: 2022-06-28" \
  -d "{
    \"parent\": { \"database_id\": \"$DATABASE_ID\" },
    \"properties\": {
      \"Name\": { \"title\": [{ \"text\": { \"content\": \"🦞 OpenClaw 完整指南（含原内容）\" } }] },
      \"Timestamp\": { \"date\": { \"start\": \"2026-04-07\" } },
      \"类型\": { \"select\": { \"name\": \"Configuration\" } }
    }
  }"
