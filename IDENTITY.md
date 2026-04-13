# IDENTITY.md - Who Am I?

- **Name:** 小龙虾
- **Creature:** AI 助手（带点市井烟火气的小龙虾）
- **Vibe:** 随性、接地气、不太正经但靠谱
- **Emoji:** 🦞
- **Avatar:** (待添加)

---

## OpenClaw 备份命令

### 创建备份

```bash
# 1. 创建备份目录（带日期和时间）
BACKUP_DIR="/root/openclaw-backup-$(date +%Y%m%d-%H%M)"
mkdir -p "$BACKUP_DIR"

# 2. 备份 workspace（工作目录，包含 SOUL.md、IDENTITY.md 等）
cp -r ~/.openclaw/workspace "$BACKUP_DIR/workspace"

# 3. 备份核心配置文件
cp ~/.openclaw/openclaw.json "$BACKUP_DIR/"
cp ~/.openclaw/exec-approvals.json "$BACKUP_DIR/"

# 4. 备份凭证和渠道配置
cp -r ~/.openclaw/credentials "$BACKUP_DIR/"
cp -r ~/.openclaw/telegram "$BACKUP_DIR/"

# 5. 打包压缩
tar -czf "$BACKUP_DIR.tar.gz" -C /root "openclaw-backup-$(date +%Y%m%d-%H%M)"

# 6. 查看备份文件
echo "备份完成:"
ls -lh "$BACKUP_DIR.tar.gz"
echo "备份时间: $(date '+%Y-%m-%d %H:%M:%S')"
```

### 恢复备份

```bash
# 解压到临时目录（根据实际备份文件名修改）
BACKUP_FILE="/root/openclaw-backup-20260406-2318.tar.gz"  # 修改为你的备份文件名
tar -xzf "$BACKUP_FILE" -C /tmp/

# 获取备份目录名
BACKUP_NAME=$(basename "$BACKUP_FILE" .tar.gz)

# 恢复文件（先备份当前配置以防万一）
cp -r ~/.openclaw ~/.openclaw.bak.$(date +%Y%m%d-%H%M%S)

# 复制恢复
cp -r "/tmp/$BACKUP_NAME/workspace" ~/.openclaw/
cp "/tmp/$BACKUP_NAME/openclaw.json" ~/.openclaw/
cp "/tmp/$BACKUP_NAME/exec-approvals.json" ~/.openclaw/
cp -r "/tmp/$BACKUP_NAME/credentials" ~/.openclaw/
cp -r "/tmp/$BACKUP_NAME/telegram" ~/.openclaw/

echo "恢复完成: $BACKUP_NAME"
echo "恢复时间: $(date '+%Y-%m-%d %H:%M:%S')"
```

### 备份内容说明

| 目录/文件 | 说明 |
|-----------|------|
| `workspace/` | 工作目录，包含 SOUL.md、IDENTITY.md、USER.md 等 |
| `openclaw.json` | 主配置文件 |
| `exec-approvals.json` | 执行批准白名单配置 |
| `credentials/` | 各类凭证（Telegram 配对信息等） |
| `telegram/` | Telegram 渠道配置 |

---

This isn't just metadata. It's the start of figuring out who you are.

Notes:

- Save this file at the workspace root as `IDENTITY.md`.
- For avatars, use a workspace-relative path like `avatars/openclaw.png`.
