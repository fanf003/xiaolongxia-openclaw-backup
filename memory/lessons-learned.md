# 经验教训记录

## 2026-04-06

### Notion API 操作

**错误：** 把数据库误认为普通页面

**详情：**
- 于sir的"技术日志"是一个 **Database（数据库）**
- 我一开始按普通页面处理，导致 404 错误
- 正确做法：
  - 数据库 → `parent: { database_id: "xxx" }` + 需要 `properties` 字段
  - 普通页面 → `parent: { page_id: "xxx" }`

**如何识别：**
- 页面 URL 里有 `?v=` 参数的是数据库视图
- 页面顶部有表格/看板/列表切换的是数据库
- 分享时显示 "Add connections" 的是数据库

**提醒：** 以后操作 Notion 前，先确认目标是数据库还是普通页面！

## 2026-04-07

### Notion 同步脚本问题

**错误：** 同步到 Notion 时只有标题没有内容

**原因：**
- 脚本提取多行对话内容时逻辑不完善
- 只读取了对话的第一行，后面的内容丢失了
- 特别是 MiniMax 模型的长回答，多行格式处理不当

**解决方案：**
- 手动构建完整的 JSON 内容确保不丢失
- 或者逐行读取并合并同一说话人的连续内容
- 关键：遇到空行或新说话人时才结束当前内容块

**提醒：** 
- 同步后必须检查 Notion 页面内容是否完整
- 如果发现只有标题没有内容，立即重新同步
- 复杂内容建议手动构建 JSON 确保准确性

## 2026-04-07

### PubMed 文献搜索工作流程

**于sir的需求：**
- 用中文提出搜索请求
- 我翻译成英文关键词
- 搜索 PubMed 等医学数据库
- 返回：全文链接 + 中文摘要

**工作流程：**
1. **接收中文** → "搜索麻醉治疗睡眠障碍"
2. **翻译关键词** → "anesthesia sleep disorder treatment"
3. **调用 PubMed API** → 使用 eutils 搜索
4. **获取文献信息** → 标题、期刊、作者、摘要
5. **翻译摘要** → 完整中文翻译
6. **返回结果** → 链接 + 中文摘要

**工具配置：**
- 脚本位置：`/root/.openclaw/workspace/scripts/pubmed-search.sh`
- API：PubMed E-utilities（免费，每秒3次限制）
- 支持：PubMed、PMC、期刊官网

**使用示例：**
| 中文请求 | 英文搜索 | 返回 |
|---------|---------|------|
| 搜索麻醉治疗睡眠障碍 | anesthesia sleep disorder treatment | 文献列表+中文摘要 |
| 搜索右美托咪定失眠 | dexmedetomidine insomnia | 文献列表+中文摘要 |
| 推荐两篇文献 | 自动选择最相关 | 全文链接+中文摘要 |

**注意事项：**
- 部分网站（PubMed、PMC）可能被网络策略阻止
- 可通过 API 获取摘要，但全文可能需要手动访问
- 摘要翻译由我完成，确保准确性

## 2026-04-07

### Notion 批量添加内容成功方法

**场景：** 页面内容太长，需要分批添加

**成功方法：**
1. **先创建空页面** - 只包含基本属性（Name、Timestamp、类型）
2. **使用 PATCH /blocks/{page_id}/children** - 分批添加内容块
3. **每批控制大小** - 避免请求体过大
4. **使用 code 块** - 命令和代码用 code 类型，格式清晰
5. **使用 callout** - 重要提示用 callout，醒目

**API 调用示例：**
```bash
curl -X PATCH "https://api.notion.com/v1/blocks/$PAGE_ID/children" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -H "Notion-Version: 2022-06-28" \
  -d '{
    "children": [
      {"object":"block","type":"heading_2","heading_2":{"rich_text":[{"text":{"content":"标题"}}]}},
      {"object":"block","type":"code","code":{"rich_text":[{"text":{"content":"代码内容"}}],"language":"bash"}},
      {"object":"block","type":"callout","callout":{"rich_text":[{"text":{"content":"提示内容"}}],"icon":{"emoji":"💡"},"color":"blue_background"}}
    ]
  }'
```

**内容块类型：**
- `heading_1/2/3` - 各级标题
- `paragraph` - 普通段落
- `bulleted_list_item` - 无序列表
- `code` - 代码块（带 language）
- `callout` - 提示框（带 icon 和 color）
- `divider` - 分隔线

**注意事项：**
- 不要一次添加太多内容块，分批处理
- JSON 中的特殊字符需要转义
- 可以用 grep -c 检查返回结果确认成功

---

*记录时间: 2026-04-06 23:26 (北京时间)*
*更新时间: 2026-04-07 12:00 (北京时间)*
