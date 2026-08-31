#!/bin/bash
# ============================================================
# 煤小聪 (MeixiaoCong) Docker 离线构建脚本（中国网络环境优化版）
# 功能: 构建 Docker 镜像，支持后续导出到离线服务器
# 用法: bash installer/build-offline.sh
# ============================================================
set -e

# 颜色输出
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
RED='\033[1;31m'
BLUE='\033[1;34m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_DIR"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  煤小聪 (MeixiaoCong) Docker 构建${NC}"
echo -e "${BLUE}  中国网络环境优化版${NC}"
echo -e "${BLUE}========================================${NC}"

# ---------- 清理函数 ----------
cleanup() {
    if [ -d "ui/dist.bak" ] && [ ! -d "ui/dist" ]; then
        mv ui/dist.bak ui/dist 2>/dev/null || true
    fi
}
trap cleanup EXIT

# ---------- 检查前置条件 ----------
echo -e "\n${YELLOW}[1/5] 检查前置条件...${NC}"

if ! command -v docker &> /dev/null; then
    echo -e "${RED}✗ Docker 未安装，请先安装 Docker${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Docker $(docker --version | cut -d' ' -f3 | tr -d ',')${NC}"

DISK_AVAILABLE=$(df "$PROJECT_DIR" | awk 'NR==2 {print $4}')
if [ "$DISK_AVAILABLE" -lt 5000000 ]; then
    echo -e "${RED}✗ 磁盘空间不足 5GB，请清理磁盘后再试${NC}"
    exit 1
fi
echo -e "${GREEN}✓ 磁盘空间充足 ($((DISK_AVAILABLE/1024/1024))GB 可用)${NC}"

# ---------- 处理 ui/dist ----------
echo -e "\n${YELLOW}[2/5] 处理前端构建目录...${NC}"

# 注意: Dockerfile 检测到 ui/dist 存在时会跳过 npm 构建
# 但当前 ui/dist 只有 admin 构建，缺少 chat 构建
# 因此需要先重命名 dist，让 Dockerfile 执行完整的构建流程
if [ -d "ui/dist" ]; then
    echo -e "${YELLOW}! ui/dist 已存在（仅有 admin 构建，缺少 chat 构建）${NC}"
    echo -e "${YELLOW}! 为了完整构建，将 dist 重命名为 dist.bak${NC}"
    mv ui/dist ui/dist.bak
    echo -e "${GREEN}✓ 已备份为 ui/dist.bak${NC}"
    echo -e "${GREEN}✓ Dockerfile 将执行完整的 npm 构建（admin + chat）${NC}"
else
    echo -e "${GREEN}✓ ui/dist 不存在，Dockerfile 将执行完整构建${NC}"
fi

# ---------- 配置 Docker 镜像加速 ----------
echo -e "\n${YELLOW}[3/5] 配置 Docker 镜像加速（中国网络优化）...${NC}"

DOCKER_CONFIG_FILE="/etc/docker/daemon.json"

# 检测当前 Docker 镜像加速配置
if [ -f "$DOCKER_CONFIG_FILE" ]; then
    echo -e "${GREEN}✓ 检测到 Docker 配置: $DOCKER_CONFIG_FILE${NC}"
    if grep -q "registry-mirrors" "$DOCKER_CONFIG_FILE" 2>/dev/null; then
        echo -e "${GREEN}✓ 镜像加速已配置${NC}"
    else
        echo -e "${YELLOW}! 建议添加 Docker 镜像加速, 执行:${NC}"
        echo -e "  sudo mkdir -p /etc/docker && cat <<EOF | sudo tee /etc/docker/daemon.json"
        echo '  {'
        echo '    "registry-mirrors": ['
        echo '      "https://docker.m.daocloud.io",'
        echo '      "https://mirror.ccs.tencentyun.com",'
        echo '      "https://docker.nju.edu.cn"'
        echo '    ]'
        echo '  }'
        echo -e "  EOF"
        echo -e "  sudo systemctl daemon-reload && sudo systemctl restart docker"
    fi
fi

# ---------- 拉取或构建基础镜像 ----------
echo -e "\n${YELLOW}[4/5] 准备基础镜像...${NC}"

BASE_IMAGE="ghcr.io/1panel-dev/maxkb-base:python3.11-pg17.10-20260525"

if docker image inspect "$BASE_IMAGE" &>/dev/null; then
    echo -e "${GREEN}✓ 基础镜像已存在于本地缓存${NC}"
else
    echo -e "${YELLOW}正在拉取基础镜像 (ghcr.io)，中国网络可能较慢...${NC}"
    echo -e "${YELLOW}如拉取失败，可尝试:${NC}"
    echo -e "${YELLOW}  1. 配置 Docker 代理${NC}"
    echo -e "${YELLOW}  2. 使用本脚本的 --build-base 参数从源码构建${NC}"
    echo ""

    # 尝试拉取，最多重试3次
    MAX_RETRIES=3
    RETRY_DELAY=10
    PULL_SUCCESS=false

    for i in $(seq 1 $MAX_RETRIES); do
        echo -e "${YELLOW}尝试拉取 ($i/$MAX_RETRIES)...${NC}"
        if docker pull "$BASE_IMAGE"; then
            PULL_SUCCESS=true
            break
        fi
        echo -e "${RED}拉取失败，$RETRY_DELAY 秒后重试...${NC}"
        sleep $RETRY_DELAY
    done

    if [ "$PULL_SUCCESS" = false ]; then
        echo -e "${YELLOW}! 拉取基础镜像失败，尝试从 Dockerfile-base 构建...${NC}"
        echo -e "${YELLOW}! 这需要额外的时间，且需要能访问 Docker Hub${NC}"

        # 检查是否有 Dockerfile-base
        if [ -f "$SCRIPT_DIR/Dockerfile-base" ]; then
            echo -e "${YELLOW}正在构建基础镜像...${NC}"
            docker build -f "$SCRIPT_DIR/Dockerfile-base" \
                -t "$BASE_IMAGE" \
                "$PROJECT_DIR"
            echo -e "${GREEN}✓ 基础镜像构建完成${NC}"
        else
            echo -e "${RED}✗ Dockerfile-base 不存在，无法构建基础镜像${NC}"
            echo -e "${RED}  请手动解决网络问题后重试${NC}"
            exit 1
        fi
    else
        echo -e "${GREEN}✓ 基础镜像拉取成功${NC}"
    fi
fi

# ---------- 构建应用镜像 ----------
echo -e "\n${YELLOW}[5/5] 构建 煤小聪 (MeixiaoCong) 应用镜像...${NC}"

# 版本标签
BUILD_TAG="meixiaocong:latest"
BUILD_AT=$(date '+%Y-%m-%d %H:%M:%S')
GITHUB_COMMIT=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")

echo -e "${YELLOW}Dockerfile: installer/Dockerfile${NC}"
echo -e "${YELLOW}版本标签:   ${BUILD_TAG}${NC}"

docker build \
    -f "$SCRIPT_DIR/Dockerfile" \
    -t "$BUILD_TAG" \
    --build-arg DOCKER_IMAGE_TAG="offline-build" \
    --build-arg BUILD_AT="$BUILD_AT" \
    --build-arg GITHUB_COMMIT="$GITHUB_COMMIT" \
    "$PROJECT_DIR"

echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}  ✅ 煤小聪 (MeixiaoCong) 镜像构建成功！${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e ""
echo -e "  镜像信息:"
docker images "$BUILD_TAG" --format "table {{.Repository}}:{{.Tag}}\t{{.Size}}\t{{.CreatedAt}}"
echo -e ""
echo -e "  🚀 下一步操作:"
echo -e "  1. 导出镜像为 tar 文件:"
echo -e "     ${BLUE}bash installer/save-offline.sh${NC}"
echo -e ""
echo -e "  2. 或者直接运行测试:"
echo -e "     ${BLUE}docker run -d --name=meixiaocong -p 3000:8080 \\${NC}"
echo -e "     ${BLUE}  -v meixiaocong-data:/opt/maxkb meixiaocong:latest${NC}"
echo -e ""
echo -e "  3. 打开浏览器访问: http://localhost:3000/admin/"
echo -e ""
