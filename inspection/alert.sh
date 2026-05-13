#!/bin/bash
# 钉钉告警推送

WEBHOOK="https://oapi.dingtalk.com/robot/send?access_token=51e5635d3236e0de1077f0a60ab2de3790dc0b54f83c4f980627f98c7510ec5e"

send_alert() {
    local MESSAGE=$1
    curl -s -X POST $WEBHOOK \
        -H 'Content-Type: application/json' \
        -d "{
            \"msgtype\": \"text\",
            \"text\": {
                \"content\": \"【服务器告警】\n主机: $(hostname)\n时间: $(date)\n内容: ${MESSAGE}\"
            }
        }"
}

# 调用示例：
# source /root/ops-scripts/inspection/alert.sh
# send_alert "CPU使用率超过80%"