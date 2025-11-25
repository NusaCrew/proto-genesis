#!/bin/bash

set -e

echo "📦 Downloading proto dependencies..."

# Create dependencies directory
mkdir -p dependencies/google/api
mkdir -p dependencies/validate

# Download Google API protos
echo "Downloading Google API annotations..."
curl -sL https://raw.githubusercontent.com/googleapis/googleapis/master/google/api/annotations.proto -o dependencies/google/api/annotations.proto
curl -sL https://raw.githubusercontent.com/googleapis/googleapis/master/google/api/http.proto -o dependencies/google/api/http.proto

# Download protoc-gen-validate protos
echo "Downloading protoc-gen-validate protos..."
curl -sL https://raw.githubusercontent.com/envoyproxy/protoc-gen-validate/main/validate/validate.proto -o dependencies/validate/validate.proto

echo "✅ Proto dependencies downloaded to dependencies/"

