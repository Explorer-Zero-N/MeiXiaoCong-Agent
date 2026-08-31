# MaxKB Docker 离线部署指南

> 适用于中国国内网络环境，打包部署到离线 Ubuntu 服务器

---

## 📦 总体流程

```
[开发机·中国网络]                    [离线服务器·无网络]
                                    
  1. 构建 Docker 镜像                  
  2. 导出为 tar 文件                   
  3. 拷贝到 U 盘 → 传输到离线机          
                                      4. 加载 Docker 镜像
                                      5. 启动容器
                                      6. 访问使用
```

---

## 一、前置条件

### 开发机（有网络，能访问互联网）
- **Ubuntu / Windows / macOS** 均可
- 已安装 **Docker** (>= 24.0)
- 磁盘剩余空间 **>= 10GB**（镜像约 3-5GB，构建过程需要额外空间）
- 如果使用 Windows，建议用 WSL2 或 Git Bash 执行脚本

### 离线服务器（Ubuntu）
- 已安装 **Docker** (>= 24.0)
- Ubuntu 20.04 / 22.04 / 24.04 均可
- 磁盘剩余空间 **>= 10GB**
- CPU 不低于 2 核，内存不低于 4GB（推荐 8GB）

---

## 二、在开发机上构建镜像

### 2.1 配置 Docker 镜像加速（中国网络优化）

创建或编辑 `/etc/docker/daemon.json`：

```json
{
  "registry-mirrors": [
    "https://docker.m.daocloud.io",
    "https://mirror.ccs.tencentyun.com",
    "https://docker.nju.edu.cn"
  ]
}
```

然后重启 Docker：

```bash
sudo systemctl daemon-reload
sudo systemctl restart docker
```

### 2.2 执行构建

```bash
# 进入项目目录
cd /home/zeroyan/Desktop/MaxKB-2

# 给脚本添加执行权限
chmod +x installer/build-offline.sh installer/save-offline.sh

# 开始构建（自动拉取基础镜像 + 构建应用镜像）
bash installer/build-offline.sh
```

构建过程说明：

| 步骤 | 耗时预估 | 说明 |
|------|---------|------|
| 拉取基础镜像 | 5-30 分钟 | 从 ghcr.io 拉取，中国网络可能较慢 |
| 安装 Python 依赖 | 5-15 分钟 | 使用清华 PyPI 镜像 |
| 前端构建 | 2-5 分钟 | 使用 npmmirror 镜像，如果 `ui/dist` 已存在则跳过 |
| 编译 sandbox | 1-2 分钟 | C 语言沙箱模块 |
| 最终镜像组装 | 1 分钟 | - |

> **提示**: 如果拉取 `ghcr.io/1panel-dev/maxkb-base` 失败，脚本会自动尝试从 `Dockerfile-base` 源码构建。如果仍然失败，请检查网络连接或配置 Docker 代理。

### 2.3 导出镜像为 tar 文件

```bash
# 导出为 tar.gz 文件（默认在项目目录下）
bash installer/save-offline.sh

# 也可以指定输出目录
bash installer/save-offline.sh /path/to/usb/
```

导出成功后，会生成 `maxkb-offline-image.tar.gz` 文件（约 **2-4 GB**）。

---

## 三、传输到离线服务器

### 方式一：U 盘拷贝（推荐）

```bash
# 将镜像文件拷贝到 U 盘
cp /home/zeroyan/Desktop/MaxKB-2/maxkb-offline-image.tar.gz /media/usb/

# 将部署脚本和配置文件也拷贝到 U 盘
cp installer/load-offline.sh /media/usb/
cp docker-compose.yml /media/usb/
cp DEPLOY-DOCKER.md /media/usb/
```

### 方式二：scp/rsync（局域网）

```bash
# 如果离线服务器在同一局域网
scp maxkb-offline-image.tar.gz user@offline-server:/home/user/
scp installer/load-offline.sh user@offline-server:/home/user/
scp docker-compose.yml user@offline-server:/home/user/
```

---

## 四、在离线服务器上部署

### 4.1 传输文件到服务器

将 U 盘插入离线服务器，拷贝文件：

```bash
cp /media/usb/maxkb-offline-image.tar.gz ~/
cp /media/usb/load-offline.sh ~/
cp /media/usb/docker-compose.yml ~/
chmod +x ~/load-offline.sh
```

### 4.2 加载镜像并启动

```bash
# 一键加载 + 启动（自动检测 docker compose 或 docker run）
bash load-offline.sh
```

或者手动操作：

```bash
# 1. 加载镜像
gunzip -c maxkb-offline-image.tar.gz | docker load

# 2. 启动容器
docker compose up -d
```

### 4.3 验证部署

```bash
# 检查容器状态
docker ps | grep maxkb

# 查看启动日志
docker logs -f maxkb

# 确认端口监听
curl http://localhost:8080
```

### 4.4 访问

打开浏览器，访问：`http://<服务器IP>:8080`

首次访问会进入初始化页面，设置管理员账号。

---

## 五、常用运维命令

### 停止服务

```bash
docker compose down
# 或
docker stop maxkb
```

### 启动服务

```bash
docker compose up -d
# 或
docker start maxkb
```

### 查看日志

```bash
docker logs -f maxkb
```

### 升级版本

需要重新在开发机上构建新镜像，重复整个流程：

```bash
# 在离线服务器上先备份数据
sudo tar -czf maxkb-backup-$(date +%Y%m%d).tar.gz /var/lib/docker/volumes/maxkb-data/

# 加载新镜像
gunzip -c maxkb-v2-offline-image.tar.gz | docker load

# 重启
docker compose down
docker compose up -d
```

---

## 六、高级选项

### 6.1 使用外部 PostgreSQL 和 Redis（生产推荐）

默认情况下，MaxKB 在容器内运行 PostgreSQL 和 Redis。生产环境建议使用外部数据库：

创建 `docker-compose.override.yml`：

```yaml
version: "3.8"
services:
  maxkb:
    environment:
      - MAXKB_DB_HOST=192.168.1.100
      - MAXKB_DB_PORT=5432
      - MAXKB_DB_NAME=maxkb
      - MAXKB_DB_USER=maxkb
      - MAXKB_DB_PASSWORD=your-strong-password
      - MAXKB_REDIS_HOST=192.168.1.100
      - MAXKB_REDIS_PORT=6379
      - MAXKB_REDIS_PASSWORD=your-redis-password
```

### 6.2 修改默认端口

编辑 `docker-compose.yml`，修改 ports 部分：

```yaml
ports:
  - "8080:8080"   # 改为 "9090:8080" 则通过 9090 端口访问
```

### 6.3 修改管理员路径

建议首次部署后修改管理员登录路径，增加安全性：

```yaml
environment:
  - MAXKB_ADMIN_PATH=/your-secret-admin-path
```

### 6.4 配置 HTTPS

推荐使用 Nginx 反向代理添加 HTTPS：

```nginx
server {
    listen 443 ssl;
    server_name your-domain.com;

    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;

    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

---

## 七、常见问题

### Q1: 构建时拉取基础镜像失败

**现象**: `docker pull ghcr.io/1panel-dev/maxkb-base` 超时或失败

**解决方案**:

1. **配置 Docker 代理**（推荐）：
   ```bash
   sudo mkdir -p /etc/systemd/system/docker.service.d
   cat <<EOF | sudo tee /etc/systemd/system/docker.service.d/proxy.conf
   [Service]
   Environment="HTTP_PROXY=http://127.0.0.1:7890"
   Environment="HTTPS_PROXY=http://127.0.0.1:7890"
   Environment="NO_PROXY=localhost,127.0.0.1"
   EOF
   sudo systemctl daemon-reload
   sudo systemctl restart docker
   ```

2. **使用旁路方式**：在有更好网络条件的机器上 `docker pull ghcr.io/1panel-dev/maxkb-base:python3.11-pg17.10-20260525`，然后 `docker save` 导出，再 `docker load` 导入到当前机器。

### Q2: 镜像文件太大，U 盘放不下

- 使用 **exFAT** 格式的 U 盘（支持 >4GB 文件）
- 或者将文件分割：
  ```bash
  # 分割为 2GB 的块
  split -b 2G maxkb-offline-image.tar.gz maxkb-offline-part-
  # 在目标服务器合并
  cat maxkb-offline-part-* > maxkb-offline-image.tar.gz
  ```

### Q3: 容器启动失败

```bash
# 查看详细日志
docker logs maxkb

# 常见原因：
# 1. 端口冲突 - 修改 docker-compose.yml 中的端口映射
# 2. 磁盘空间不足 - df -h 检查
# 3. 内存不足 - free -h 检查
```

### Q4: 如何修改数据库密码？

容器启动后，环境变量中的默认密码是 `Password123@postgres`。如需修改：

1. 停止容器：`docker compose down`
2. 删除旧数据卷（⚠️ 会丢失数据）：`docker volume rm maxkb_maxkb-data`
3. 在 `docker-compose.yml` 中修改 `MAXKB_DB_PASSWORD` 和 `MAXKB_REDIS_PASSWORD`
4. 重新启动：`docker compose up -d`

### Q5: 如何备份和恢复数据？

**备份**：
```bash
docker run --rm -v maxkb-data:/data -v $(pwd):/backup alpine \
  tar czf /backup/maxkb-backup-$(date +%Y%m%d).tar.gz -C /data .
```

**恢复**：
```bash
docker run --rm -v maxkb-data:/data -v $(pwd):/backup alpine \
  tar xzf /backup/maxkb-backup-20250101.tar.gz -C /data
```

---

## 八、技术架构

MaxKB 采用**一体化容器**设计（一个容器包含所有组件）：

```
┌─────────────────────────────────────────┐
│              MaxKB 容器                  │
│                                         │
│  ┌─────────┐  ┌────────┐  ┌──────────┐ │
│  │ PostgreSQL│  │  Redis  │  │ Django   │ │
│  │  +pgvector│  │        │  │ Web服务  │ │
│  └─────────┘  └────────┘  └──────────┘ │
│                                         │
│  ┌──────────────────────────────────┐   │
│  │    Vue.js 前端 (已编译静态文件)    │   │
│  └──────────────────────────────────┘   │
│                                         │
│  ┌──────────────────────────────────┐   │
│  │   Celery 任务队列 + 沙箱执行器    │   │
│  └──────────────────────────────────┘   │
└─────────────────────────────────────────┘
```

数据持久化在 `maxkb-data` 卷中，包括：
- PostgreSQL 数据库文件
- Redis 持久化文件
- 日志文件 (`/opt/maxkb/logs/`)
- 上传的文件
- 向量模型缓存

---

## 文件说明

| 文件 | 用途 |
|------|------|
| `installer/Dockerfile` | 应用镜像构建文件（官方已有） |
| `installer/Dockerfile-base` | 基础镜像构建文件（官方已有） |
| `installer/build-offline.sh` | **构建脚本** — 在开发机上构建镜像 |
| `installer/save-offline.sh` | **导出脚本** — 将镜像导出为 tar 文件 |
| `installer/load-offline.sh` | **加载脚本** — 在离线服务器上加载镜像 |
| `docker-compose.yml` | **部署配置** — 容器运行配置 |
| `DEPLOY-DOCKER.md` | 本文档 |

---

*如有问题，请提交 Issue 或联系管理员。*
