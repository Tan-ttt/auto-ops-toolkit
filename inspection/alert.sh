#!/bin/bash
# 钉钉告警推送

WEBHOOK="https://oapi.dingtalk.com/robot/send?access_token=51e5635d3236e0de1077f0a60ab2de3790dc0b54f83c4f980627f98c7510ec5e"

send_alert() {
    local MESSAGE=$1    #local=局部变量，函数外不可见
    curl -s -X POST $WEBHOOK \  # -s=静默模式，不显示进度和错误信息，-X=指定请求方法为POST
        -H 'Content-Type: application/json' \   # -H=添加HTTP头，指定内容类型为JSON
        -d "{   #-d=指定请求体数据，使用JSON格式
            \"msgtype\": \"text\",  #消息类型为文本
            \"text\": { 
                \"content\": \"【服务器告警】\n主机: $(hostname)\n时间: $(date)\n内容: ${MESSAGE}\"
            }
        }"
}

# 调用示例：
# source /root/ops-scripts/inspection/alert.sh
# send_alert "CPU使用率超过80%"