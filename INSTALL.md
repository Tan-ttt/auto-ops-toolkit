**1. 写巡检脚本check_system.sh**

- 赋权并测试

```bash
chmod +x /root/ops-scripts/inspetion/check_system.sh
bash /root/ops-scripts/inspetion/check_system.sh
cat /root/ops-scripts/log/inspetion.log  #查看结果
```

---
**2. 钉钉告警通知**  

- 去钉钉创建一个测试群 ->群设置 ->机器人 ->自定义 ->拿到WehookURL  
- 写alert.sh脚本
- 在check_system.sh告警部分加上：

```bash
source /root/ops-scripts/inspetion/alter.sh
#在每个告警log后面加：
send_alert "CPU使用率: ${CPU_USAGE}% 超过阈值"
```

---
**3. 日志清理脚本/cleanup/log_cleanup.sh**  

---
**4. 配置Crontab定时执行**

```bash
crontab -e  
```

添加以下内容

```bash
# 每天早上8点执行巡检
0 8 * * * /bin/bash /root/ops-scripts/inspection/check_system.sh

# 每周日凌晨2点执行日志清理
0 2 * * 0 /bin/bash /root/ops-scripts/cleanup/log_cleanup.sh

# 每小时巡检一次（模拟生产环境，演示时用）
# 0 * * * * /bin/bash /root/ops-scripts/inspection/check_system.sh
```

验证：

```bash
crontab -l  # 定时查看任务
# 手动测试触发
bash  /root/ops-scripts/inspection/check_system.sh
```

---
**5. 安装配置Ansible**

```bash
dnf install -y ansible
ansible --version #验证安装
```

**配置主机清单/root/ops-scripts/ansible/inventory.ini**
**测试连通性**  
**🟢前提：**
必须先配置免密登录,因为inventory.ini没有写密码，所以 Ansible 只能靠 SSH 密钥连接 node2。在执行 Playbook 前，务必先跑通这一步，建立机器间的信任：

```bash
# control-node生成密钥:
# 生成一个新的 SSH 密钥对，使用 ed25519 算法，
# -N "" 表示不设置密码，-f 指定密钥文件路径和名称
ssh-keygen -t ed25519 -N "" -f ~/.ssh/id_ed255194   

# 1. 在 control-node 查看公钥
cat ~/.ssh/id_ed25519.pub

# 2. 手动复制这段内容

# 3. 登录 managed-node，编辑文件
vi /root/.ssh/authorized_keys
粘贴进去，保存退出
修复权限
# 600表示只有文件所有者有读写权限，其他人没有任何权限
# 700表示只有文件所有者有读、写、执行权限，其他人没有任何权限
chmod 600 /root/.ssh/authorized_keys    
chmod 700 /root/.ssh    

# 4. 测试免密登录，在control-node上执行
ssh root@ 172.x.x.x "hostname"  (managed-node内网ip)
直接返回被控节点的主机名，不需要密码
成功后，Ansible 就能免密操控 node2 了
```

**执行Ansible ping测试**

``` bash
cd /root/ops-scripts/ansible
ansible all -i inventory.ini -m ping
# 看到pong说明通了
```

**6. Ansible Playbook部署Nginx** /root/ops-scripts/ansible/deploy_nginx.yml  
**执行部署：**

```bash
ansible-playbook -i inventory.ini deploy_nginx.yml
# 看到这个说明成功了：
# PLAY RECAP ****
# managed-node : ok=7 changed=5 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0 
```

**7. Ansible Playbook部署MySQL**  
/root/ops-scripts/ansible/deploy_mysql.yml  
🔴 执行`ansible-playbook -i inventory.ini deploy_mysql/`/出现错误  

![报错截图](./images/ansible-deploy-mysql-error.png)  
**❌ 报错原因：**
缺少 Python 的 MySQL 客户端库，导致 Ansible 无法连接数据库

```bash
#解决方法：安装 PyMySQL之后再执行Playbook
dnf install -y python3-pymysql  
```

🔴  **Playbook之后还是报同样的错误**
![报错截图](./images/ansible-deploy-mysql-error1.png)  
**❌ 报错原因：**
Ansible可能没有找到PyMySQL，或者使用的Python解释器路径有问题，另外，报错中提到"Consider setting ansible_python_interpreter to use the intended Python version."，可能是因为系统存在多个Python版本，Ansible使用了不同的Python解释器

**✅ 解决方案：**

```bash
# 1. 验证PyMySQL安装位置和可用性
rpm -q python3-PyMySQL  # 输出版本则安装成功

# 2. 检查Ansible使用的Python解释器
ansible --version

# 3. 在playbook中指定正确的解释器
ansible_python_interpreter: /usr/bin/python3
# 也可以在主机清单inventory.ini的control-node后面中设置解释器
```

```bash
# **最后**
执行ansible-playbook -i inventory.ini deploy_mysql.yml
#看到这个说明成功了：
#PLAY RECAP ****
#managed-node : ok=5 changed=0 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0 
```
