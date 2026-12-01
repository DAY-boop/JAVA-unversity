# 校园二手教材交易系统 多阶段构建镜像
# 阶段1：Maven 构建 WAR（Jakarta EE 10 / JDK21）
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /build
COPY pom.xml .
# 先拉依赖缓存（若有网络）
RUN mvn -q -B dependency:go-offline -DskipTests || true
COPY src ./src
RUN mvn -q -B clean package -DskipTests

# 阶段2：Tomcat 11 运行（Jakarta Servlet 6.0）
FROM tomcat:11.0-jdk21-temurin
LABEL maintainer="university-lab"
# 移除默认示例应用，避免干扰
RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=build /build/target/University.war /usr/local/tomcat/webapps/ROOT.war
# 健康检查：每 30s 访问 /api/ping
HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
  CMD curl -fsS http://localhost:8080/api/ping || exit 1
EXPOSE 8080
CMD ["catalina.sh", "run"]
