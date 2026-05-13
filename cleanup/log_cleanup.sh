#!/bin/bash
# ============================================
# 日志自动清理脚本
# 策略：超过7天的日志压缩归档，超过30天的删除
# ============================================

LOG_DIR="/var/log"
ARCHIVE_DIR="/backup/logs/$(date +%Y%m)"
DAYS_COMPRESS=7    # 超过7天压缩
DAYS_DELETE=30     # 超过30天删除

DATE=$(date '+%Y-%m-%d %H:%M:%S')

echo "[$DATE] 开始日志清理..."

# 创建归档目录
mkdir -p $ARCHIVE_DIR

# 压缩7天前的.log文件
find $LOG_DIR -name "*.log" -mtime +$DAYS_COMPRESS -not -name "*.gz" | while read file; do
    echo "压缩: $file"
    gzip -f "$file"
    mv "${file}.gz" $ARCHIVE_DIR/
done

# 删除30天前的归档
find /backup/logs -name "*.gz" -mtime +$DAYS_DELETE -exec rm -f {} \;
echo "[$DATE] 清理完成，归档路径: $ARCHIVE_DIR"

# 统计磁盘释放情况
echo "当前磁盘状态:"
df -h /