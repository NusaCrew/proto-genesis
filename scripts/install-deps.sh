#!/bin/bash

set -e

echo "🔧 Installing Proto Generation Dependencies..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Go is installed
if ! command -v go &> /dev/null; then
    echo -e "${RED}❌ Go is not installed. Please install Go 1.21 or higher.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Go is installed: $(go version)${NC}"

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo -e "${YELLOW}⚠️  Node.js is not installed. Skipping Node.js dependencies.${NC}"
    SKIP_NODE=true
else
    echo -e "${GREEN}✅ Node.js is installed: $(node --version)${NC}"
    SKIP_NODE=false
fi

# Install protoc if not present
if ! command -v protoc &> /dev/null; then
    echo -e "${YELLOW}📦 Installing protoc...${NC}"

    if [[ "$OSTYPE" == "darwin"* ]]; then
        if command -v brew &> /dev/null; then
            brew install protobuf
        else
            echo -e "${RED}❌ Homebrew not found. Please install protoc manually.${NC}"
            exit 1
        fi
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Ubuntu/Debian
        sudo apt-get update && sudo apt-get install -y protobuf-compiler
    else
        echo -e "${RED}❌ Unsupported OS. Please install protoc manually.${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}✅ protoc is installed: $(protoc --version)${NC}"
fi

# Install buf
if ! command -v buf &> /dev/null; then
    echo -e "${YELLOW}📦 Installing buf...${NC}"

    if [[ "$OSTYPE" == "darwin"* ]]; then
        brew install bufbuild/buf/buf
    else
        GO111MODULE=on go install github.com/bufbuild/buf/cmd/buf@latest
    fi
else
    echo -e "${GREEN}✅ buf is installed: $(buf --version)${NC}"
fi

# Install Go protoc plugins
echo -e "${YELLOW}📦 Installing Go protoc plugins...${NC}"

go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest
go install github.com/grpc-ecosystem/grpc-gateway/v2/protoc-gen-grpc-gateway@latest
go install github.com/grpc-ecosystem/grpc-gateway/v2/protoc-gen-openapiv2@latest
go install github.com/envoyproxy/protoc-gen-validate@latest

echo -e "${GREEN}✅ Go protoc plugins installed${NC}"

# Install Node.js dependencies
if [ "$SKIP_NODE" = false ]; then
    echo -e "${YELLOW}📦 Installing Node.js dependencies...${NC}"

    # Create package.json if it doesn't exist
    if [ ! -f "package.json" ]; then
        cat > package.json <<EOF
{
  "name": "proto-genesis",
  "version": "1.0.0",
  "description": "Proto code generation library",
  "scripts": {
    "generate": "./scripts/generate.sh"
  },
  "devDependencies": {
    "@grpc/grpc-js": "^1.9.0",
    "@grpc/proto-loader": "^0.7.10",
    "grpc-tools": "^1.12.4",
    "grpc_tools_node_protoc_ts": "^5.3.3",
    "ts-protoc-gen": "^0.15.0"
  }
}
EOF
    fi

    npm install
    echo -e "${GREEN}✅ Node.js dependencies installed${NC}"
fi

# Create necessary directories
echo -e "${YELLOW}📁 Creating necessary directories...${NC}"
mkdir -p gen/go
mkdir -p gen/node
mkdir -p proto/v1

echo -e "${GREEN}✅ All directories created${NC}"

# Make generate script executable
chmod +x scripts/generate.sh

echo ""
echo -e "${GREEN}🎉 Installation complete!${NC}"
echo ""
echo "Next steps:"
echo "  1. Run: ./scripts/generate.sh"
echo "  2. Check generated code in gen/go and gen/node"
echo ""
