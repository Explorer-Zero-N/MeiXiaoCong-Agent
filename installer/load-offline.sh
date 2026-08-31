#!/bin/bash
# ============================================================
# 煤小聪 (MeixiaoCong) 离线部署加载脚本
# 功能: 在离线服务器上加载并启动
# 用法:
#   1. 将 meixiaocong-offline-image.tar.gz 放到此目录
#   2. bash load-offline.sh
# ============================================================
set -e

GREEN='\033[1;32m'
YELLOW='\033[1;33m'
RED='\033[1;31m'
BLUE='\033[1;34m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  煤小聪 (MeixiaoCong) 离线部署${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# ---------- 检查 Docker ----------
echo -e "${YELLOW}[1/4] 检查 Docker 环境...${NC}"
if ! command -v docker &> /dev/null; then
    echo -e "${RED}✗ Docker 未安装！${NC}"
    echo -e "${YELLOW}请先安装 Docker:${NC}"
    echo -e "  curl -fsSL https://get.docker.com | bash"
    echo -e "  或参考: https://docs.docker.com/engine/install/ubuntu/"
    exit 1
fi
echo -e "${GREEN}✓ Docker $(docker --version | cut -d' ' -f3 | tr -d ',')${NC}"

# ---------- 检查 docker compose ----------
if ! docker compose version &>/dev/null && ! docker-compose --version &>/dev/null; then
    echo -e "${YELLOW}! 未检测到 docker compose，将使用 docker run 启动${NC}"
    USE_COMPOSE=false
else
    USE_COMPOSE=true
    echo -e "${GREEN}✓ docker compose 可用${NC}"
fi

# ---------- 加载镜像 ----------
echo -e "\n${YELLOW}[2/4] 加载 Docker 镜像...${NC}"

IMAGE_FILE=""
SEARCH_PATHS=(
    "$SCRIPT_DIR/meixiaocong-offline-image.tar.gz"
    "$SCRIPT_DIR/meixiaocong-offline-image.tar"
    "$PROJECT_DIR/meixiaocong-offline-image.tar.gz"
    "$PROJECT_DIR/meixiaocong-offline-image.tar"
)

for path in "${SEARCH_PATHS[@]}"; do
    if [ -f "$path" ]; then
        IMAGE_FILE="$path"
        break
    fi
done

if [ -z "$IMAGE_FILE" ]; then
    echo -e "${YELLOW}! 未找到镜像文件，请输入路径:${NC}"
    read -r INPUT_PATH
    if [ -f "$INPUT_PATH" ]; then
        IMAGE_FILE="$INPUT_PATH"
    else
        echo -e "${RED}✗ 文件不存在: $INPUT_PATH${NC}"
        exit 1
    fi
fi

echo -e "${GREEN}✓ 找到镜像文件: $IMAGE_FILE${NC}"

if [[ "$IMAGE_FILE" == *.gz ]]; then
    echo -e "${YELLOW}正在解压并加载镜像...${NC}"
    gunzip -c "$IMAGE_FILE" | docker load
else
    echo -e "${YELLOW}正在加载镜像...${NC}"
    docker load -i "$IMAGE_FILE"
fi

# 检查加载结果
LOADED_IMAGE=$(docker images --format "{{.Repository}}:{{.Tag}}" | grep "meixiaocong" | head -1)
if [ -z "$LOADED_IMAGE" ]; then
    echo -e "${RED}✗ 未找到 meixiaocong 镜像！${NC}"
    echo -e "${YELLOW}已加载的镜像:${NC}"
    docker images
    exit 1
fi
echo -e "${GREEN}✓ 镜像已加载: $LOADED_IMAGE${NC}"

# ---------- 停止旧容器 ----------
echo -e "\n${YELLOW}[3/4] 检查并停止旧容器...${NC}"
if docker ps -a --format "{{.Names}}" | grep -q "^meixiaocong$"; then
    echo -e "${YELLOW}发现旧容器 'meixiaocong'，正在停止并删除...${NC}"
    docker stop meixiaocong 2>/dev/null || true
    docker rm meixiaocong 2>/dev/null || true
    echo -e "${GREEN}✓ 旧容器已清理${NC}"
else
    echo -e "${GREEN}✓ 无旧容器冲突${NC}"
fi

# ---------- 启动容器 ----------
echo -e "\n${YELLOW}[4/4] 启动 煤小聪 (MeixiaoCong)...${NC}"

if [ "$USE_COMPOSE" = true ] && [ -f "$PROJECT_DIR/docker-compose.yml" ]; then
    echo -e "${YELLOW}使用 docker compose 启动..."${NC}
    cd "$PROJECT_DIR"
    docker compose up -d
elif [ -f "docker-compose.yml" ]; then
    echo -e "${YELLOW}使用 docker compose 启动..."${NC}
    docker compose up -d
else
    echo -e "${YELLOW}使用 docker run 启动 (容器内部 8080 → 主机 3000)..."${NC}
    docker run -d \
        --name meixiaocong \
        --restart unless-stopped \
        -p 3000:8080 \
        -v meixiaocong-data:/opt/maxkb \
        "$LOADED_IMAGE"
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  ✅ 煤小聪 (MeixiaoCong) 启动完成！${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# 等待几秒让容器启动
sleep 5

# 检查容器状态
if docker ps --format "{{.Names}}" | grep -q "^meixiaocong$"; then
    echo -e "  🌐 访问地址: ${BLUE}http://<服务器IP>:3000/admin/${NC}"
    echo -e "  📝 注意: 请访问 ${YELLOW}/admin/${NC} 路径，根路径无页面"
    echo -e "  ⚡ 容器状态: ${GREEN}运行中${NC}"
    echo ""
    echo -e "  查看日志: ${BLUE}docker logs -f meixiaocong${NC}"
    echo -e "  停止服务: ${BLUE}docker compose down${NC} 或 ${BLUE}docker stop meixiaocong${NC}"
    echo -e "  重启服务: ${BLUE}docker compose restart${NC} 或 ${BLUE}docker restart meixiaocong${NC}"
else
    echo -e "${RED}✗ 容器启动失败，查看日志:${NC}"
    echo -e "  ${BLUE}docker logs meixiaocong${NC}"
fi
echo ""
