#!/usr/bin/env bash
# ============================================================================
# Qlib Optimizer 一键部署脚本 (Linux/MacOS)
# ============================================================================
# 功能：自动创建虚拟环境、安装依赖、配置项目
# 使用方法：bash setup.sh
# ============================================================================

set -e  # 遇到错误立即退出

# 解析命令行参数
USE_UV=false
USE_CONDA=false
SKIP_DEPENDENCIES=false
VERBOSE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --use-uv)
            USE_UV=true
            shift
            ;;
        --use-conda)
            USE_CONDA=true
            shift
            ;;
        --skip-dependencies)
            SKIP_DEPENDENCIES=true
            shift
            ;;
        --verbose)
            VERBOSE=true
            shift
            ;;
        --help)
            echo "使用方法: $0 [选项]"
            echo ""
            echo "选项:"
            echo "  --use-uv              使用 uv 创建虚拟环境（推荐）"
            echo "  --use-conda           使用 Conda 创建虚拟环境"
            echo "  --skip-dependencies   跳过依赖安装"
            echo "  --verbose             显示详细输出"
            echo "  --help                显示此帮助信息"
            exit 0
            ;;
        *)
            echo "未知选项: $1"
            echo "使用 --help 查看帮助"
            exit 1
            ;;
    esac
done

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# 输出函数
log_step() {
    echo -e "${CYAN}\n[$(date '+%H:%M:%S')] $1${NC}"
}

log_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

log_error() {
    echo -e "${RED}✗ $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

# 显示横幅
echo -e "${CYAN}"
cat << "EOF"

╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║      Qlib Optimizer 一键部署脚本 (Linux/MacOS)          ║
║                                                           ║
║      版本: 1.0.0                                         ║
║      日期: 2026-01-09                                     ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝

EOF
echo -e "${NC}"

# ============================================================================
# 步骤 1: 检查环境
# ============================================================================
log_step "检查系统环境..."

# 检查操作系统
OS_TYPE=$(uname -s)
echo "操作系统: $OS_TYPE"

# 检查 Python
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version)
    log_success "Python 已安装: $PYTHON_VERSION"

    # 检查 Python 版本
    PYTHON_MAJOR=$(python3 -c 'import sys; print(sys.version_info.major)')
    PYTHON_MINOR=$(python3 -c 'import sys; print(sys.version_info.minor)')

    if [ "$PYTHON_MAJOR" -lt 3 ] || [ "$PYTHON_MAJOR" -eq 3 -a "$PYTHON_MINOR" -lt 10 ]; then
        log_warning "建议使用 Python 3.10 或更高版本，当前版本: $PYTHON_VERSION"
    fi

    PYTHON_CMD="python3"
elif command -v python &> /dev/null; then
    PYTHON_VERSION=$(python --version)
    log_success "Python 已安装: $PYTHON_VERSION"
    PYTHON_CMD="python"
else
    log_error "Python 未安装"
    echo "请安装 Python 3.10 或更高版本"
    exit 1
fi

# 检查 pip
if command -v pip3 &> /dev/null; then
    PIP_CMD="pip3"
elif command -v pip &> /dev/null; then
    PIP_CMD="pip"
else
    log_error "pip 未安装"
    exit 1
fi

# 检查 Git
if command -v git &> /dev/null; then
    GIT_VERSION=$(git --version)
    log_success "Git 已安装: $GIT_VERSION"
else
    log_warning "Git 未安装（可选，用于克隆 qlib 仓库）"
fi

log_success "环境检查完成"

# ============================================================================
# 步骤 2: 创建必要的目录
# ============================================================================
log_step "创建项目目录结构..."

DIRECTORIES=(
    "data"
    "data/csv_output"
    "data/daily"
    "data/qlib_bin"
    "logs"
    "output"
    "output/predictions"
    "output/processing"
    "temp"
    "models"
)

for dir in "${DIRECTORIES[@]}"; do
    if [ ! -d "$dir" ]; then
        mkdir -p "$dir"
        echo "  创建目录: $dir"
    fi
done

log_success "目录创建完成"

# ============================================================================
# 步骤 3: 创建虚拟环境
# ============================================================================
if [ "$SKIP_DEPENDENCIES" = false ]; then
    log_step "创建虚拟环境..."

    VENV_PATH=".venv"

    if [ "$USE_CONDA" = true ]; then
        # 使用 Conda
        echo "使用 Conda 创建虚拟环境..."
        if command -v conda &> /dev/null; then
            conda create -n qlib_env python=3.12 -y
            log_success "Conda 环境创建完成"
            log_warning "请手动激活环境: conda activate qlib_env"
        else
            log_error "Conda 未安装"
            exit 1
        fi
    elif [ "$USE_UV" = true ]; then
        # 使用 uv
        echo "使用 uv 创建虚拟环境..."
        if command -v uv &> /dev/null; then
            log_success "uv 已安装"
        else
            echo "uv 未安装，正在安装..."
            if [ "$OS_TYPE" = "Darwin" ]; then
                # MacOS
                curl -LsSf https://astral.sh/uv/install.sh | sh
            else
                # Linux
                curl -LsSf https://astral.sh/uv/install.sh | sh
            fi

            # 添加 uv 到 PATH
            export PATH="$HOME/.cargo/bin:$PATH"
            log_success "uv 安装完成"
        fi

        uv venv "$VENV_PATH"
        log_success "虚拟环境创建完成"
    else
        # 使用标准 venv
        echo "使用 Python venv 创建虚拟环境..."
        $PYTHON_CMD -m venv "$VENV_PATH"
        log_success "虚拟环境创建完成"
    fi

    # ============================================================================
    # 步骤 4: 激活虚拟环境并安装依赖
    # ============================================================================
    if [ "$USE_CONDA" = false ]; then
        log_step "激活虚拟环境并安装依赖..."

        ACTIVATE_SCRIPT="$VENV_PATH/bin/activate"

        if [ -f "$ACTIVATE_SCRIPT" ]; then
            # 激活虚拟环境
            source "$ACTIVATE_SCRIPT"

            # 安装依赖
            echo "安装 Python 依赖包（这可能需要几分钟）..."

            if [ "$USE_UV" = true ]; then
                uv pip install -r requirements.txt
            else
                $PYTHON_CMD -m pip install --upgrade pip
                $PIP_CMD install -r requirements.txt
            fi

            log_success "依赖安装完成"
        else
            log_error "虚拟环境激活脚本未找到: $ACTIVATE_SCRIPT"
            exit 1
        fi
    fi
fi

# ============================================================================
# 步骤 5: 配置文件设置
# ============================================================================
log_step "配置文件设置..."

# 检查并创建配置文件
declare -A CONFIG_FILES=(
    ["config/db.example.yaml"]="config/db.yaml"
    [".env.example"]=".env"
    ["Optimizer_matlab/config/config_db.example.m"]="Optimizer_matlab/config/config_db.m"
)

for source in "${!CONFIG_FILES[@]}"; do
    target="${CONFIG_FILES[$source]}"

    if [ ! -f "$target" ]; then
        if [ -f "$source" ]; then
            cp "$source" "$target"
            log_success "配置文件已创建: $target"
            log_warning "请编辑 $target 填写实际配置信息"
        else
            log_warning "示例文件不存在: $source"
        fi
    else
        echo "  配置文件已存在: $target"
    fi
done

# 设置脚本执行权限
if [ -f "setup.sh" ]; then
    chmod +x setup.sh
fi

log_success "配置文件设置完成"

# ============================================================================
# 步骤 6: 克隆 Qlib 仓库（可选）
# ============================================================================
QLIB_DIR="qlib"
if [ ! -d "$QLIB_DIR" ]; then
    log_step "克隆 Qlib 仓库..."
    echo "Qlib 是必需的依赖，但仓库较大（约 100MB）"
    read -p "是否现在克隆 Qlib 仓库？ (y/n): " -n 1 -r
    echo

    if [[ $REPLY =~ ^[Yy]$ ]]; then
        if command -v git &> /dev/null; then
            git clone https://github.com/microsoft/qlib.git
            log_success "Qlib 仓库克隆完成"
        else
            log_error "Git 未安装，无法克隆 Qlib"
            echo "请手动克隆: git clone https://github.com/microsoft/qlib.git"
        fi
    else
        log_warning "跳过 Qlib 克隆，请稍后手动克隆"
    fi
else
    log_success "Qlib 仓库已存在"
fi

# ============================================================================
# 步骤 7: 验证安装
# ============================================================================
log_step "验证安装..."

VALIDATION_PASSED=true

# 检查关键包是否安装
REQUIRED_PACKAGES=("pandas" "numpy" "qlib" "sqlalchemy" "pymysql")
for package in "${REQUIRED_PACKAGES[@]}"; do
    if $PYTHON_CMD -c "import $package" 2>/dev/null; then
        log_success "  $package 已安装"
    else
        log_error "  $package 未安装"
        VALIDATION_PASSED=false
    fi
done

# ============================================================================
# 完成
# ============================================================================
echo -e "${GREEN}"
cat << "EOF"

╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║      🎉 安装完成！                                       ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝

EOF
echo -e "${NC}"

echo -e "${CYAN}下一步操作：${NC}\n"

cat << EOF

1. 配置数据库连接
   编辑以下文件并填写实际配置信息：
   - config/db.yaml              (Python 数据库配置)
   - .env                        (环境变量)
   - Optimizer_matlab/config/config_db.m  (MATLAB 数据库配置)

2. 配置路径
   编辑 config/paths.yaml，根据实际环境修改路径配置

3. 激活虚拟环境
   source $VENV_PATH/bin/activate

4. 准备数据
   python qlib_code/sql2csv.py         # 从数据库导出
   或
   python qlib_code/tushare2csv.py     # 从 Tushare 获取

5. 运行预测
   python qlib_code/run_daily_update.py --date 2025-01-09

6. 查看文档
   阅读 README.md 了解更多使用方法

EOF

if [ "$VALIDATION_PASSED" = false ]; then
    log_warning "部分验证未通过，请检查错误信息并重新安装依赖"
    exit 1
fi

log_success "部署脚本执行完成！"
