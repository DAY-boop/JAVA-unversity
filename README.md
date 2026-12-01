# 校园二手教材交易系统（JAVA-unversity）

Java EE 课程期末项目：面向学生的二手教材交易平台，支持注册登录、教材发布与浏览、收藏、
求购、下单交易、订单状态流转、评价以及管理员后台统计。

- 作者：鲁书毓（24110741013）
- 仓库：https://github.com/DAY-boop/JAVA-unversity.git

## 技术栈

- 后端：Jakarta EE 10（JAX-RS / Jersey 3）、Servlet、原生 JDBC + DAO 分层
- 前端：原生 HTML / CSS / JavaScript（无框架）
- 数据库：H2 内存库（默认，零安装）/ MySQL 8.0+（可选）
- 构建与部署：Maven 3.8+、WAR 包、Tomcat 11、JDK 17+（本机 JDK 21）
- 容器化：Dockerfile 多阶段构建、docker-compose 编排（可选 MySQL profile）

## 目录结构

```
JAVA-unversity/
├── README.md                 # 项目说明（本文件）
├── DEPLOY.md                 # 完整部署文档：环境、启动、MySQL、Docker、验证清单、回滚
└── University/               # Maven 工程
    ├── pom.xml
    ├── Dockerfile            # 多阶段构建：Maven 打 WAR → Tomcat11 运行
    ├── docker-compose.yml    # 一键启动 app，可选 mysql profile
    ├── .dockerignore
    ├── deploy/               # 备份、健康检查、Nginx 反代示例、MySQL 配置模板
    ├── 报告/                 # 八份实验报告（docx，实验一～八）
    ├── src/main/java/com/demo/university/
    │   ├── common/           # 通用响应、异常、分页、密码工具
    │   ├── config/           # 数据源、过滤器、监听、配置
    │   ├── dao/             # 数据访问层
    │   ├── dto/  model/  vo/
    │   ├── resource/        # REST 接口
    │   ├── service/         # 业务逻辑层
    │   └── util/
    ├── src/main/webapp/      # 静态前端页面与样式脚本
    └── src/main/resources/   # db.properties、schema.sql
```

## 快速启动（H2 内存库，无需安装 MySQL）

### 方式一：内置嵌入式启动

```bash
cd University
mvn -DskipTests clean package
java -cp "target/classes;<classpath>" com.demo.university.Main --port 8081
```

启动后访问：

- 首页：`http://localhost:8081/`
- 健康检查：`http://localhost:8081/api/ping`（返回 `pong`）

### 方式二：WAR 部署到 Tomcat 11

```bash
cd University
mvn -DskipTests clean package
# 将 target/University.war 复制到 Tomcat webapps 目录后启动 Tomcat
```

访问地址：`http://localhost:8080/University/`。

### Docker（可选）

```bash
cd University
docker compose up -d --build          # 默认 H2 内存库
docker compose --profile mysql up -d --build   # 如需 MySQL
```

## 初始账号

| 角色 | 用户名 | 密码 | 说明 |
| --- | --- | --- | --- |
| 管理员 | admin | 123456 | 后台用户 / 教材 / 订单统计 |
| 学生 | 自行注册 | — | 注册接口 `POST /api/auth/register` |

> 演示账号仅用于本地实验，正式部署前请修改默认密码并按 DEPLOY.md 完成安全加固。

## 实验报告

课程八次实验的报告（Word 文档）统一放在 `University/报告/` 目录，对应实验一～八；
配套部署文档见根目录 [DEPLOY.md](./DEPLOY.md)。

## 部署与运维

环境要求、MySQL 部署、健康检查、备份脚本、Nginx 反代、常见问题排查与回滚方案，
详见 [DEPLOY.md](./DEPLOY.md)。
