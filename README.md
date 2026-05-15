# Linux服务器自动化运维脚本库

基于 Shell + Python + Ansible 构建的企业级自动化运维工具集，覆盖服务器巡检告警、日志生命周期管理、批量环境部署三大核心场景。

## 项目简介

在管理多台阿里云 ECS 服务器的过程中，传统手动巡检效率低、易遗漏，日志堆积导致磁盘告警频发，新服务器初始化配置耗时长且易出错。
本项目通过脚本化和自动化手段解决上述问题：  

- 手动巡检 → **定时自动巡检 + 钉钉实时告警**  
- 手动清理日志 → **自动压缩归档 + 超期删除**  
- 逐台配置服务器 →**Ansible 一键批量部署**

## 项目结构

```bash
root/ops-scripts
├── inspection/             
    ├── check_system.sh     # 系统巡检主脚本（CPU / 内存 / 磁盘）
    ├── alert.sh            # 钉钉 Webhook 告警推送
├── cleanup/                 
    ├── log_cleanup.sh      # 日志清理+归档脚本
    ├── log_archive.sh      # 手动归档工具
├── ansible/                
    ├── inventory.ini       # 受管主机清单
    ├── deploy_nginx.yml    # Nginx 批量部署 Playbook
    ├── deploy_mysql.yml    # MySQL 批量部署 Playbook
├── log/             
    ├── inspection.log      # 巡检记录
└── README.md
└── INSTALL.md              #安装与踩坑
```

## 功能模块

**1. 服务器巡检告警 inspection/**  
自动检测服务器关键指标，超出阈值立即推送钉钉告警  
**告警样例（钉钉）：**

![钉钉告警](./images/dingtalk-ansible-alarm-snapshot.png)

```bash
# 手动运行
bash inspection/check_system.sh 
```

**2. 日志自动清理归档 cleanup/**  
按生命周期自动管理 /var/log 下的日志文件：  
日志文件  
  ├── 0 ~ 7天     → 保留原文件  
  ├── 7 ~ 30天    → 自动 gzip 压缩 + 移入 /backup/logs/YYYYMM/  
  └── 30天以上    → 自动删除  

```bash
# 手动运行
bash cleanup/log_cleanup.sh 
```

**3. Ansible 批量自动化部署 ansible/**  
通过 Playbook 实现多台服务器环境的标准化一键部署。  
**部署 Nginx**

```bash
ansible-playbook -i ansible/inventory.ini ansible/deploy_nginx.yml 
```

**部署 MySQL**

```bash
ansible-playbook -i ansible/inventory.ini ansible/deploy_mysql.yml 
```

**执行结果示例：**

```text
managed-node : ok=7 changed=5 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0  
managed-node : ok=5 changed=0 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0
```

**4. Crontab 定时任务**  

```bash
# 每天 08:00 执行服务器巡检
0 8 * * * /bin/bash /root/ops-scripts/inspection/check_system.sh

# 每周日 02:00 执行日志清理
0 2 * * 0 /bin/bash /root/ops-scripts/cleanup/log_cleanup.sh
```

## 快速开始

1. 克隆仓库
2. 配置 `alert.sh` 中的钉钉 Webhook
3. 配置 Ansible主机清单`inventory.ini` 中的被控节点 IP
4. 执行巡检：`bash inspection/check_system.sh`
5. 执行部署：`ansible-playbook -i ansible/inventory.ini ansible/deploy_nginx.yml`

## 技术栈

- **Shell(Bash)**——系统指标采集、告警逻辑
- **Ansible**——多服务器配置管理与批量部署
- **Crontab**——定时任务调度
- **钉钉机器人 Webhook**——实时告警通知
- **至少阿里云2台ECS**— 云服务器基础设施，模拟多服务器场景
  - control-node：写脚本，跑Ansible的机器
  - managed -node：模拟业务服务器，被Ansible管理

## 更多文档

- [安装与踩坑记录](./INSTALL.md)
