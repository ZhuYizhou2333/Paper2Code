#!/bin/bash
# Setup script for s2orc-doc2json
# This script will clone and setup s2orc-doc2json for PDF to JSON conversion

set -e  # Exit on any error

echo "🔧 Setting up s2orc-doc2json..."

# Check if s2orc-doc2json already exists
if [ -d "../s2orc-doc2json" ]; then
    echo "📁 s2orc-doc2json directory already exists, skipping clone..."
else
    echo "📥 Cloning s2orc-doc2json repository..."
    cd ..
    git clone https://github.com/allenai/s2orc-doc2json.git
    cd scripts
fi

# Create necessary directories
echo "📂 Creating necessary directories..."
mkdir -p ../s2orc-doc2json/temp_dir
mkdir -p ../s2orc-doc2json/output_dir/paper_coder

echo "✅ s2orc-doc2json setup completed!"
echo ""
echo "📝 Next steps:"
echo "1. Start the GROBID service: bash start_grobid.sh"
echo "2. Convert PDF to JSON: bash convert_pdf.sh <path_to_pdf>"
echo ""
echo "⚠️  Note: You need Java installed to run GROBID service"
