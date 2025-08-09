#!/bin/bash
set -e

echo "Installing dependencies..."
apt-get update
apt-get install -y jq python3-pip

pip install -r requirements.txt

if [ "$DEPLOYMENT_MODE" = "hybrid" ] || [ "$DEPLOYMENT_MODE" = "onprem" ]; then
    curl -fsSL https://ollama.com/install.sh | sh
fi