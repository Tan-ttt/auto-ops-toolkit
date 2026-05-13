#!/bin/bash
# ============================================
# 服务器巡检脚本 v1.0
# 作者：Tan
# 功能：检测CPU/内存/磁盘，超阈值记录告警
# ============================================

LOG_FILE="/root/ops-scripts/logs/inspection.log"
DATE=$(date '+%Y-%m-%d %H:%M:%S')
HOSTNAME=$(hostname)

# 告警阈值
CPU_THRESHOLD=80
MEM_THRESHOLD=85
DISK_THRESHOLD=90

source /root/ops-scripts/inspection/alert.sh

# 日志函数
log() {
    echo "[$DATE] [$HOSTNAME] $1" | tee -a $LOG_FILE
}

# ---- 检测CPU ----
check_cpu() {
    # 取CPU使用率（取5秒平均值更准确）
    CPU_IDLE=$(top -bn2 | grep "Cpu(s)" | tail -1 | awk '{print $8}' | cut -d'.' -f1)
    CPU_USAGE=$((100 - CPU_IDLE))
    
    if [ $CPU_USAGE -ge $CPU_THRESHOLD ]; then
        log "【告警】CPU使用率: ${CPU_USAGE}% 超过阈值${CPU_THRESHOLD}%"
        send_alert "CPU使用率: ${CPU_USAGE}% 超过阈值"
        return 1
    else
        log "【正常】CPU使用率: ${CPU_USAGE}%"
        return 0
    fi
}

# ---- 检测内存 ----
check_memory() {
    MEM_TOTAL=$(free -m | awk '/Mem:/{print $2}')
    MEM_USED=$(free -m | awk '/Mem:/{print $3}')
    MEM_USAGE=$((MEM_USED * 100 / MEM_TOTAL))
    
    if [ $MEM_USAGE -ge $MEM_THRESHOLD ]; then
        log "【告警】内存使用率: ${MEM_USAGE}% (${MEM_USED}MB/${MEM_TOTAL}MB) 超过阈值"
        send_alert "内存使用率: ${MEM_USAGE}% 超过阈值"
        return 1
    else
        log "【正常】内存使用率: ${MEM_USAGE}% (${MEM_USED}MB/${MEM_TOTAL}MB)"
        return 0
    fi
}

# ---- 检测磁盘 ----
check_disk() {
    # 检查所有挂载点
    df -h | grep -v tmpfs | grep -v Filesystem | while read line; do
        USAGE=$(echo $line | awk '{print $5}' | cut -d'%' -f1)
        MOUNT=$(echo $line | awk '{print $6}')
        
        if [ $USAGE -ge $DISK_THRESHOLD ]; then
            log "【告警】磁盘 $MOUNT 使用率: ${USAGE}% 超过阈值${DISK_THRESHOLD}%"
            send_alert "磁盘使用率: $MOUNT 使用率: ${USAGE}% 超过阈值"
        else
            log "【正常】磁盘 $MOUNT 使用率: ${USAGE}%"
        fi
    done
}

# ---- 主流程 ----
log "========== 开始巡检 =========="
check_cpu
check_memory
check_disk
log "========== 巡检完成 =========="