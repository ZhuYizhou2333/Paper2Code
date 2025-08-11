#!/bin/bash
# Set up environment variables for Java and s2orc-doc2json

# Set Java environment
export JAVA_HOME=/usr/home/yzzhu/jdk-11
export PATH=$JAVA_HOME/bin:$PATH

echo "✅ Java environment configured:"
echo "   JAVA_HOME: $JAVA_HOME"
echo "   Java version: $(java -version 2>&1 | head -n 1)"

# Also add to bashrc for persistence
if ! grep -q "JAVA_HOME=/usr/home/yzzhu/jdk-11" ~/.bashrc; then
    echo "" >> ~/.bashrc
    echo "# Java environment for s2orc-doc2json" >> ~/.bashrc
    echo "export JAVA_HOME=/usr/home/yzzhu/jdk-11" >> ~/.bashrc
    echo "export PATH=\$JAVA_HOME/bin:\$PATH" >> ~/.bashrc
    echo "✅ Java environment added to ~/.bashrc"
else
    echo "ℹ️  Java environment already in ~/.bashrc"
fi
