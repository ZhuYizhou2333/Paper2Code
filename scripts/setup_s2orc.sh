#!/bin/bash
# Setup script for s2orc-doc2json
# This script will clone and setup s2orc-doc2json for PDF to JSON conversion

set -e  # Exit on any error

echo "🔧 Setting up s2orc-doc2json..."

# Check if Java is installed
if ! command -v java &> /dev/null; then
    echo "❌ Error: Java is not installed"
    echo "📋 Trying to use portable Java if available..."
    
    # Check for portable Java
    if [ -d "/usr/home/yzzhu/jdk-11" ]; then
        export JAVA_HOME=/usr/home/yzzhu/jdk-11
        export PATH=$JAVA_HOME/bin:$PATH
        echo "✅ Using portable Java from: $JAVA_HOME"
    else
        echo "📋 Please install Java 11 or higher first:"
        echo "   Option 1 (requires sudo): sudo apt update && sudo apt install openjdk-11-jdk"
        echo "   Option 2 (portable): bash install_java_guide.sh"
        echo ""
        echo "🔍 After installation, verify with: java -version"
        exit 1
    fi
fi

echo "✅ Java found: $(java -version 2>&1 | head -n 1)"

# Check if s2orc-doc2json already exists
if [ -d "../s2orc-doc2json" ]; then
    echo "📁 s2orc-doc2json directory already exists, skipping clone..."
else
    echo "📥 Cloning s2orc-doc2json repository..."
    cd ..
    git clone https://github.com/allenai/s2orc-doc2json.git
    cd scripts
fi

# Setup Python environment for s2orc-doc2json
echo "🐍 Setting up Python environment..."
cd ../s2orc-doc2json
pip install -r requirements.txt
python setup.py develop
cd ../scripts

# Create necessary directories
echo "📂 Creating necessary directories..."
mkdir -p ../s2orc-doc2json/temp_dir
mkdir -p ../s2orc-doc2json/output_dir/paper_coder

# Setup Grobid using s2orc's script
echo "⚙️  Setting up Grobid..."
cd ../s2orc-doc2json

# Modify the setup script to use correct paths
export DOC2JSON_HOME=$(pwd)
echo "📍 DOC2JSON_HOME set to: $DOC2JSON_HOME"

# Check if Grobid is already installed
if [ -d "$HOME/grobid-0.7.3" ]; then
    echo "📁 Grobid already installed, skipping installation..."
else
    echo "📥 Installing Grobid..."
    cd $HOME
    
    # Only download if the file doesn't exist
    if [ ! -f "0.7.3.zip" ]; then
        wget https://github.com/kermitt2/grobid/archive/0.7.3.zip
    fi
    
    # Only unzip if directory doesn't exist
    if [ ! -d "grobid-0.7.3" ]; then
        unzip 0.7.3.zip
    fi
    
    rm -f 0.7.3.zip
    cd $HOME/grobid-0.7.3
    
    echo "🔨 Building Grobid (this may take several minutes)..."
    ./gradlew clean install
    
    # Copy Grobid configuration
    if [ -f "$DOC2JSON_HOME/doc2json/grobid2json/grobid/grobid.yaml" ]; then
        cp $DOC2JSON_HOME/doc2json/grobid2json/grobid/grobid.yaml $HOME/grobid-0.7.3/grobid-home/config/grobid.yaml
        echo "✅ Grobid configuration updated"
    fi
fi

cd $DOC2JSON_HOME/../scripts

echo "✅ s2orc-doc2json and Grobid setup completed!"
echo ""
echo "📝 Next steps:"
echo "1. Start the GROBID service: bash start_grobid.sh"
echo "2. Convert PDF to JSON: bash convert_pdf.sh <path_to_pdf>"
