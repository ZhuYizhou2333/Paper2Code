#!/bin/bash
# Complete PDF to Repository pipeline
# This script handles the entire process from PDF to final repository
# Usage: bash pdf_to_repo.sh <path_to_pdf> <paper_name> [gpt_version]

if [ $# -lt 2 ]; then
    echo "❌ Error: Please provide PDF path and paper name"
    echo "📖 Usage: bash pdf_to_repo.sh <path_to_pdf> <paper_name> [gpt_version]"
    echo "📖 Example: bash pdf_to_repo.sh /path/to/paper.pdf MyPaper qwen3-coder-plus"
    exit 1
fi

PDF_PATH="$1"
PAPER_NAME="$2"
GPT_VERSION="${3:-qwen3-coder-plus}"

# Check if PDF exists
if [ ! -f "$PDF_PATH" ]; then
    echo "❌ Error: PDF file not found: $PDF_PATH"
    exit 1
fi

echo "🎯 Starting complete PDF to Repository pipeline"
echo "📄 PDF: $PDF_PATH"
echo "📝 Paper Name: $PAPER_NAME"
echo "🤖 GPT Version: $GPT_VERSION"
echo ""

# Step 1: Convert PDF to JSON
echo "📖 Step 1: Converting PDF to JSON..."
bash convert_pdf.sh "$PDF_PATH" "$PAPER_NAME"

if [ $? -ne 0 ]; then
    echo "❌ PDF conversion failed"
    exit 1
fi

# Step 2: Set up paths
PDF_JSON_PATH="../examples/${PAPER_NAME}.json"
PDF_JSON_CLEANED_PATH="../examples/${PAPER_NAME}_cleaned.json"
OUTPUT_DIR="../outputs/${PAPER_NAME}"
OUTPUT_REPO_DIR="../outputs/${PAPER_NAME}_repo"

# Create output directories
mkdir -p "$OUTPUT_DIR"
mkdir -p "$OUTPUT_REPO_DIR"

echo ""
echo "🔧 Step 2: Preprocessing JSON..."

# Activate conda environment if it exists
if command -v conda &> /dev/null; then
    conda activate python312 2>/dev/null || echo "⚠️  Warning: Could not activate python312 environment"
fi

# Step 3: Preprocess
python ../codes/0_pdf_process.py \
    --input_json_path "$PDF_JSON_PATH" \
    --output_json_path "$PDF_JSON_CLEANED_PATH"

if [ $? -ne 0 ]; then
    echo "❌ JSON preprocessing failed"
    exit 1
fi

echo ""
echo "🧠 Step 3: Planning phase..."

# Step 4: Planning
python ../codes/1_planning.py \
    --paper_name "$PAPER_NAME" \
    --gpt_version "$GPT_VERSION" \
    --pdf_json_path "$PDF_JSON_CLEANED_PATH" \
    --output_dir "$OUTPUT_DIR"

if [ $? -ne 0 ]; then
    echo "❌ Planning phase failed"
    exit 1
fi

echo ""
echo "⚙️  Step 4: Extracting configuration..."

# Step 5: Extract config
python ../codes/1.1_extract_config.py \
    --paper_name "$PAPER_NAME" \
    --output_dir "$OUTPUT_DIR"

if [ $? -ne 0 ]; then
    echo "❌ Config extraction failed"
    exit 1
fi

# Copy config to repo directory
cp -rp "${OUTPUT_DIR}/planning_config.yaml" "${OUTPUT_REPO_DIR}/config.yaml"

echo ""
echo "🔍 Step 5: Analysis phase..."

# Step 6: Analyzing
python ../codes/2_analyzing.py \
    --paper_name "$PAPER_NAME" \
    --gpt_version "$GPT_VERSION" \
    --pdf_json_path "$PDF_JSON_CLEANED_PATH" \
    --output_dir "$OUTPUT_DIR"

if [ $? -ne 0 ]; then
    echo "❌ Analysis phase failed"
    exit 1
fi

echo ""
echo "💻 Step 6: Code generation phase..."

# Step 7: Coding
python ../codes/3_coding.py \
    --paper_name "$PAPER_NAME" \
    --gpt_version "$GPT_VERSION" \
    --pdf_json_path "$PDF_JSON_CLEANED_PATH" \
    --output_dir "$OUTPUT_DIR" \
    --output_repo_dir "$OUTPUT_REPO_DIR"

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 Pipeline completed successfully!"
    echo "📁 Final repository: $OUTPUT_REPO_DIR"
    echo "📊 Artifacts: $OUTPUT_DIR"
else
    echo "❌ Code generation failed"
    exit 1
fi
