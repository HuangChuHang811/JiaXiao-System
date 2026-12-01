# ---- 构建阶段：使用课程基线 JDK 8 编译 ----
FROM maven:3.9-eclipse-temurin-8 AS build
WORKDIR /build
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
RUN mvn -B -q clean package -DskipTests

# ---- 运行阶段：Tomcat 9 + JDK 8 ----
FROM tomcat:9.0-jdk8-temurin
ENV TZ=Asia/Shanghai \
    CATALINA_OPTS="-Duser.timezone=Asia/Shanghai"

# 清空默认应用，避免根路径出现 Tomcat 欢迎页
RUN rm -rf /usr/local/tomcat/webapps/*

# 以固定上下文 /JiaXiao 解压部署，避免 WAR 文件名带版本号导致 404
COPY --from=build /build/target/JiaXiao-1.0-SNAPSHOT.war /tmp/app.war
RUN mkdir -p /usr/local/tomcat/webapps/JiaXiao \
    && cd /usr/local/tomcat/webapps/JiaXiao \
    && jar xf /tmp/app.war \
    && rm /tmp/app.war

# 启动时根据环境变量生成数据库配置，实现密码/主机/端口外置
COPY deploy/entrypoint.sh /usr/local/bin/app-entrypoint.sh
RUN sed -i 's/\r$//' /usr/local/bin/app-entrypoint.sh \
    && chmod +x /usr/local/bin/app-entrypoint.sh

EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/app-entrypoint.sh"]
