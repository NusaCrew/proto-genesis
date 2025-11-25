#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PROTO_DIR="proto"
GO_OUT_DIR="gen/go"
NODE_OUT_DIR="gen/node"
SWAGGER_OUT_DIR="gen/openapi"
PROTO_VERSION="v1"

# Parse arguments
GENERATE_GO=true
GENERATE_NODE=true

while [[ $# -gt 0 ]]; do
    case $1 in
        --go-only)
            GENERATE_NODE=false
            shift
            ;;
        --node-only)
            GENERATE_GO=false
            shift
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            echo "Usage: $0 [--go-only|--node-only]"
            exit 1
            ;;
    esac
done

echo -e "${BLUE}🚀 Generating Proto Code...${NC}"
echo ""

# Clean up old generated files
echo -e "${YELLOW}🧹 Cleaning up old generated files...${NC}"
if [ "$GENERATE_GO" = true ]; then
    rm -rf ${GO_OUT_DIR}/*
    mkdir -p ${GO_OUT_DIR}/${PROTO_VERSION}
fi

if [ "$GENERATE_NODE" = true ]; then
    rm -rf ${NODE_OUT_DIR}/*
    mkdir -p ${NODE_OUT_DIR}/${PROTO_VERSION}
fi

# Always create Swagger directory (language-agnostic)
rm -rf ${SWAGGER_OUT_DIR}/*
mkdir -p ${SWAGGER_OUT_DIR}

echo -e "${GREEN}✅ Cleanup complete${NC}"
echo ""

# Check for required tools
echo -e "${YELLOW}📦 Checking dependencies...${NC}"
MISSING_DEPS=false

if ! command -v protoc &> /dev/null; then
    echo -e "${RED}❌ protoc not found. Please run: ./scripts/install-deps.sh${NC}"
    MISSING_DEPS=true
fi

if [ "$GENERATE_GO" = true ]; then
    if ! command -v protoc-gen-go &> /dev/null; then
        echo -e "${RED}❌ protoc-gen-go not found. Please run: ./scripts/install-deps.sh${NC}"
        MISSING_DEPS=true
    fi
fi

if [ "$MISSING_DEPS" = true ]; then
    exit 1
fi

echo -e "${GREEN}✅ All required tools found${NC}"
echo ""

# Download proto dependencies if not present
if [ ! -d "dependencies/google/api" ] || [ ! -f "dependencies/validate/validate.proto" ]; then
    echo -e "${YELLOW}📦 Downloading proto dependencies...${NC}"
    ./scripts/download-proto-deps.sh
    echo ""
fi

# Generate for Go
if [ "$GENERATE_GO" = true ]; then
    echo -e "${BLUE}🔨 Generating Go code...${NC}"

    # Find all proto files
    PROTO_FILES=$(find ${PROTO_DIR} -name "*.proto")

    # Build include flags
    INCLUDE_FLAGS="-I=${PROTO_DIR} -I=dependencies"

    # Add Go module proto paths if available
    PROTOBUF_DIR=$(go list -m -f '{{.Dir}}' google.golang.org/protobuf 2>/dev/null)
    VALIDATE_DIR=$(go list -m -f '{{.Dir}}' github.com/envoyproxy/protoc-gen-validate 2>/dev/null)
    GATEWAY_DIR=$(go list -m -f '{{.Dir}}' github.com/grpc-ecosystem/grpc-gateway/v2 2>/dev/null)

    [ -n "$PROTOBUF_DIR" ] && INCLUDE_FLAGS="$INCLUDE_FLAGS -I=$PROTOBUF_DIR"
    [ -n "$VALIDATE_DIR" ] && INCLUDE_FLAGS="$INCLUDE_FLAGS -I=$VALIDATE_DIR"
    [ -n "$GATEWAY_DIR" ] && INCLUDE_FLAGS="$INCLUDE_FLAGS -I=$GATEWAY_DIR"

    # Add common system include paths
    [ -d "/usr/local/include" ] && INCLUDE_FLAGS="$INCLUDE_FLAGS -I=/usr/local/include"
    [ -d "$HOME/.local/include" ] && INCLUDE_FLAGS="$INCLUDE_FLAGS -I=$HOME/.local/include"

    for proto_file in ${PROTO_FILES}; do
        echo -e "${YELLOW}  Processing: ${proto_file}${NC}"

        # Try to generate with all plugins
        if protoc $INCLUDE_FLAGS \
            --go_out=${GO_OUT_DIR} \
            --go_opt=paths=source_relative \
            --go-grpc_out=${GO_OUT_DIR} \
            --go-grpc_opt=paths=source_relative \
            --grpc-gateway_out=${GO_OUT_DIR} \
            --grpc-gateway_opt=paths=source_relative \
            --grpc-gateway_opt=logtostderr=true \
            --validate_out="lang=go,paths=source_relative:${GO_OUT_DIR}" \
            ${proto_file} 2>&1; then
            echo -e "${GREEN}    ✓ Generated with all plugins${NC}"
        else
            echo -e "${YELLOW}    ⚠️  Some plugins failed, trying basic generation...${NC}"
            # Fallback to basic generation
            protoc $INCLUDE_FLAGS \
                --go_out=${GO_OUT_DIR} \
                --go_opt=paths=source_relative \
                --go-grpc_out=${GO_OUT_DIR} \
                --go-grpc_opt=paths=source_relative \
                ${proto_file}
            echo -e "${GREEN}    ✓ Generated with basic plugins${NC}"
        fi
    done

    echo -e "${GREEN}✅ Go code generation complete${NC}"
    echo -e "${GREEN}   Output directory: ${GO_OUT_DIR}${NC}"
    echo ""
fi

# Generate for Node.js
if [ "$GENERATE_NODE" = true ]; then
    echo -e "${BLUE}🔨 Generating Node.js code...${NC}"

    # Check if grpc_tools_node_protoc is available
    if command -v grpc_tools_node_protoc &> /dev/null; then
        PROTOC_CMD="grpc_tools_node_protoc"
    elif [ -f "node_modules/.bin/grpc_tools_node_protoc" ]; then
        PROTOC_CMD="./node_modules/.bin/grpc_tools_node_protoc"
    else
        echo -e "${RED}❌ grpc_tools_node_protoc not found. Run: npm install${NC}"
        exit 1
    fi

    # Find all proto files
    PROTO_FILES=$(find ${PROTO_DIR} -name "*.proto")

    for proto_file in ${PROTO_FILES}; do
        echo -e "${YELLOW}  Processing: ${proto_file}${NC}"

        # Generate JavaScript code
        ${PROTOC_CMD} \
            -I=${PROTO_DIR} \
            -I=dependencies \
            --js_out=import_style=commonjs,binary:${NODE_OUT_DIR} \
            --grpc_out=grpc_js:${NODE_OUT_DIR} \
            ${proto_file} 2>&1 && echo -e "${GREEN}    ✓ Generated JS code${NC}" || echo -e "${YELLOW}    ⚠️  JS generation had warnings${NC}"

        # Generate TypeScript definitions (optional)
        if [ -f "node_modules/.bin/protoc-gen-ts" ]; then
            ${PROTOC_CMD} \
                -I=${PROTO_DIR} \
                -I=dependencies \
                --plugin=protoc-gen-ts=./node_modules/.bin/protoc-gen-ts \
                --ts_out=grpc_js:${NODE_OUT_DIR} \
                ${proto_file} 2>&1 && echo -e "${GREEN}    ✓ Generated TS definitions${NC}" || echo -e "${YELLOW}    ⚠️  TS generation skipped${NC}"
        fi
    done

    echo -e "${GREEN}✅ Node.js code generation complete${NC}"
    echo -e "${GREEN}   Output directory: ${NODE_OUT_DIR}${NC}"
    echo ""
fi

# Generate OpenAPI/Swagger documentation (language-agnostic)
if command -v protoc-gen-openapiv2 &> /dev/null; then
    echo -e "${BLUE}📝 Generating OpenAPI/Swagger documentation...${NC}"

    # Build include flags if not already set
    if [ -z "$INCLUDE_FLAGS" ]; then
        INCLUDE_FLAGS="-I=${PROTO_DIR} -I=dependencies"

        # Add Go module proto paths if available
        PROTOBUF_DIR=$(go list -m -f '{{.Dir}}' google.golang.org/protobuf 2>/dev/null)
        VALIDATE_DIR=$(go list -m -f '{{.Dir}}' github.com/envoyproxy/protoc-gen-validate 2>/dev/null)
        GATEWAY_DIR=$(go list -m -f '{{.Dir}}' github.com/grpc-ecosystem/grpc-gateway/v2 2>/dev/null)

        [ -n "$PROTOBUF_DIR" ] && INCLUDE_FLAGS="$INCLUDE_FLAGS -I=$PROTOBUF_DIR"
        [ -n "$VALIDATE_DIR" ] && INCLUDE_FLAGS="$INCLUDE_FLAGS -I=$VALIDATE_DIR"
        [ -n "$GATEWAY_DIR" ] && INCLUDE_FLAGS="$INCLUDE_FLAGS -I=$GATEWAY_DIR"

        # Add common system include paths
        [ -d "/usr/local/include" ] && INCLUDE_FLAGS="$INCLUDE_FLAGS -I=/usr/local/include"
        [ -d "$HOME/.local/include" ] && INCLUDE_FLAGS="$INCLUDE_FLAGS -I=$HOME/.local/include"
    fi

    PROTO_FILES=$(find ${PROTO_DIR} -name "*.proto")

    # Generate separate OpenAPI files for each proto file for better modularity
    for proto_file in ${PROTO_FILES}; do
        # Extract service name from proto file (e.g., user.proto -> user)
        service_name=$(basename "$proto_file" .proto)

        protoc $INCLUDE_FLAGS \
            --openapiv2_out=${SWAGGER_OUT_DIR} \
            --openapiv2_opt=logtostderr=true \
            --openapiv2_opt=json_names_for_fields=false \
            ${proto_file} 2>&1 && echo -e "${GREEN}  ✓ Generated ${service_name}.swagger.json${NC}" || echo -e "${YELLOW}  ⚠️  OpenAPI generation skipped for ${service_name}${NC}"
    done

    echo -e "${GREEN}✅ OpenAPI documentation generated${NC}"
    echo -e "${GREEN}   Output: ${SWAGGER_OUT_DIR}/apidocs.swagger.json${NC}"
    echo ""
else
    echo -e "${YELLOW}⚠️  protoc-gen-openapiv2 not found, skipping OpenAPI generation${NC}"
    echo -e "${YELLOW}   Install with: go install github.com/grpc-ecosystem/grpc-gateway/v2/protoc-gen-openapiv2@latest${NC}"
    echo ""
fi

# Summary
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━���━━━━━━━━${NC}"
echo -e "${GREEN}✅ Code Generation Complete!${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

if [ "$GENERATE_GO" = true ]; then
    echo -e "${BLUE}📦 Go Output:${NC}"
    echo -e "   ${GO_OUT_DIR}/"
    ls -la ${GO_OUT_DIR}/ 2>/dev/null | tail -n +4 | awk '{print "   " $9}' || true
    echo ""
fi

if [ "$GENERATE_NODE" = true ]; then
    echo -e "${BLUE}📦 Node.js Output:${NC}"
    echo -e "   ${NODE_OUT_DIR}/"
    ls -la ${NODE_OUT_DIR}/ 2>/dev/null | tail -n +4 | awk '{print "   " $9}' || true
    echo ""
fi

echo -e "${BLUE}📖 OpenAPI/Swagger Output:${NC}"
SWAGGER_FILES=$(find ${SWAGGER_OUT_DIR} -name "*.swagger.json" 2>/dev/null)
if [ -n "$SWAGGER_FILES" ]; then
    for swagger_file in $SWAGGER_FILES; do
        filename=$(basename "$swagger_file")
        size=$(ls -lh "$swagger_file" | awk '{print $5}')
        echo -e "   ${swagger_file} (${size})"
    done
else
    echo -e "   ⚠️  No Swagger files generated"
fi
echo ""

echo -e "${BLUE}📖 Next Steps:${NC}"
echo "   - Import generated code in your projects"
echo "   - View OpenAPI docs in: ${SWAGGER_OUT_DIR}/"
echo "   - Test with Swagger UI: docker run -p 8080:8080 -e SWAGGER_JSON=/swagger/user.swagger.json -v \$(pwd)/${SWAGGER_OUT_DIR}:/swagger swaggerapi/swagger-ui"
echo ""
