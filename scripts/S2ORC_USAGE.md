# S2ORC-DOC2JSON 配置和使用指南

本文档说明如何使用提供的脚本来配置和使用 s2orc-doc2json 进行 PDF 到 JSON 的转换。

## ⚡ 快速启动指南

### 首次使用（完整设置）

```bash
# 1. 进入脚本目录
cd /usr/home/yzzhu/Paper2Code/scripts

# 2. 设置环境变量（给所有脚本添加执行权限）
chmod +x *.sh

# 3. 设置 Java 环境
source setup_env.sh

# 4. 初始化 s2orc-doc2json 和 Grobid（需要几分钟）
bash setup_s2orc.sh

# 5. 测试配置（可选）
bash test_setup.sh
```

### 日常使用（每次转换 PDF 时）

**终端 1 - 启动服务：**
```bash
cd /usr/home/yzzhu/Paper2Code/scripts
source setup_env.sh
bash start_grobid.sh
# 保持这个终端打开！
```

**终端 2 - 转换 PDF：**
```bash
cd /usr/home/yzzhu/Paper2Code/scripts
source setup_env.sh

# 转换单个 PDF
bash convert_pdf.sh /path/to/your/paper.pdf YourPaperName

# 或者运行完整流程（PDF → 代码仓库）
bash pdf_to_repo.sh /path/to/your/paper.pdf "YourPaperName"
```

### 💡 一键命令

如果你想要最简单的方式，可以创建一个启动脚本：

```bash
# 创建快捷启动脚本
echo '#!/bin/bash
cd /usr/home/yzzhu/Paper2Code/scripts
source setup_env.sh
echo "✅ 环境已设置，选择操作："
echo "1. 启动 Grobid 服务: bash start_grobid.sh"  
echo "2. 转换 PDF: bash convert_pdf.sh <PDF路径> <名称>"
echo "3. 完整流程: bash pdf_to_repo.sh <PDF路径> <名称>"
echo "4. 测试配置: bash test_setup.sh"
bash' > ~/papercoder.sh

chmod +x ~/papercoder.sh
```

以后只需要运行 `~/papercoder.sh` 即可。

---

## 📋 前置要求

- **Java 11 或更高版本**（用于运行 GROBID 服务）
- Python 3.x
- Git

### 安装 Java

如果系统没有安装 Java，请运行以下命令安装：

#### Ubuntu/Debian:
```bash
sudo apt update
sudo apt install openjdk-11-jdk
```

#### CentOS/RHEL:
```bash
sudo yum install java-11-openjdk-devel
```

#### 验证 Java 安装:
```bash
java -version
```

## 🚀 快速开始

### 1. 初始化设置（仅需运行一次）

```bash
cd scripts

# 设置环境变量
source setup_env.sh

# 初始化 s2orc-doc2json 和 Grobid
bash setup_s2orc.sh
```

第一次运行 `setup_s2orc.sh` 会：
- 安装 Python 依赖
- 下载并构建 Grobid（可能需要几分钟）
- 创建必要的目录结构

### 2. 启动 GROBID 服务

**每次使用前都需要启动服务**，在一个终端窗口中运行：

```bash
# 确保环境变量已设置
source setup_env.sh

# 启动 Grobid 服务
bash start_grobid.sh
```

⚠️ **重要**: 
- 保持这个终端窗口打开，GROBID 服务需要在整个 PDF 处理过程中运行
- 看到 "91% EXECUTING" 是正常的，表示服务已准备就绪

### 3. 转换 PDF 到 JSON

在**另一个新的终端窗口**中：

```bash
cd scripts

# 设置环境变量
source setup_env.sh

# 转换 PDF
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
# 第一步：启动 Grobid 服务（在一个终端中）
cd scripts
source setup_env.sh
bash start_grobid.sh

# 第二步：在另一个终端中运行完整流程
cd scripts
source setup_env.sh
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

### ⚠️ 重要注意事项

1. **环境变量**: 每次打开新终端都需要运行 `source setup_env.sh`
2. **Grobid 服务**: 必须保持运行状态
3. **API 密钥**: 确保设置了相应的 API 密钥（OpenAI 或其他）

### 🚀 一键启动脚本

为了方便使用，你可以创建一个一键启动脚本：

```bash
# 创建快捷脚本
echo '#!/bin/bash
cd /usr/home/yzzhu/Paper2Code/scripts
source setup_env.sh
echo "✅ 环境已设置，现在可以运行 PDF 转换了"
bash' > ~/start_papercoder.sh

chmod +x ~/start_papercoder.sh
```

以后只需要运行 `~/start_papercoder.sh` 就可以快速开始工作。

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

### setup_env.sh
- 设置 Java 环境变量
- **每次打开新终端都需要运行**: `source setup_env.sh`

### setup_s2orc.sh
- 一次性设置脚本
- 克隆和配置 s2orc-doc2json
- 下载和构建 Grobid

### start_grobid.sh
- 启动 GROBID PDF 处理服务
- 必须在转换 PDF 之前运行并保持运行状态

### convert_pdf.sh
- 将单个 PDF 转换为 JSON 格式
- 自动保存到 examples 目录

### pdf_to_repo.sh
- 完整的端到端流程
- 从 PDF 直接生成代码仓库

### install_java_guide.sh
- Java 安装指南（如果自动安装失败时使用）

## ⚠️ 注意事项

1. **Java 环境**: 
   - 每次打开新终端都需要运行 `source setup_env.sh`
   - 或者将 Java 环境变量添加到 `~/.bashrc` 中

2. **GROBID 服务**: 
   - 必须在转换 PDF 之前启动，并在整个过程中保持运行
   - 看到 "91% EXECUTING" 是正常现象，表示服务就绪

3. **网络连接**: 
   - 首次运行时需要下载 Grobid 和相关依赖
   - 需要稳定的网络连接

4. **API 密钥**: 
   - 确保设置了相应的 API 密钥（OpenAI 或其他）
   - 运行完整流程时需要

5. **磁盘空间**: 
   - Grobid 下载和构建需要约 500MB 空间
   - 确保有足够的磁盘空间

## 📝 常用命令速查

```bash
# 初始化（只需运行一次）
cd scripts && source setup_env.sh && bash setup_s2orc.sh

# 启动服务（每次使用前）
cd scripts && source setup_env.sh && bash start_grobid.sh

# 转换 PDF（在新终端中）
cd scripts && source setup_env.sh && bash convert_pdf.sh your_paper.pdf

# 完整流程（在新终端中）
cd scripts && source setup_env.sh && bash pdf_to_repo.sh your_paper.pdf "PaperName"
```

## 🔍 故障排除

### GROBID 服务无法启动
- 确保安装了 Java
- 检查端口 8070 是否被占用

### PDF 转换失败
- 确保 GROBID 服务正在运行
- 检查 PDF 文件是否损坏
- 查看错误日志获取详细信息

## 🔍 故障排除

### GROBID 服务无法启动
```bash
# 检查 Java 是否正确安装
java -version

# 如果 Java 未找到，设置环境
source setup_env.sh

# 重新构建 Grobid
cd /usr/home/yzzhu/grobid-0.7.3
./gradlew clean install
```

### PDF 转换失败
```bash
# 1. 确保 Grobid 服务正在运行
curl http://localhost:8070

# 2. 检查 PDF 文件是否存在且可读
ls -la /path/to/your/pdf

# 3. 查看详细错误信息
bash convert_pdf.sh /path/to/your/pdf -v
```

### Python 环境问题
```bash
# 重新安装 Python 依赖
cd /usr/home/yzzhu/Paper2Code/s2orc-doc2json
pip install -r requirements.txt
python setup.py develop
```

### 权限错误
```bash
# 给所有脚本添加执行权限
cd /usr/home/yzzhu/Paper2Code/scripts
chmod +x *.sh
```

### 端口被占用
```bash
# 检查端口 8070 是否被占用
lsof -i :8070

# 如果被占用，杀死进程
sudo kill -9 $(lsof -t -i:8070)
```

### 环境变量丢失
```bash
# 每次打开新终端都需要设置
source /usr/home/yzzhu/Paper2Code/scripts/setup_env.sh

# 或者添加到 bashrc（永久生效）
echo 'source /usr/home/yzzhu/Paper2Code/scripts/setup_env.sh' >> ~/.bashrc
```

## 📞 获取帮助

如果遇到其他问题：

1. **运行测试脚本**: `bash test_setup.sh`
2. **查看日志**: Grobid 服务终端的输出
3. **检查文件**: 确保所有必要文件都存在
4. **重新设置**: 删除相关目录后重新运行 `setup_s2orc.sh`

## 📚 相关链接

- [s2orc-doc2json GitHub](https://github.com/allenai/s2orc-doc2json)
- [GROBID 官方文档](https://grobid.readthedocs.io/)
- [Paper2Code 项目](https://github.com/going-doer/Paper2Code)
