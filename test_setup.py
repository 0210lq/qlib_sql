#!/usr/bin/env python3
"""
测试脚本：验证项目配置是否正确

功能：
1. 检查关键文件是否存在
2. 验证配置文件格式
3. 检查依赖是否可导入
"""

import os
import sys
from pathlib import Path

# 颜色输出
GREEN = '\033[92m'
RED = '\033[91m'
YELLOW = '\033[93m'
CYAN = '\033[96m'
END = '\033[0m'

def log_success(message):
    print(f"{GREEN}✓{END} {message}")

def log_error(message):
    print(f"{RED}✗{END} {message}")

def log_warning(message):
    print(f"{YELLOW}⚠{END} {message}")

def log_info(message):
    print(f"{CYAN}ℹ{END} {message}")

def check_file_exists(file_path, description):
    """检查文件是否存在"""
    if Path(file_path).exists():
        log_success(f"{description} 存在: {file_path}")
        return True
    else:
        log_error(f"{description} 不存在: {file_path}")
        return False

def check_directory_exists(dir_path, description):
    """检查目录是否存在"""
    if Path(dir_path).is_dir():
        log_success(f"{description} 存在: {dir_path}")
        return True
    else:
        log_warning(f"{description} 不存在: {dir_path}")
        return False

def check_imports():
    """检查关键依赖是否可导入"""
    print("\n" + "=" * 60)
    print("检查 Python 依赖包...")
    print("=" * 60)

    packages = [
        ("pandas", "数据处理"),
        ("numpy", "数值计算"),
        ("sqlalchemy", "数据库 ORM"),
        ("pymysql", "MySQL 驱动"),
        ("yaml", "YAML 解析"),
        ("qlib", "Qlib 量化框架"),
        ("lightgbm", "LightGBM 机器学习"),
        ("optuna", "超参数优化"),
    ]

    success_count = 0
    for package, description in packages:
        try:
            __import__(package)
            log_success(f"{description} ({package}) 已安装")
            success_count += 1
        except ImportError:
            log_error(f"{description} ({package}) 未安装")

    print(f"\n总计: {success_count}/{len(packages)} 个包已安装")
    return success_count == len(packages)

def check_config_files():
    """检查配置文件"""
    print("\n" + "=" * 60)
    print("检查配置文件...")
    print("=" * 60)

    config_files = [
        ("config/db.example.yaml", "数据库配置示例", True),
        ("config/paths.yaml", "路径配置", True),
        (".env.example", "环境变量示例", True),
        ("Optimizer_matlab/config/config_db.example.m", "MATLAB 配置示例", True),
        ("config/db.yaml", "数据库配置（实际）", False),
        (".env", "环境变量（实际）", False),
    ]

    for file_path, description, required in config_files:
        if Path(file_path).exists():
            log_success(f"{description}: {file_path}")
        else:
            if required:
                log_error(f"{description} 缺失: {file_path}")
            else:
                log_warning(f"{description} 未创建（首次使用需要从示例复制）: {file_path}")

def check_project_structure():
    """检查项目结构"""
    print("\n" + "=" * 60)
    print("检查项目结构...")
    print("=" * 60)

    directories = [
        ("config", "配置目录"),
        ("qlib_code", "Python 代码"),
        ("Optimizer_matlab", "MATLAB 优化器"),
        ("docs", "文档目录"),
    ]

    for dir_path, description in directories:
        check_directory_exists(dir_path, description)

    # 检查脚本文件
    scripts = [
        ("setup.ps1", "Windows 部署脚本"),
        ("setup.sh", "Linux 部署脚本"),
        ("README.md", "项目说明文档"),
        ("requirements.txt", "Python 依赖清单"),
    ]

    for file_path, description in scripts:
        check_file_exists(file_path, description)

def check_yaml_syntax():
    """检查 YAML 配置文件语法"""
    print("\n" + "=" * 60)
    print("验证 YAML 配置文件语法...")
    print("=" * 60)

    try:
        import yaml

        yaml_files = [
            "config/db.example.yaml",
            "config/paths.yaml",
        ]

        for yaml_file in yaml_files:
            if Path(yaml_file).exists():
                try:
                    with open(yaml_file, 'r', encoding='utf-8') as f:
                        yaml.safe_load(f)
                    log_success(f"{yaml_file} 语法正确")
                except yaml.YAMLError as e:
                    log_error(f"{yaml_file} 语法错误: {e}")
            else:
                log_warning(f"{yaml_file} 不存在，跳过验证")
    except ImportError:
        log_warning("PyYAML 未安装，跳过 YAML 语法检查")

def main():
    """主函数"""
    print(f"""
{CYAN}╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║      Qlib Optimizer 配置验证脚本                         ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝{END}
    """)

    # 检查项目结构
    check_project_structure()

    # 检查配置文件
    check_config_files()

    # 检查 YAML 语法
    check_yaml_syntax()

    # 检查依赖
    check_imports()

    # 总结
    print("\n" + "=" * 60)
    print("验证完成！")
    print("=" * 60)

    print(f"""
{CYAN}下一步操作：{END}

1. 如果配置文件缺失，请从示例文件复制：
   cp .env.example .env
   cp config/db.example.yaml config/db.yaml

2. 编辑配置文件，填写实际配置信息：
   - .env (数据库密码、API Token)
   - config/db.yaml (数据库配置)
   - config/paths.yaml (路径配置)

3. 如果依赖包缺失，请安装：
   pip install -r requirements.txt

4. 运行项目：
   python qlib_code/run_daily_update.py --date 2025-01-09
    """)

if __name__ == "__main__":
    main()
