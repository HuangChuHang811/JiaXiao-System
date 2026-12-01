# 🚗 驾校学员预约与成绩管理系统
> 基于 SSM（Spring + SpringMVC + MyBatis）+ JSP + MySQL 的传统 JavaEE 课程作业项目

---

## 📖 目录
- [项目简介](#项目简介)
- [技术栈](#技术栈)
- [功能清单](#功能清单)
- [数据库表结构](#数据库表结构)
- [快速开始](#快速开始)
- [详细部署指南](#详细部署指南)
- [测试账号](#测试账号)
- [项目结构](#项目结构)
- [常见问题 FAQ](#常见问题-faq)

---

## 项目简介
一个面向驾校场景的学员预约训练与考试成绩管理系统，包含三种角色：**学员**、**教练**、**管理员**。传统 JavaEE 项目，无前后端分离，适合课程作业学习。

## 技术栈
| 分类 | 技术 | 版本 |
|------|------|------|
| 语言 | JDK | 1.8 |
| 框架 | Spring | 5.3.20 |
| 框架 | SpringMVC | 5.3.20 |
| 框架 | MyBatis | 3.5.9 |
| 数据库 | MySQL | 5.7+ / 8.0+ |
| 连接池 | Druid | 1.2.16 |
| 分页 | PageHelper | 5.3.0 |
| 视图 | JSP + JSTL | - |
| 构建 | Maven | 3.6+ |
| 服务器 | Tomcat | 9.0.x（Java EE 8 / javax.*） |
| IDE | IntelliJ IDEA | 2021+ |

> 技术基线：Java EE 8（`javax.*`）+ Tomcat 9 + MySQL 8.0。部署说明见 [DEPLOY.md](DEPLOY.md)。

---

## 功能清单
### 🔑 登录模块（公共）
- 三种角色登录：学员 / 教练 / 管理员
- MD5 密码加密
- 登录拦截器（未登录自动跳转）
- 退出登录

### 👨‍💼 管理员
- 学员管理：新增 / 修改 / 删除 / 分页查询
- 教练管理：新增 / 修改 / 删除 / 分页查询
- 预约管理：查看全部 / 按状态筛选 / 删除
- 成绩管理：查看全部 / 分页 / 导出（纯文本 + 表格）
- 修改自己密码

### 👤 学员
- 查看 / 修改个人信息
- 修改密码
- 预约训练（选教练 + 日期 + 时段，自动冲突检测）
- 我的预约（按状态筛选：待审核 / 已通过 / 已驳回 / 已取消）
- 取消未审核预约
- 查看考试成绩（科目一~四）

### 🏋️ 教练
- 查看 / 修改个人信息
- 修改密码
- 查看学员预约（按状态筛选）
- 审核预约：同意 / 驳回（填驳回理由）
- 录入学员成绩（自动判断合格：≥90分合格）
- 查看自己录入的成绩记录 / 删除

---

## 数据库表结构
系统共 5 张核心表：

| 表名 | 说明 | 关键字段 |
|------|------|----------|
| `admin` | 管理员表 | id, username, password |
| `student` | 学员表 | id, username, password, name, phone, age, subject, create_time |
| `coach` | 教练表 | id, username, password, name, phone, subject |
| `appoint` | 预约表 | id, student_id, coach_id, appoint_date, time_slot, status(0待审核/1同意/2驳回/3取消), remark, create_time |
| `score` | 成绩表 | id, student_id, coach_id, subject, score, pass(1合格/0不合格), create_time |

完整建表 SQL 见 [`sql/jiaxiao.sql`](sql/jiaxiao.sql)（含测试数据）。


## 配对部署验证
本项目已由李悦在 Windows / JDK8 / Tomcat9.0.116 / MySQL8.0.46 环境中独立部署成功。
证据：实验七图7-1、图7-2 与双向部署确认表；搭档仓库
https://github.com/laney-2025/campus-secondhand-market
（issues入口：https://github.com/laney-2025/campus-secondhand-market/issues，当前无公开issue；部署指南：https://github.com/laney-2025/campus-secondhand-market/blob/main/DEPLOY.md）

## AI使用说明
实验一至三未使用 AI 编程助手；实验四起使用 AI 辅助（通义灵码 / DeepSeek），所有 AI 生成代码均经过"生成 → 审查 → 运行验证 → 记录冲突"流程，详见实验报告。

## 实验报告归档
黄楚航 24110741010 的 Java EE 及高级开发实验 1—8 终版已与本仓库源代码放在一起，目录：reports/
- [实验1：环境搭建与Servlet基础](./reports/黄楚航+24110741010+实验1.docx)
- [实验2：数据库与JSP列表](./reports/黄楚航+24110741010+实验2.docx)
- [实验3：分层重构与过滤器](./reports/黄楚航+24110741010+实验3.docx)
- [实验4：AI辅助编程](./reports/黄楚航+24110741010+实验4.docx)
- [实验5：Docker容器化部署](./reports/黄楚航+24110741010+实验5.docx)
- [实验6：搭档项目部署](./reports/黄楚航+24110741010+实验6.docx)
- [实验7：双向部署与加固](./reports/黄楚航+24110741010+实验7.docx)
- [实验8：GitHub最终提交与课程总结](./reports/黄楚航+24110741010+实验8.docx)

## 快速开始
> 最快 5 步跑起来，完整说明见 [DEPLOY.md](DEPLOY.md)
```bash
# 1. 克隆项目
git clone https://github.com/HuangChuHang811/JiaXiao-System.git
cd JiaXiao-System

# 2. 导入数据库（MySQL 5.7+ / 8.0+）
mysql -u root -p < sql/jiaxiao.sql

# 3. 修改数据库连接（如需要）
# 编辑 src/main/resources/jdbc.properties

# 4. Maven 构建
mvn clean package -DskipTests

# 5. 部署到 Tomcat，或 IDEA 中配置 Tomcat 直接运行
# 浏览器访问 http://localhost:8080/JiaXiao/
