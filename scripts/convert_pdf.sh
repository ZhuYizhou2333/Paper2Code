#!/bin/bash
# Convert PDF to JSON using s2orc-doc2json
# Usage: bash convert_pdf.sh <path_to_pdf> [output_name]

# Set up Java environment if needed
if ! command -v java &> /dev/null; then
    if [ -d "/usr/home/yzzhu/jdk-11" ]; then
        export JAVA_HOME=/usr/home/yzzhu/jdk-11
        export PATH=$JAVA_HOME/bin:$PATH
    fi
fi

if [ $# -eq 0 ]; then
    echo "❌ Error: Please provide a PDF file path"
    echo "📖 Usage: bash convert_pdf.sh <path_to_pdf> [output_name]"
    echo "📖 Example: bash convert_pdf.sh /path/to/paper.pdf MyPaper"
    exit 1
fi

PDF_PATH="$1"
OUTPUT_NAME="${2:-$(basename "$PDF_PATH" .pdf)}"

# Check if PDF exists
if [ ! -f "$PDF_PATH" ]; then
    echo "❌ Error: PDF file not found: $PDF_PATH"
    exit 1
fi

# Check if s2orc-doc2json exists
if [ ! -d "../s2orc-doc2json" ]; then
    echo "❌ Error: s2orc-doc2json not found. Please run setup_s2orc.sh first"
    exit 1
fi

# Convert to absolute path
PDF_PATH=$(realpath "$PDF_PATH")

echo "📄 Converting PDF: $PDF_PATH"
echo "📝 Output name: $OUTPUT_NAME"
echo ""

# Check if GROBID service is running
if ! curl -s http://localhost:8070 > /dev/null; then
    echo "❌ Error: GROBID service is not running"
    echo "🚀 Please start it first: bash start_grobid.sh"
    exit 1
fi

echo "🔄 Processing PDF with GROBID..."

# Run the conversion
python ../s2orc-doc2json/doc2json/grobid2json/process_pdf.py \
    -i "$PDF_PATH" \
    -t ../s2orc-doc2json/temp_dir/ \
    -o ../s2orc-doc2json/output_dir/paper_coder

if [ $? -eq 0 ]; then
    # Find the generated JSON file
    JSON_FILE=$(find ../s2orc-doc2json/output_dir/paper_coder -name "*.json" -type f | head -1)
    
    if [ -n "$JSON_FILE" ]; then
        # Copy to examples directory with the specified name
        cp "$JSON_FILE" "../examples/${OUTPUT_NAME}.json"
        echo ""
        echo "✅ Conversion completed successfully!"
        echo "📁 JSON file saved to: examples/${OUTPUT_NAME}.json"
        echo ""
        echo "🔄 Next step: Process the JSON file for PaperCoder"
        echo "💡 Run: python codes/0_pdf_process.py --input_json_path examples/${OUTPUT_NAME}.json --output_json_path examples/${OUTPUT_NAME}_cleaned.json"
    else
        echo "❌ Error: No JSON file generated"
        exit 1
    fi
else
    echo "❌ Error: PDF conversion failed"
    exit 1
fi
