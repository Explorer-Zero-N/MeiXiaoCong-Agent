#!/bin/bash
# ============================================================
# 煤小聪 (MeixiaoCong) Docker 镜像导出脚本
# 功能: 将构建好的 Docker 镜像导出为 tar 文件，用于离线传输
# 用法: bash installer/save-offline.sh [输出路径]
# ============================================================
set -e

GREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# 默认输出路径
OUTPUT_DIR="${1:-$PROJECT_DIR}"
OUTPUT_FILE="$OUTPUT_DIR/meixiaocong-offline-image.tar"

mkdir -p "$OUTPUT_DIR"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  煤小聪 (MeixiaoCong) Docker 镜像导出${NC}"
echo -e "${BLUE}========================================${NC}"

# 检测镜像是否存在
IMAGE_NAME="meixiaocong:latest"
if ! docker image inspect "$IMAGE_NAME" &>/dev/null; then
    echo -e "${YELLOW}! 未找到 $IMAGE_NAME，尝试查找其他 meixiaocong 镜像...${NC}"
    IMAGE_NAME=$(docker images --format "{{.Repository}}:{{.Tag}}" | grep "meixiaocong" | head -1)
    if [ -z "$IMAGE_NAME" ]; then
        echo -e "${RED}✗ 未找到任何 meixiaocong 镜像，请先执行 build-offline.sh${NC}"
        exit 1
    fi
    echo -e "${GREEN}✓ 使用: $IMAGE_NAME${NC}"
fi

IMAGE_SIZE=$(docker images "$IMAGE_NAME" --format "{{.Size}}")
echo -e "镜像: ${BLUE}$IMAGE_NAME${NC}"
echo -e "大小: ${YELLOW}$IMAGE_SIZE${NC}"
echo -e "输出: ${BLUE}${OUTPUT_FILE}.gz${NC}"

echo ""
echo -e "${YELLOW}正在导出镜像，这可能需要几分钟...${NC}"

# 使用 pigz 加速压缩（如果可用）
if command -v pigz &> /dev/null; then
    echo -e "${GREEN}✓ 检测到 pigz，使用并行压缩${NC}"
    docker save "$IMAGE_NAME" | pigz -p $(nproc) > "${OUTPUT_FILE}.gz"
    FINAL_FILE="${OUTPUT_FILE}.gz"
else
    docker save -o "$OUTPUT_FILE" "$IMAGE_NAME"
    # 尝试 gzip 压缩
    echo -e "${YELLOW}正在压缩，请稍候...${NC}"
    gzip -f "$OUTPUT_FILE"
    FINAL_FILE="${OUTPUT_FILE}.gz"
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  ✅ 镜像导出成功！${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "  文件: ${BLUE}$FINAL_FILE${NC}"
FINAL_SIZE=$(du -h "$FINAL_FILE" | cut -f1)
echo -e "  大小: ${YELLOW}$FINAL_SIZE${NC}"
echo ""
echo -e "  📦 下一步操作:"
echo -e "  1. 将文件拷贝到 U 盘:"
echo -e "     ${BLUE}cp $FINAL_FILE /path/to/usb/${NC}"
echo -e ""
echo -e "  2. 在离线服务器上加载:"
echo -e "     ${BLUE}gunzip -c meixiaocong-offline-image.tar.gz | docker load${NC}"
echo -e "     或: ${BLUE}docker load -i meixiaocong-offline-image.tar.gz${NC}"
echo -e ""
echo -e "  3. 运行容器:"
echo -e "     ${BLUE}docker compose up -d${NC}"
echo -e "     或: ${BLUE}docker run -d --name=meixiaocong -p 3000:8080 \\${NC}"
echo -e "     ${BLUE}  -v meixiaocong-data:/opt/maxkb meixiaocong:latest${NC}"
echo -e ""
echo -e "  4. 浏览器访问: ${BLUE}http://<服务器IP>:3000/admin/${NC}"
echo ""
