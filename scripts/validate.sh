#!/bin/bash

# Configuration Validator for Proto-Genesis
# Validates that proto files match configuration and naming conventions

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

ERRORS=0
WARNINGS=0

echo -e "${BLUE}🔍 Validating Proto-Genesis Configuration...${NC}\n"

# Check if proto files exist
echo -e "${YELLOW}Checking proto files...${NC}"
if [ ! -d "proto/v1" ]; then
    echo -e "${RED}❌ proto/v1 directory not found${NC}"
    ERRORS=$((ERRORS + 1))
else
    PROTO_FILES=$(find proto/v1 -name "*.proto" 2>/dev/null | wc -l)
    if [ "$PROTO_FILES" -eq 0 ]; then
        echo -e "${RED}❌ No proto files found in proto/v1${NC}"
        ERRORS=$((ERRORS + 1))
    else
        echo -e "${GREEN}✅ Found $PROTO_FILES proto file(s)${NC}"
    fi
fi

# Check if config file exists
echo -e "\n${YELLOW}Checking configuration...${NC}"
if [ ! -f "config/proto-config.yaml" ]; then
    echo -e "${RED}❌ config/proto-config.yaml not found${NC}"
    ERRORS=$((ERRORS + 1))
else
    echo -e "${GREEN}✅ Configuration file found${NC}"
fi

# Check if buf.yaml exists
if [ ! -f "buf.yaml" ]; then
    echo -e "${YELLOW}⚠️  buf.yaml not found (optional)${NC}"
    WARNINGS=$((WARNINGS + 1))
else
    echo -e "${GREEN}✅ buf.yaml found${NC}"
fi

# Validate proto file naming conventions
echo -e "\n${YELLOW}Validating naming conventions in proto files...${NC}"
if [ -d "proto/v1" ]; then
    for proto_file in proto/v1/*.proto; do
        if [ -f "$proto_file" ]; then
            filename=$(basename "$proto_file")
            echo -e "  Checking ${filename}..."

            # Check for Request/Response suffix pattern
            if grep -q "message.*Request" "$proto_file"; then
                echo -e "    ${GREEN}✅ Found Request messages${NC}"
            else
                echo -e "    ${YELLOW}⚠️  No Request messages found${NC}"
                WARNINGS=$((WARNINGS + 1))
            fi

            if grep -q "message.*Response" "$proto_file"; then
                echo -e "    ${GREEN}✅ Found Response messages${NC}"
            else
                echo -e "    ${YELLOW}⚠️  No Response messages found${NC}"
                WARNINGS=$((WARNINGS + 1))
            fi

            # Check for google.api.http annotations
            if grep -q "google.api.http" "$proto_file"; then
                echo -e "    ${GREEN}✅ Found HTTP annotations${NC}"
            else
                echo -e "    ${YELLOW}⚠️  No HTTP annotations found${NC}"
                WARNINGS=$((WARNINGS + 1))
            fi

            # Check for validation rules
            if grep -q "validate.rules" "$proto_file"; then
                echo -e "    ${GREEN}✅ Found validation rules${NC}"
            else
                echo -e "    ${YELLOW}⚠️  No validation rules found${NC}"
                WARNINGS=$((WARNINGS + 1))
            fi
        fi
    done
fi

# Check for required directories
echo -e "\n${YELLOW}Checking directory structure...${NC}"
for dir in "proto" "scripts" "config" "gen"; do
    if [ -d "$dir" ]; then
        echo -e "${GREEN}✅ $dir/ directory exists${NC}"
    else
        echo -e "${RED}❌ $dir/ directory missing${NC}"
        ERRORS=$((ERRORS + 1))
    fi
done

# Check for required scripts
echo -e "\n${YELLOW}Checking required scripts...${NC}"
for script in "scripts/generate.sh" "scripts/install-deps.sh"; do
    if [ -f "$script" ]; then
        if [ -x "$script" ]; then
            echo -e "${GREEN}✅ $script is executable${NC}"
        else
            echo -e "${YELLOW}⚠️  $script is not executable (run: chmod +x $script)${NC}"
            WARNINGS=$((WARNINGS + 1))
        fi
    else
        echo -e "${RED}❌ $script not found${NC}"
        ERRORS=$((ERRORS + 1))
    fi
done

# Check for Go mod file
echo -e "\n${YELLOW}Checking Go configuration...${NC}"
if [ -f "go.mod" ]; then
    echo -e "${GREEN}✅ go.mod found${NC}"

    # Check for required Go dependencies
    required_deps=(
        "google.golang.org/protobuf"
        "google.golang.org/grpc"
        "github.com/grpc-ecosystem/grpc-gateway"
        "github.com/envoyproxy/protoc-gen-validate"
    )

    for dep in "${required_deps[@]}"; do
        if grep -q "$dep" go.mod; then
            echo -e "  ${GREEN}✅ $dep${NC}"
        else
            echo -e "  ${YELLOW}⚠️  $dep not in go.mod${NC}"
            WARNINGS=$((WARNINGS + 1))
        fi
    done
else
    echo -e "${RED}❌ go.mod not found${NC}"
    ERRORS=$((ERRORS + 1))
fi

# Check for package.json
echo -e "\n${YELLOW}Checking Node.js configuration...${NC}"
if [ -f "package.json" ]; then
    echo -e "${GREEN}✅ package.json found${NC}"
else
    echo -e "${YELLOW}⚠️  package.json not found (Node.js generation may fail)${NC}"
    WARNINGS=$((WARNINGS + 1))
fi

# Summary
echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}Validation Summary${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✅ All checks passed!${NC}"
    echo -e "${GREEN}You can now run: ./scripts/generate.sh${NC}"
    exit 0
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}⚠️  $WARNINGS warning(s) found${NC}"
    echo -e "${YELLOW}You can proceed, but some features may not work as expected${NC}"
    exit 0
else
    echo -e "${RED}❌ $ERRORS error(s) found${NC}"
    if [ $WARNINGS -gt 0 ]; then
        echo -e "${YELLOW}⚠️  $WARNINGS warning(s) found${NC}"
    fi
    echo -e "${RED}Please fix the errors before generating code${NC}"
    exit 1
fi

