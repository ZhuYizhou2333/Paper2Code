#!/bin/bash
# Start GROBID service for PDF processing
# This service needs to be running before converting PDFs

echo "🚀 Starting GROBID service..."

if [ ! -d "../s2orc-doc2json" ]; then
    echo "❌ Error: s2orc-doc2json not found. Please run setup_s2orc.sh first"
    exit 1
fi

cd ../s2orc-doc2json/grobid-0.7.3

echo "🔄 Starting GROBID server (this may take a moment)..."
echo "💡 The server will run in the background"
echo "🌐 GROBID will be available at: http://localhost:8070"
echo ""
echo "⚠️  Keep this terminal open while processing PDFs"
echo "⏹️  Press Ctrl+C to stop the service"

./gradlew run
