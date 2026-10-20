# 上机考试管理系统 · Linux 部署指南

适用环境：Ubuntu / Debian / CentOS / Rocky Linux 等。
本项目技术栈：Spring MVC 4 + Hibernate 4 + MySQL 8 + Tomcat **9**（javax.servlet）。
**不要使用 Tomcat 10/11**（它们已改为 jakarta.servlet，本项目的 Spring 4 / JSP 无法直接运行）。

---

## 0. 推荐软件版本

| 软件 | 推荐版本 | 说明 |
|---|---|---|
| JDK | OpenJDK 8 / 11（17 可用，需 add-opens） | 项目 class 为 Java 7 目标，向下兼容 |
| Tomcat | **9.0.x** | 必须是 javax.servlet 版本 |
| MySQL | 8.0.x | 驱动为 mysql-connector-java-8.0.30 |
| OS | Ubuntu 20.04/22.04 或 CentOS 7/8 | 内存建议 ≥2GB |

---

## 1. 安装基础软件

### Ubuntu / Debian
```bash
sudo apt update
sudo apt install -y openjdk-11-jdk mysql-server unzip curl
# 安装 Tomcat 9（如果系统源没有，可直接下载官方 tar.gz）
# 官方: https://tomcat.apache.org/download-90.cgi
```

### CentOS / Rocky
```bash
sudo dnf install -y java-11-openjdk java-11-openjdk-devel mysql-server unzip curl
```

Tomcat 9 手动安装示例：
```bash
sudo mkdir -p /opt/tomcat9
sudo tar -xzf apache-tomcat-9.0.xx.tar.gz -C /opt/tomcat9 --strip-components=1
sudo useradd -r -m -s /bin/false tomcat || true
sudo chown -R tomcat:tomcat /opt/tomcat9
```

---

## 2. 初始化 MySQL

```bash
sudo systemctl enable --now mysqld    # CentOS
# 或 sudo systemctl enable --now mysql  # Ubuntu

# 首次设置 root 密码（如需要）
# sudo mysql_secure_installation
```

导入建库脚本（**必须指定 utf8mb4，否则中文会乱码**）：
```bash
cd exam-linux
mysql --host=127.0.0.1 --user=root --password --default-character-set=utf8mb4 < sql/init-db.sql
```

脚本会创建：
- 数据库 `exam`
- 应用账号 `exam` / `123456`（可在 sql/init-db.sql 中修改）
- 7 张表 + 初始管理员/教师账号 + 系统配置

如果数据库不在本机（例如在 `192.168.100.128`）：
1. 修改 MySQL 配置 `bind-address = 0.0.0.0`（或对应内网 IP）；
2. 创建远程账号：
   ```sql
   CREATE USER 'exam'@'%' IDENTIFIED BY '123456';
   GRANT ALL PRIVILEGES ON exam.* TO 'exam'@'%';
   FLUSH PRIVILEGES;
   ```
3. 放行防火墙 3306 端口。

---

## 3. 部署 Web 应用

假设解压目录为 `/opt/exam-linux`，Tomcat 为 `/opt/tomcat9`。

### 方式 A：一键脚本（推荐）
```bash
cd /opt/exam-linux
chmod +x linux-deploy.sh
sudo TOMCAT_HOME=/opt/tomcat9 TOMCAT_USER=tomcat DATA_DIR=/opt/examdata ./linux-deploy.sh
```
脚本会：
- 停止 Tomcat；
- 备份旧 `webapps/exam`；
- 复制新的 `exam` 应用；
- 生成 `app.properties`（默认连接 127.0.0.1:3306/exam）；
- 创建并授权 `/opt/examdata`；
- 清除 JSP 缓存；
- 生成 `setenv.sh`（UTF-8，JDK9+ 自动加 add-opens）；
- 启动 Tomcat 并检查 `http://127.0.0.1:8080/exam/login`。

可覆盖的环境变量：
```bash
DB_HOST=192.168.100.128 DB_PORT=3306 DB_NAME=exam DB_USER=exam DB_PASS=123456 \
TOMCAT_USER=tomcat DATA_DIR=/opt/examdata \
sudo -E ./linux-deploy.sh /opt/tomcat9
```
> `INIT_DB=1` 时脚本会询问是否重建数据库（会删除原数据），一般请手动执行 sql 更安全。

### 方式 B：手工部署
```bash
sudo systemctl stop tomcat9 2>/dev/null || sudo /opt/tomcat9/bin/shutdown.sh

# 备份旧应用
sudo mv /opt/tomcat9/webapps/exam /opt/tomcat9/webapps/exam.bak_$(date +%s) 2>/dev/null || true

# 复制应用
sudo cp -r /opt/exam-linux/exam /opt/tomcat9/webapps/exam
sudo chown -R tomcat:tomcat /opt/tomcat9/webapps/exam

# 创建数据目录
sudo mkdir -p /opt/examdata
sudo chown -R tomcat:tomcat /opt/examdata

# 清除 JSP 缓存
sudo rm -rf /opt/tomcat9/work/Catalina/localhost/exam

sudo /opt/tomcat9/bin/startup.sh
```

---

## 4. 修改数据库连接

编辑：
```bash
sudo vi /opt/tomcat9/webapps/exam/WEB-INF/classes/app.properties
```

内容示例（本机数据库）：
```properties
jdbc.driver=com.mysql.cj.jdbc.Driver
jdbc.url=jdbc:mysql://127.0.0.1:3306/exam?useUnicode=true&characterEncoding=UTF-8&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Shanghai&connectionCollation=utf8mb4_general_ci
jdbc.username=exam
jdbc.password=123456
data.dir=/opt/examdata
```

如果数据库在虚拟机 `192.168.100.128`，把 `127.0.0.1` 改成 `192.168.100.128` 即可。

**data.dir 必须可写**（Tomcat 用户），否则上传试卷/答案、打包下载会报权限错误。

---

## 5. 启动与访问

```bash
sudo systemctl start tomcat9     # 系统服务
# 或 /opt/tomcat9/bin/startup.sh
sudo systemctl status tomcat9
```

浏览器访问：
```
http://<服务器IP>:8080/exam/
```

默认账号：
| 角色 | 用户名 | 口令 |
|---|---|---|
| 管理员 | admin | admin123 |
| 教师 | t001 | 123456 |

放行防火墙：
```bash
sudo firewall-cmd --permanent --add-port=8080/tcp && sudo firewall-cmd --reload   # CentOS
sudo ufw allow 8080/tcp                                                          # Ubuntu
```

---

## 6. systemd 服务（可选）

`/etc/systemd/system/tomcat9.service`：
```ini
[Unit]
Description=Apache Tomcat 9
After=network.target

[Service]
Type=forking
User=tomcat
Group=tomcat
Environment="JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64"
Environment="CATALINA_HOME=/opt/tomcat9"
Environment="CATALINA_BASE=/opt/tomcat9"
Environment="CATALINA_PID=/opt/tomcat9/temp/tomcat.pid"
ExecStart=/opt/tomcat9/bin/startup.sh
ExecStop=/opt/tomcat9/bin/shutdown.sh
Restart=on-failure

[Install]
WantedBy=multi-user.target
```
```bash
sudo systemctl daemon-reload
sudo systemctl enable --now tomcat9
```

---

## 7. JDK 17 额外配置（使用 JDK 8/11 可跳过）

Hibernate 4.3 / CGLIB 在 JDK 17 下需要开放模块访问。编辑 `bin/setenv.sh`：
```bash
export CATALINA_OPTS="$CATALINA_OPTS -Dfile.encoding=UTF-8 \
 --add-opens=java.base/java.lang=ALL-UNNAMED \
 --add-opens=java.base/java.lang.invoke=ALL-UNNAMED \
 --add-opens=java.base/java.lang.reflect=ALL-UNNAMED \
 --add-opens=java.base/java.io=ALL-UNNAMED \
 --add-opens=java.base/java.util=ALL-UNNAMED \
 --add-opens=java.base/java.util.concurrent=ALL-UNNAMED \
 --add-opens=java.rmi/sun.rmi.transport=ALL-UNNAMED"
```

---

## 8. 验证清单

```bash
curl -I http://127.0.0.1:8080/exam/login     # 期望 200
```

- [ ] 登录页正常显示、中文无乱码
- [ ] `admin/admin123` 能进入管理员主控台
- [ ] 教师账号页显示 `系统管理员 / 王老师 / 李老师`
- [ ] `t001/123456` 能登录并看到考试
- [ ] 新建考试页面表单对齐
- [ ] 上传试卷/学生答案成功（检查 `/opt/examdata` 权限）

---

## 9. 常见问题

| 现象 | 排查 |
|---|---|
| 404 / 空白 | 确认应用目录名是 `webapps/exam`，访问 `/exam/`；查看 `logs/catalina.out` |
| 登录报 Could not open Hibernate Session | 确认 `WEB-INF/lib` 中只有 mysql-connector 8.0.30；JDBC URL 带 `serverTimezone`、`allowPublicKeyRetrieval=true`；MySQL 已启动 |
| 中文乱码 | 用 `--default-character-set=utf8mb4` 重新导入 SQL；确认 `LANG=*.UTF-8`；JDBC URL 使用 `characterEncoding=UTF-8` |
| 上传/打包报权限错误 | `chown -R tomcat:tomcat /opt/examdata` |
| JDK17 报 InaccessibleObjectException | 按第 7 节添加 `--add-opens`，或改用 JDK 8/11 |
| Tomcat 10 启动后 404/ClassNotFound | 本项目只支持 Tomcat 9（javax.servlet），请换 Tomcat 9 |
| SELinux 阻止访问 | `setsebool -P httpd_can_network_connect 1`（CentOS），或临时 `setenforce 0` 验证 |

---

## 10. 更新版本

```bash
sudo systemctl stop tomcat9
sudo cp -r exam /opt/tomcat9/webapps/exam_new
sudo rm -rf /opt/tomcat9/webapps/exam
sudo mv /opt/tomcat9/webapps/exam_new /opt/tomcat9/webapps/exam
sudo rm -rf /opt/tomcat9/work/Catalina/localhost/exam
sudo systemctl start tomcat9
```
