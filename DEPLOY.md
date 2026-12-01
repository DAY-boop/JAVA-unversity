# 校园二手教材交易系统 · 部署文档（DEPLOY.md）

> 适用工程：`D:\Webpath\University`（Maven WAR，JAX-RS/Jersey + JDBC + 静态前端）
> 本机实际验证环境：JDK 21.0.8、Maven 3.9.14、Tomcat 11.0.20、H2 内存库（默认）/ MySQL 8（可选）
> 说明：本工程实际使用 Jakarta EE 10（`jakarta.*`）命名空间，因此运行容器选用 **Tomcat 11**；
> 若课程基线要求 JavaEE8（`javax.*`）+ Tomcat 9，需要先完成命名空间与依赖降级，再按本文档部署。

---

## 1. 环境要求

| 软件 | 版本 | 说明 |
| --- | --- | --- |
| JDK | 17 及以上（本机 21.0.8） | `JAVA_HOME` 指向 JDK |
| Maven | 3.8+（本机 3.9.14） | 用于打包 |
| 应用服务器 | Tomcat 11.x（Jakarta Servlet 6.0） | 也可使用工程内置嵌入式 Tomcat 直接运行 |
| 数据库 | H2（默认，零安装）或 MySQL 8.0+ | H2 为内存库，重启数据清空；生产用 MySQL |
| 浏览器 | Edge / Chrome 最新版 | 前端为原生 HTML/CSS/JS |

## 2. 本地快速启动（H2 内存库，无需 MySQL）

### 2.1 方式一：Maven 打包后用内置 Tomcat 运行（推荐演示）

```powershell
# 1. 进入工程根目录
cd D:\Webpath\University

# 2. 编译打包（跳过测试）
mvn -DskipTests clean package

# 3. 用内置 Tomcat 启动（默认 8080，可用 --port 指定）
mvn dependency:build-classpath -Dmdep.outputFile=target/cp.txt
java -cp "target/classes;$((Get-Content target/cp.txt -Raw).Trim())" com.demo.university.Main --port 8081
```

启动成功标志（控制台出现）：

```
========================================
 校园二手教材交易系统 启动成功
 访问地址: http://localhost:8081/
 健康检查: http://localhost:8081/api/ping
========================================
```

### 2.2 方式二：WAR 部署到外部 Tomcat 11

```powershell
# 1. 打包
mvn -DskipTests clean package
# 产物：target/University.war

# 2. 复制到 Tomcat 的 webapps 目录（Tomcat 会自动解压部署）
Copy-Item target\University.war D:\Webpath\TOMcat\apache-tomcat-11.0.20-windows-x64\apache-tomcat-11.0.20\webapps\

# 3. 启动 Tomcat
D:\Webpath\TOMcat\apache-tomcat-11.0.20-windows-x64\apache-tomcat-11.0.20\bin\startup.bat
```

访问地址：`http://localhost:8080/University/`（WAR 名为 `University.war`，上下文路径为 `/University`）。

### 2.3 初始账号（DatabaseInitializer 自动播种）

| 角色 | 用户名 | 密码 | 说明 |
| --- | --- | --- | --- |
| 超级管理员 | admin | 123456 | 角色 2，可在后台提升管理员 |
| 学生 | 自行注册 | — | 注册接口 `POST /api/auth/register` |

> 安全提示：演示账号仅用于本地实验，正式部署前必须修改 admin 默认密码。

## 3. 生产部署（MySQL 8）

### 3.1 准备数据库

```sql
CREATE DATABASE university DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER 'university'@'%' IDENTIFIED BY '强密码';
GRANT ALL PRIVILEGES ON university.* TO 'university'@'%';
FLUSH PRIVILEGES;
```

工程首次启动时 `DatabaseInitializer` 会自动建表并写入管理员与分类数据，无需手动导入 `schema.sql`（`src/main/resources/db/schema.sql` 仅作 DDL 参考）。

### 3.2 修改数据源配置

编辑 `src/main/resources/db.properties`：

```properties
db.driver=com.mysql.cj.jdbc.Driver
db.url=jdbc:mysql://数据库主机:3306/university?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai&useSSL=false&allowPublicKeyRetrieval=true
db.username=university
db.password=强密码
db.pool.maximumPoolSize=10
db.pool.minimumIdle=2
```

> 注意：`DataSourceProvider` 从 classpath 读取 `db.properties`，修改后需重新 `mvn package`；
> 也可在 Tomcat 部署后直接替换 `webapps/University/WEB-INF/classes/db.properties` 并重启。

### 3.3 部署与验证

```powershell
mvn -DskipTests clean package
Copy-Item target\University.war <TOMCAT_HOME>\webapps\
# 启动 Tomcat 后执行健康检查
curl http://服务器IP:8080/University/api/ping
```

预期返回：`{"code":200,"message":"pong","data":{...}}`。

## 4. Docker 部署（可选）

```bash
# 构建并启动（默认使用 H2 内存库，零外部依赖）
docker compose up -d --build

# 查看日志
docker compose logs -f app

# 健康检查
curl http://localhost:8080/api/ping
```

如需 MySQL，使用 compose 中的 `mysql` profile，并按 3.2 准备 MySQL 版 `db.properties` 后重新构建镜像：

```bash
docker compose --profile mysql up -d --build
```

## 5. 部署后验证清单（逐项打勾）

- [ ] `GET /api/ping` 返回 200 且 `message=pong`
- [ ] 浏览器打开首页 `http://主机:端口/` 正常渲染教材市场
- [ ] 注册新学生账号并登录成功
- [ ] 发布一本教材，列表可见
- [ ] 买家下单 → 付款 → 卖家交付 → 买家确认 → 评价，状态流转正确
- [ ] 未登录访问 `/publish.html` 被跳转登录页
- [ ] 管理员登录后台，用户/教材/订单统计数据正确
- [ ] 服务器本机 `curl` 与另一台设备浏览器均可访问（外部访问验证）
- [ ] 防火墙/安全组放行对应端口（如 8080）

## 6. 常见问题与排查

| 现象 | 可能原因 | 处理 |
| --- | --- | --- |
| 启动报端口被占用 | 8080/8081 被其他 Tomcat 占用 | 内置启动加 `--port 8082`，或修改 Tomcat `conf/server.xml` |
| 页面 404 | WAR 未解压/上下文路径写错 | 确认 `webapps/University.war` 已解压为 `University/`，访问 `/University/` |
| 数据库连接失败 | MySQL 未启动/账号密码错/时区 | 检查 `db.properties`、`serverTimezone`、网络与授权 |
| 中文乱码 | 响应编码未设置 | 工程已统一 UTF-8；确认浏览器与 Tomcat `server.xml` URIEncoding |
| 静态资源 404 | 直接访问了错误上下文 | 静态页在 WAR 根目录，路径为 `/University/index.html` |
| 外部无法访问 | 防火墙/安全组未放行 | 放行端口，确认 Tomcat 监听 `0.0.0.0` 而非仅 `127.0.0.1` |

## 7. 回滚方案

1. 保留上一版本 WAR：`University.war.bak`。
2. 停止 Tomcat，删除 `webapps/University/` 解压目录与当前 `University.war`。
3. 放回 `University.war.bak` 并改回 `University.war`，启动 Tomcat。
4. 数据库变更如需回滚，使用 `deploy/backup-mysql.ps1` 生成的备份恢复。

## 8. 备份与运维（实验七加固）

- MySQL 定时备份：`deploy/backup-mysql.ps1`（Windows）/ `deploy/backup-mysql.sh`（Linux）。
- 健康检查脚本：`deploy/healthcheck.ps1` / `deploy/healthcheck.sh`，可接入计划任务或容器 healthcheck。
- 反向代理与 HTTPS：参考 `deploy/nginx.conf.example`，由 Nginx 统一 80/443 入口并转发到 Tomcat。
