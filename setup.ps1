# ============================================================================
# Qlib Optimizer 一键部署脚本 (Windows PowerShell)
# ============================================================================
# 功能：自动创建虚拟环境、安装依赖、配置项目
# 使用方法：在 PowerShell 中运行 .\setup.ps1
# ============================================================================

param(
    [switch]$UseUv = $false,
    [switch]$UseConda = $false,
    [switch]$SkipDependencies = $false,
    [switch]$Verbose = $false
)

# 设置错误时停止
$ErrorActionPreference = "Stop"

# 颜色输出函数
function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    Write-Host $Message -ForegroundColor $Color
}

function Write-Step {
    param([string]$Message)
    Write-ColorOutput "`n[$(Get-Date -Format 'HH:mm:ss')] $Message" "Cyan"
}

function Write-Success {
    param([string]$Message)
    Write-ColorOutput "✓ $Message" "Green"
}

function Write-Error-Custom {
    param([string]$Message)
    Write-ColorOutput "✗ $Message" "Red"
}

function Write-Warning-Custom {
    param([string]$Message)
    Write-ColorOutput "⚠ $Message" "Yellow"
}

# 显示横幅
Write-Host @"

╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║      Qlib Optimizer 一键部署脚本 (Windows)               ║
║                                                           ║
║      版本: 1.0.0                                         ║
║      日期: 2026-01-09                                     ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝

"@ -ForegroundColor Cyan

# ============================================================================
# 步骤 1: 检查环境
# ============================================================================
Write-Step "检查系统环境..."

# 检查 PowerShell 版本
$psVersion = $PSVersionTable.PSVersion
Write-Host "PowerShell 版本: $psVersion"
if ($psVersion.Major -lt 5) {
    Write-Error-Custom "需要 PowerShell 5.0 或更高版本"
    exit 1
}

# 检查 Python
try {
    $pythonVersion = & python --version 2>&1
    Write-Success "Python 已安装: $pythonVersion"

    # 检查 Python 版本是否 >= 3.10
    $versionMatch = $pythonVersion -match '(\d+)\.(\d+)'
    if ($versionMatch) {
        $major = [int]$Matches[1]
        $minor = [int]$Matches[2]
        if ($major -lt 3 -or ($major -eq 3 -and $minor -lt 10)) {
            Write-Warning-Custom "建议使用 Python 3.10 或更高版本，当前版本: $pythonVersion"
        }
    }
} catch {
    Write-Error-Custom "Python 未安装或未添加到 PATH"
    Write-Host "请从 https://www.python.org/downloads/ 下载并安装 Python 3.10+"
    exit 1
}

# 检查 Git
try {
    $gitVersion = & git --version 2>&1
    Write-Success "Git 已安装: $gitVersion"
} catch {
    Write-Warning-Custom "Git 未安装（可选，用于克隆 qlib 仓库）"
}

Write-Success "环境检查完成"

# ============================================================================
# 步骤 2: 创建必要的目录
# ============================================================================
Write-Step "创建项目目录结构..."

$directories = @(
    "data",
    "data/csv_output",
    "data/daily",
    "data/qlib_bin",
    "logs",
    "output",
    "output/predictions",
    "output/processing",
    "temp",
    "models"
)

foreach ($dir in $directories) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "  创建目录: $dir"
    }
}

Write-Success "目录创建完成"

# ============================================================================
# 步骤 3: 创建虚拟环境
# ============================================================================
if (-not $SkipDependencies) {
    Write-Step "创建虚拟环境..."

    $venvPath = ".venv"

    if ($UseConda) {
        # 使用 Conda
        Write-Host "使用 Conda 创建虚拟环境..."
        try {
            & conda create -n qlib_env python=3.12 -y
            Write-Success "Conda 环境创建完成"
            Write-Warning-Custom "请手动激活环境: conda activate qlib_env"
        } catch {
            Write-Error-Custom "Conda 环境创建失败: $_"
            exit 1
        }
    } elseif ($UseUv) {
        # 使用 uv
        Write-Host "使用 uv 创建虚拟环境..."
        try {
            # 检查 uv 是否安装
            & uv --version 2>&1 | Out-Null
            Write-Success "uv 已安装"
        } catch {
            Write-Host "uv 未安装，正在安装..."
            try {
                Invoke-Expression (Invoke-WebRequest -Uri "https://astral.sh/uv/install.ps1" -UseBasicParsing).Content
                Write-Success "uv 安装完成"
            } catch {
                Write-Error-Custom "uv 安装失败，请手动安装: pip install uv"
                exit 1
            }
        }

        & uv venv $venvPath
        Write-Success "虚拟环境创建完成"
    } else {
        # 使用标准 venv
        Write-Host "使用 Python venv 创建虚拟环境..."
        & python -m venv $venvPath
        Write-Success "虚拟环境创建完成"
    }

    # ============================================================================
    # 步骤 4: 激活虚拟环境并安装依赖
    # ============================================================================
    if (-not $UseConda) {
        Write-Step "激活虚拟环境并安装依赖..."

        $activateScript = Join-Path $venvPath "Scripts\Activate.ps1"

        if (Test-Path $activateScript) {
            # 激活虚拟环境
            & $activateScript

            # 安装依赖
            Write-Host "安装 Python 依赖包（这可能需要几分钟）..."

            if ($UseUv) {
                & uv pip install -r requirements.txt
            } else {
                & python -m pip install --upgrade pip
                & pip install -r requirements.txt
            }

            Write-Success "依赖安装完成"
        } else {
            Write-Error-Custom "虚拟环境激活脚本未找到: $activateScript"
            exit 1
        }
    }
}

# ============================================================================
# 步骤 5: 配置文件设置
# ============================================================================
Write-Step "配置文件设置..."

# 检查并创建配置文件
$configFiles = @(
    @{Source = "config\db.example.yaml"; Target = "config\db.yaml"; Name = "数据库配置"},
    @{Source = ".env.example"; Target = ".env"; Name = "环境变量"},
    @{Source = "Optimizer_matlab\config\config_db.example.m"; Target = "Optimizer_matlab\config\config_db.m"; Name = "MATLAB 数据库配置"}
)

foreach ($config in $configFiles) {
    if (-not (Test-Path $config.Target)) {
        if (Test-Path $config.Source) {
            Copy-Item $config.Source $config.Target
            Write-Success "$($config.Name) 已创建: $($config.Target)"
            Write-Warning-Custom "请编辑 $($config.Target) 填写实际配置信息"
        } else {
            Write-Warning-Custom "$($config.Name) 示例文件不存在: $($config.Source)"
        }
    } else {
        Write-Host "  $($config.Name) 已存在: $($config.Target)"
    }
}

# ============================================================================
# 步骤 6: 克隆 Qlib 仓库（可选）
# ============================================================================
$qlibDir = "qlib"
if (-not (Test-Path $qlibDir)) {
    Write-Step "克隆 Qlib 仓库..."
    Write-Host "Qlib 是必需的依赖，但仓库较大（约 100MB）"
    $response = Read-Host "是否现在克隆 Qlib 仓库？ (y/n)"

    if ($response -eq 'y' -or $response -eq 'Y') {
        try {
            & git clone https://github.com/microsoft/qlib.git
            Write-Success "Qlib 仓库克隆完成"
        } catch {
            Write-Error-Custom "Qlib 克隆失败: $_"
            Write-Host "您可以稍后手动克隆: git clone https://github.com/microsoft/qlib.git"
        }
    } else {
        Write-Warning-Custom "跳过 Qlib 克隆，请稍后手动克隆"
    }
} else {
    Write-Success "Qlib 仓库已存在"
}

# ============================================================================
# 步骤 7: 验证安装
# ============================================================================
Write-Step "验证安装..."

$validationPassed = $true

# 检查关键包是否安装
$requiredPackages = @("pandas", "numpy", "qlib", "sqlalchemy", "pymysql")
foreach ($package in $requiredPackages) {
    try {
        & python -c "import $package" 2>&1 | Out-Null
        Write-Success "  $package 已安装"
    } catch {
        Write-Error-Custom "  $package 未安装"
        $validationPassed = $false
    }
}

# ============================================================================
# 完成
# ============================================================================
Write-Host @"

╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║      🎉 安装完成！                                       ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝

"@ -ForegroundColor Green

Write-Host @"
下一步操作：
"@ -ForegroundColor Cyan

Write-Host @"

1. 配置数据库连接
   编辑以下文件并填写实际配置信息：
   - config\db.yaml        (Python 数据库配置)
   - .env                  (环境变量)
   - Optimizer_matlab\config\config_db.m  (MATLAB 数据库配置)

2. 配置路径
   编辑 config\paths.yaml，根据实际环境修改路径配置

3. 激活虚拟环境
   $venvPath\Scripts\Activate.ps1

4. 准备数据
   python qlib_code\sql2csv.py         # 从数据库导出
   或
   python qlib_code\tushare2csv.py     # 从 Tushare 获取

5. 运行预测
   python qlib_code\run_daily_update.py --date 2025-01-09

6. 查看文档
   阅读 README.md 了解更多使用方法

"@

if (-not $validationPassed) {
    Write-Warning-Custom "部分验证未通过，请检查错误信息并重新安装依赖"
    exit 1
}

Write-Success "部署脚本执行完成！"
