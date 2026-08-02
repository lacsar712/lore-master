# LORE - Learning Objects Repository

MIT 开源的学习资源仓库管理系统（Learning Objects Repository）。基于 **Django 1.8 + PostgreSQL + Redis + Elasticsearch**，提供课程资源导入、分类标注、全文检索与 REST API。

本仓库已适配 **Docker Desktop 一键启动**：无需本机安装 Python / Node / Postgres，一条命令即可拉起完整开发环境。

---

## ✨ 核心特性

- 📚 **学习资源仓库**：创建 Repository，导入课程包与学习对象
- 🏷️ **分类与词汇表**：Taxonomy / Vocabulary 管理，支持资源标注
- 🔍 **全文检索**：Elasticsearch 索引，支持筛选与排序
- 🔌 **REST API**：对外提供资源、仓库等接口（Apiary 文档）
- ⚡ **容器化开发环境**：Postgres + Redis + Elasticsearch + Web 一键编排

---

## 📂 项目结构

```text
lore-master/
├── lore/                 # Django 项目配置与 settings
├── ui/                   # 前端模板、静态资源与 React/JSX 组件
├── learningresources/    # 学习资源核心模型
├── importer/             # 课程包导入
├── exporter/             # 资源导出
├── search/               # Elasticsearch 检索
├── taxonomy/             # 分类词汇表
├── rest/                 # REST API
├── docker-entrypoint.sh  # 容器启动：等依赖 → migrate → 种子账号 → runserver
├── Dockerfile            # Python 3.5 应用镜像
└── docker-compose.yml    # Web + Postgres + Redis + Elasticsearch
```

---

## 🚀 启动指引（推荐：Docker Desktop 一键启动）

请确保本机已安装并启动 [Docker Desktop](https://www.docker.com/products/docker-desktop/)。

### 1. 本地执行编排构建

```bash
# 1. 切换至项目根目录
cd lore-master

# 2. 一键编译与拉起服务（后台常驻）
docker-compose up -d --build
```

首次构建会安装 Python / Node 依赖并拉取 Postgres、Redis、Elasticsearch 镜像，通常需要数分钟。

> 若本机使用较新的 Docker Desktop，也可使用：`docker compose up -d --build`

### 2. 访问应用

构建完成后，打开浏览器访问：

👉 [http://localhost:8070](http://localhost:8070)

管理后台：

👉 [http://localhost:8070/admin/](http://localhost:8070/admin/)

### 3. 可用的测试凭证

容器启动时会自动创建（或重置）以下超级用户：

| 角色 | 用户名 | 密码 |
|------|--------|------|
| **管理员** | `admin` | `123456` |

### 常用运维命令

```bash
# 查看运行状态
docker-compose ps

# 查看应用日志
docker-compose logs -f web

# 停止并移除容器（数据卷保留）
docker-compose down

# 停止并清除数据卷（重置数据库与搜索索引）
docker-compose down -v

# 进入 Django shell
docker-compose exec web python manage.py shell
```

---

## 💻 本地开发（可选）

若希望在本机直接运行（不使用 Docker），需自行安装 Python 2/3、Node.js、PostgreSQL、Redis、Elasticsearch，并：

```bash
pip install -r requirements.txt
npm install --production
python manage.py migrate
python manage.py runserver 0.0.0.0:8070
```

更完整的本地说明与前端静态资源（bower / django-compressor）用法，可参考仓库历史文档与下方「前端与测试」章节。

---

## 🛠 技术栈

| 层级 | 技术 |
|------|------|
| 后端 | Django 1.8、Celery、django-rest-framework |
| 数据 | PostgreSQL、Redis |
| 搜索 | Elasticsearch 2.x |
| 前端 | Bootstrap、RequireJS、React 0.13（JSX via react-tools） |
| 部署 | Docker Compose（开发）、uWSGI（生产可选） |

---

## 🧪 测试

项目使用 `tox` + `py.test`，并包含 Karma / QUnit 前端测试。

```bash
# 在容器内跑完整 tox（耗时较长）
docker-compose run --rm web tox

# 仅前端 JS 测试
docker-compose run --rm web tox -e js
```

---

## 📄 API 文档

LORE RESTful API 文档见 Apiary：

http://docs.lore.apiary.io

源文件：`apiary.apib`

---

## 📄 License

本项目基于原 MIT ODL LORE 开源许可。Docker Desktop 适配为演示 / 学习用途，请勿直接用于生产环境。
