# 驾校学员预约与成绩管理系统 部署说明（DEPLOY.md）

> 技术基线：Java EE 8（`javax.*`）+ Tomcat 9 + MySQL 8.0。不要升级到 Tomcat 10+（Jakarta `jakarta.*` 与 Tomcat 9 不兼容）。

## 1. 项目与访问地址

- 项目：驾校学员预约与成绩管理系统
- 构建产物：`target/JiaXiao-1.0-SNAPSHOT.war`
- 容器内部署上下文：`/JiaXiao`
- 默认访问地址：`http://localhost:8080/JiaXiao/`
- 测试账号（密码均为 `123456`）：`admin`（管理员）、`student01`（学员）、`coach01`（教练）

> 注意：上下文是 `/JiaXiao`，不是仓库名 `JiaXiao-System`。访问 `/JiaXiao-System/` 会返回 404。

## 2. 环境前提

| 项目 | 要求 |
| --- | --- |
| 操作系统 | Windows 10/11、macOS、Linux |
| Docker（推荐） | Docker Desktop 4.x / Docker Engine 20.10+，含 Docker Compose v2 |
| 本机 Tomcat 方式 | JDK 1.8、Maven 3.6+、Tomcat 9.0.x、MySQL 8.0 |
| 端口 | 默认 8080（可通过 `.env` 的 `APP_PORT` 修改）；MySQL 只在容器网络内使用 3306 |
| 资源 | 可用内存 4GB 以上 |

## 3. 目录结构（部署相关）

```
JiaXiao/
├── Dockerfile                  # 多阶段构建：Maven 3.9 + JDK 8 构建，Tomcat 9 运行
├── docker-compose.yml          # app + MySQL 8 一键启动，含健康检查
├── .env.example                # 环境变量模板（复制为 .env）
├── .dockerignore
├── DEPLOY.md
├── deploy/
│   ├── entrypoint.sh           # 容器启动时按环境变量生成 jdbc.properties
│   ├── jdbc.properties.template
│   └── verify.ps1              # 部署后验证脚本
├── sql/
│   └── jiaxiao.sql             # 建库、建表、测试数据
├── pom.xml
└── src/
```

## 4. 方式一：Docker Compose（推荐）

### 4.1 配置环境变量

复制模板并按需修改密码与端口：

```powershell
Copy-Item .env.example .env
notepad .env
```

`.env` 可配置项：

| 变量 | 默认值 | 说明 |
| --- | --- | --- |
| `MYSQL_ROOT_PASSWORD` | `123456` | MySQL root 密码 |
| `MYSQL_USER` | `jiaxiao` | 应用使用的数据库账号 |
| `MYSQL_PASSWORD` | `Jx@2026` | 应用账号密码 |
| `APP_PORT` | `8080` | 宿主机访问端口 |

`.env` 已加入 `.gitignore`，不要提交真实密码。

### 4.2 启动

```powershell
docker compose up -d --build
docker compose ps
docker compose logs -f app
```

首次启动会自动完成：

1. 构建镜像：Maven 3.9 + JDK 8 编译 WAR，Tomcat 9 运行；
2. 启动 MySQL 8，创建 `jiaxiao` 库与应用账号；
3. 执行 `sql/jiaxiao.sql` 建表并写入测试数据；
4. app 容器等待 MySQL 健康检查通过后再启动；
5. `deploy/entrypoint.sh` 根据环境变量生成 `WEB-INF/classes/jdbc.properties`。

### 4.3 验证

```powershell
powershell -ExecutionPolicy Bypass -File .\deploy\verify.ps1
```

脚本会检查登录页 HTTP 200、容器状态、数据库 `student` 表记录数。也可以手动执行：

```powershell
curl.exe -I http://localhost:8080/JiaXiao/login
docker compose exec -T db sh -c 'mysql -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DATABASE" -e "SHOW TABLES;"'
```

浏览器访问 `http://localhost:8080/JiaXiao/`，用 `admin / 123456` 登录。

### 4.4 停止与清理

```powershell
docker compose stop          # 停止，保留数据
docker compose down          # 删除容器与网络，保留数据卷
docker compose down -v       # 连同数据库数据一起删除（不可恢复）
```

## 5. 方式二：本机 Tomcat 9 部署（不使用 Docker）

1. 导入数据库（MySQL 8 需已启动）：

   ```powershell
   Get-Content .\sql\jiaxiao.sql -Raw | & "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -uroot -p
   ```

2. 修改数据库连接：编辑 `src/main/resources/jdbc.properties`，确保包含 MySQL 8 必需参数：

   ```properties
   jdbc.url=jdbc:mysql://localhost:3306/jiaxiao?useSSL=false&useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true
   ```

3. 构建：

   ```powershell
   mvn clean package -DskipTests
   ```

4. 部署：把 `target/JiaXiao-1.0-SNAPSHOT.war` 复制到 Tomcat 的 `webapps` 目录；Tomcat 会自动解压为 `webapps/JiaXiao`。

   ```powershell
   Copy-Item .\target\JiaXiao-1.0-SNAPSHOT.war "$env:CATALINA_HOME\webapps\JiaXiao.war"
   & "$env:CATALINA_HOME\bin\startup.bat"
   ```

5. 访问 `http://localhost:8080/JiaXiao/`。

## 6. 数据库初始化说明

- 容器方式：首次启动自动执行 `sql/jiaxiao.sql`，无需手工导入。
- 数据卷 `jiaxiao-db-data` 已存在时不会重复执行初始化脚本；需要重置：

  ```powershell
  docker compose down -v
  docker compose up -d --build
  ```

- 手动导入（容器已启动）：

  ```powershell
  Get-Content .\sql\jiaxiao.sql -Raw | docker compose exec -T db mysql -uroot -p123456
  ```

## 7. 故障分支

### 7.1 端口冲突（8080 被占用）

现象：`Bind for 0.0.0.0:8080 failed: port is already allocated`。

处理：在 `.env` 中改 `APP_PORT=8081`，重新 `docker compose up -d`，访问 `http://localhost:8081/JiaXiao/`；或先释放 8080：

```powershell
netstat -ano | findstr :8080
```

### 7.2 数据库连接失败

现象：登录页 500，日志出现 `Communications link failure` 或 `Access denied`。

排查顺序：

1. `docker compose ps` 确认 db 为 `healthy`；
2. `docker compose logs db` 查看初始化是否报错；
3. `docker compose exec -T app sh -c 'cat /usr/local/tomcat/webapps/JiaXiao/WEB-INF/classes/jdbc.properties'` 确认 host 是 `db` 而不是 `localhost`；
4. 确认 `.env` 中 `MYSQL_USER` / `MYSQL_PASSWORD` 与 app 环境变量一致。

### 7.3 数据表不存在

现象：`Table 'jiaxiao.student' doesn't exist`。

原因：MySQL 数据卷已存在，`/docker-entrypoint-initdb.d` 不会重复执行。

处理：`docker compose down -v` 后重新启动，或按第 6 节手动导入。

### 7.4 访问 404 / 上下文路径错误

现象：访问 `http://localhost:8080/JiaXiao-System/` 或 `/` 返回 404。

原因：应用上下文由 WAR 名称决定。本项目的容器部署固定为 `/JiaXiao`。

处理：访问 `http://localhost:8080/JiaXiao/`；本机 Tomcat 方式请确认 `webapps` 下解压目录名为 `JiaXiao`。

### 7.5 Tomcat 版本不对（10+ / jakarta）

现象：启动或访问时出现 `ClassNotFoundException: javax.servlet.*`、JSP 无法编译。

原因：Tomcat 10+ 使用 `jakarta.*` 命名空间，本项目基于 Java EE 8 的 `javax.*`，不兼容。

处理：使用 Tomcat 9.0.x + JDK 8；不要按 Tomcat 10 的提示修改 `web.xml` 或依赖。

### 7.6 WAR 未解压 / 应用未启动

现象：`webapps/JiaXiao` 不存在，或 `docker compose ps` 中 app 不断重启。

处理：

```powershell
docker compose logs app
docker compose exec -T app ls /usr/local/tomcat/webapps
```

确认镜像构建阶段 WAR 生成成功（`target/JiaXiao-1.0-SNAPSHOT.war`），并检查 `deploy/entrypoint.sh` 是否为 LF 换行（Dockerfile 中已做 `sed` 处理）。

### 7.7 中文乱码

确认数据库字符集为 `utf8mb4`，JDBC URL 带 `characterEncoding=utf8`，页面声明 `UTF-8`。容器时区已设为 `Asia/Shanghai`。

## 8. 安全说明

- `.env` 含数据库密码，已在 `.gitignore` 中排除；仓库只提交 `.env.example`。
- 课程演示默认密码为 `123456` / `Jx@2026`，生产环境请改为强密码，并使用独立数据库账号。
- 本项目的 MD5 密码仅用于课程演示，生产应改为 BCrypt 等加盐算法。
