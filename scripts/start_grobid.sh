#!/bin/bash
# Start GROBID service for PDF processing
# This service needs to be running before converting PDFs

echo "🚀 Starting GROBID service..."

# Set up Java environment if needed
if ! command -v java &> /dev/null; then
    if [ -d "/usr/home/yzzhu/jdk-11" ]; then
        export JAVA_HOME=/usr/home/yzzhu/jdk-11
        export PATH=$JAVA_HOME/bin:$PATH
        echo "✅ Using portable Java from: $JAVA_HOME"
    else
        echo "❌ Error: Java not found"
        echo "🔧 Please install Java or run setup_s2orc.sh first"
        exit 1
    fi
fi

if [ ! -d "$HOME/grobid-0.7.3" ]; then
    echo "❌ Error: Grobid not found at $HOME/grobid-0.7.3"
    echo "🔧 Please run setup_s2orc.sh first to install Grobid"
    exit 1
fi

cd $HOME/grobid-0.7.3

echo "🔄 Starting GROBID server (this may take a moment)..."
echo "💡 The server will run in the background"
echo "🌐 GROBID will be available at: http://localhost:8070"
echo ""
echo "⚠️  Keep this terminal open while processing PDFs"
echo "⏹️  Press Ctrl+C to stop the service"
echo "📊 Don't worry if it gets stuck at 87%; this is normal and means Grobid is ready!"

./gradlew run
