# 更新日志

本文件记录项目的所有重要变更。

格式基于 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.0.0/)，
并且本项目遵循 [语义化版本](https://semver.org/lang/zh-CN/)。

## [未发布] - 2026-01-09

### 新增

#### 部署和配置
- ✨ 添加一键部署脚本 `setup.ps1` (Windows PowerShell)
- ✨ 添加一键部署脚本 `setup.sh` (Linux/MacOS)
- ✨ 添加环境变量配置示例 `.env.example`
- ✨ 添加数据库配置示例 `config/db.example.yaml`
- ✨ 添加 MATLAB 配置示例 `Optimizer_matlab/config/config_db.example.m`
- ✨ 添加配置验证脚本 `test_setup.py`

#### 文档
- 📝 创建代码审查报告 `docs/CODE_REVIEW.md`
- 📝 创建更新日志 `CHANGELOG.md`
- 📝 大幅更新 `README.md`，添加：
  - 一键部署使用说明
  - 安全注意事项章节
  - 配置文件详细说明
  - 代码质量和最佳实践章节
  - 贡献指南
  - 许可证和联系方式

### 改进

#### 安全性
- 🔒 更新 `.gitignore`，添加：
  - `.env` 和 `.env.*.local` (环境变量)
  - `.claude/` 和 `.claude_history` (Claude Code 上下文)
  - `data/`、`output/`、`models/` (数据和模型目录)
- 🔒 README 中添加安全警告，说明硬编码凭证问题
- 🔒 提供环境变量管理方案

#### 项目结构
- 📁 创建 `docs/` 目录用于存放文档
- 📁 规范化配置文件结构

#### 依赖管理
- 🔧 修复 `requirements.txt` 编码问题 (从 UTF-16 转换为 UTF-8)

### 已知问题

#### 安全问题（需立即修复）
- ⚠️ `qlib_code/get_index_component.py:51-56` 存在硬编码的数据库凭证
- ⚠️ `qlib_code/tushare2csv.py:19` 存在硬编码的 Tushare API Token
- ⚠️ `qlib_code/sql2csv.py:81-89` 和 `update_latest_days.py:142-150` 存在 SQL 注入风险

#### 代码质量问题（建议改进）
- 📝 大多数函数缺少类型注解
- 📝 大多数函数缺少文档字符串
- 📝 异常处理不统一，存在裸露的 `except:`
- 📝 命名规范不统一
- 📝 存在重复代码（`QlibDataConverter` 类）
- 📝 日志记录方式不统一

详细问题列表和改进建议请参考 `docs/CODE_REVIEW.md`。

### 部署说明

#### 使用一键部署脚本

**Windows:**
```powershell
# 使用 uv（推荐）
.\setup.ps1 -UseUv

# 或使用标准 venv
.\setup.ps1
```

**Linux/MacOS:**
```bash
# 赋予执行权限
chmod +x setup.sh

# 使用 uv（推荐）
./setup.sh --use-uv

# 或使用标准 venv
./setup.sh
```

#### 手动配置

1. 复制配置文件：
   ```bash
   cp .env.example .env
   cp config/db.example.yaml config/db.yaml
   cp Optimizer_matlab/config/config_db.example.m Optimizer_matlab/config/config_db.m
   ```

2. 编辑配置文件，填写实际的数据库密码、API Token 等敏感信息

3. 根据实际环境修改 `config/paths.yaml` 中的路径

#### 验证配置

运行验证脚本检查配置是否正确：
```bash
python test_setup.py
```

### 下一步计划

#### 短期（1-2周）
- 🔴 移除所有硬编码的敏感信息
- 🔴 修复 SQL 注入漏洞
- 🔴 更新已泄露的数据库密码和 API Token

#### 中期（1个月）
- 🟡 为核心模块添加类型注解
- 🟡 统一异常处理
- 🟡 添加文档字符串
- 🟡 统一命名规范

#### 长期（2-3个月）
- 🟢 优化依赖管理
- 🟢 提取重复代码
- 🟢 标准化日志记录
- 🟢 编写单元测试
- 🟢 配置 CI/CD

### 贡献者

- Claude Code - 代码审查、部署脚本、文档更新

---

## [1.0.0] - 2026-01-09 之前

### 初始版本

- ✅ Qlib 数据处理流程
- ✅ 模型训练和预测
- ✅ MATLAB 优化器集成
- ✅ 数据库导入导出工具
- ✅ 超参数优化（Optuna）
- ✅ 基础项目文档

---

[未发布]: https://github.com/yourusername/qlib-optimizer/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/yourusername/qlib-optimizer/releases/tag/v1.0.0
