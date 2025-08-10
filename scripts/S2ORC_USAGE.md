# S2ORC-DOC2JSON 配置和使用指南

本文档说明如何使用提供的脚本来配置和使用 s2orc-doc2json 进行 PDF 到 JSON 的转换。

## 📋 前置要求

- Java（用于运行 GROBID 服务）
- Python 3.x
- Git

## 🚀 快速开始

### 1. 初始化设置

```bash
cd scripts
bash setup_s2orc.sh
```

这个脚本会：
- 克隆 s2orc-doc2json 仓库到上级目录
- 创建必要的临时和输出目录

### 2. 启动 GROBID 服务

在一个终端窗口中运行：

```bash
bash start_grobid.sh
```

⚠️ **重要**: 保持这个终端窗口打开，GROBID 服务需要在整个 PDF 处理过程中运行。

### 3. 转换 PDF 到 JSON

在另一个终端窗口中：

```bash
bash convert_pdf.sh <PDF文件路径> [输出名称]
```

例如：
```bash
bash convert_pdf.sh /path/to/my_paper.pdf MyPaper
```

这会将 JSON 文件保存到 `examples/MyPaper.json`

## 🔄 完整流程（从 PDF 到代码仓库）

如果你想要一步完成从 PDF 到最终代码仓库的整个过程：

```bash
bash pdf_to_repo.sh <PDF文件路径> <论文名称> [GPT版本]
```

例如：
```bash
bash pdf_to_repo.sh /path/to/paper.pdf "MyPaper" "qwen3-coder-plus"
```

这个脚本会自动执行以下步骤：
1. 转换 PDF 到 JSON
2. 预处理 JSON 文件
3. 执行 PaperCoder 的三个阶段（规划、分析、编码）
4. 生成最终的代码仓库

## 📁 输出文件结构

```
examples/
├── MyPaper.json              # 原始 JSON
└── MyPaper_cleaned.json      # 清理后的 JSON

outputs/
├── MyPaper/                  # 中间产物和分析结果
└── MyPaper_repo/            # 最终生成的代码仓库
```

## 🛠️ 脚本说明

### setup_s2orc.sh
- 一次性设置脚本
- 克隆和配置 s2orc-doc2json

### start_grobid.sh
- 启动 GROBID PDF 处理服务
- 必须在转换 PDF 之前运行

### convert_pdf.sh
- 将单个 PDF 转换为 JSON 格式
- 自动保存到 examples 目录

### pdf_to_repo.sh
- 完整的端到端流程
- 从 PDF 直接生成代码仓库

## ⚠️ 注意事项

1. **GROBID 服务**: 必须在转换 PDF 之前启动，并在整个过程中保持运行
2. **Java 要求**: GROBID 需要 Java 环境
3. **网络连接**: 首次运行时需要下载依赖
4. **API 密钥**: 确保设置了相应的 API 密钥（OpenAI 或其他）

## 🔍 故障排除

### GROBID 服务无法启动
- 确保安装了 Java
- 检查端口 8070 是否被占用

### PDF 转换失败
- 确保 GROBID 服务正在运行
- 检查 PDF 文件是否损坏
- 查看错误日志获取详细信息

### 权限错误
```bash
chmod +x *.sh
```
