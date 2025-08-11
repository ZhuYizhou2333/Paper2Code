#!/bin/bash
# Quick test script to verify s2orc-doc2json setup

echo "🧪 测试 s2orc-doc2json 配置..."
echo "================================"

# Test Java
echo "1. 检查 Java 环境..."
if [ -d "/usr/home/yzzhu/jdk-11" ]; then
    export JAVA_HOME=/usr/home/yzzhu/jdk-11
    export PATH=$JAVA_HOME/bin:$PATH
fi

if command -v java &> /dev/null; then
    echo "   ✅ Java 已安装: $(java -version 2>&1 | head -n 1)"
else
    echo "   ❌ Java 未找到"
    exit 1
fi

# Test s2orc-doc2json
echo "2. 检查 s2orc-doc2json..."
if [ -d "../s2orc-doc2json" ]; then
    echo "   ✅ s2orc-doc2json 目录存在"
    
    # Check if Python setup is done
    if python -c "import doc2json" 2>/dev/null; then
        echo "   ✅ doc2json Python 包已安装"
    else
        echo "   ⚠️  doc2json Python 包未安装，运行 setup_s2orc.sh"
    fi
else
    echo "   ❌ s2orc-doc2json 目录不存在，请运行 setup_s2orc.sh"
fi

# Test Grobid
echo "3. 检查 Grobid..."
if [ -d "$HOME/grobid-0.7.3" ]; then
    echo "   ✅ Grobid 已安装在 $HOME/grobid-0.7.3"
else
    echo "   ❌ Grobid 未安装，请运行 setup_s2orc.sh"
fi

# Test Grobid service
echo "4. 检查 Grobid 服务状态..."
if curl -s http://localhost:8070 >/dev/null 2>&1; then
    echo "   ✅ Grobid 服务正在运行 (http://localhost:8070)"
else
    echo "   ⚠️  Grobid 服务未运行，需要执行: bash start_grobid.sh"
fi

# Test example PDF
echo "5. 检查示例文件..."
if [ -f "../examples/Transformer.pdf" ]; then
    echo "   ✅ 找到示例 PDF 文件"
    
    if curl -s http://localhost:8070 >/dev/null 2>&1; then
        echo "   💡 可以测试转换: bash convert_pdf.sh ../examples/Transformer.pdf TestTransformer"
    fi
else
    echo "   ⚠️  未找到示例 PDF 文件"
fi

echo ""
echo "🎯 测试完成！"
echo ""

if curl -s http://localhost:8070 >/dev/null 2>&1; then
    echo "✅ 系统就绪，可以开始转换 PDF"
    echo "📖 使用方法: bash convert_pdf.sh <PDF文件路径> [输出名称]"
else
    echo "🚀 下一步: 启动 Grobid 服务"
    echo "📖 运行: bash start_grobid.sh"
fi
