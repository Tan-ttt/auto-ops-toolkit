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
# find命令查找$LOG_DIR目录下所有以.log结尾的文件，
# -mtime +$DAYS_COMPRESS表示查找修改时间超过7天的文件，
# -not -name "*.gz"排除已经压缩过的文件，结果通过管道传递给while循环逐行处理
find $LOG_DIR -name "*.log" -mtime +$DAYS_COMPRESS -not -name "*.gz" | while read file; do  
    echo "压缩: $file"
    gzip -f "$file"     #gzip命令用于压缩文件，-f表示强制压缩，即使目标文件已经存在也覆盖它
    mv "${file}.gz" $ARCHIVE_DIR/  
done

# 删除30天前的归档
find /backup/logs -name "*.gz" -mtime +$DAYS_DELETE -exec rm -f {} \;
echo "[$DATE] 清理完成，归档路径: $ARCHIVE_DIR"

# 统计磁盘释放情况
echo "当前磁盘状态:"  #
df -h /  #显示根目录的磁盘使用情况，-h以人类可读的格式显示（例如：1K、234M、2G等） 