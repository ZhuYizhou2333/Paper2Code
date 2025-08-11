# Scripts Directory - 脚本目录

这个目录包含了配置和使用 s2orc-doc2json 进行 PDF 转换的所有脚本。

## 📁 文件列表

| 脚本名称 | 用途 | 使用频率 |
|---------|------|----------|
| `S2ORC_USAGE.md` | **详细使用说明** | 参考 |
| `setup_env.sh` | 设置 Java 环境变量 | 每次使用 |
| `setup_s2orc.sh` | 初始化安装 s2orc-doc2json 和 Grobid | 仅一次 |
| `start_grobid.sh` | 启动 GROBID 服务 | 每次使用 |
| `convert_pdf.sh` | 转换 PDF 到 JSON | 按需 |
| `pdf_to_repo.sh` | 完整流程：PDF → 代码仓库 | 按需 |
| `test_setup.sh` | 测试配置是否正确 | 调试用 |
| `install_java_guide.sh` | Java 安装指南 | 故障排除 |

## 🚀 快速开始

### 首次设置
```bash
source setup_env.sh
bash setup_s2orc.sh
```

### 日常使用
```bash
# 终端 1：启动服务
source setup_env.sh && bash start_grobid.sh

# 终端 2：转换 PDF
source setup_env.sh && bash convert_pdf.sh your_paper.pdf
```

## 📖 详细说明

请查看 `S2ORC_USAGE.md` 获取完整的使用指南和故障排除信息。

## ⚠️ 重要提醒

1. **每次使用前**: `source setup_env.sh`
2. **保持服务运行**: Grobid 服务必须在转换过程中保持运行
3. **检查配置**: 如有问题运行 `bash test_setup.sh`
