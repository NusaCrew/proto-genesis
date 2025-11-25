# Quick Start Guide

Get up and running with Proto-Genesis in 5 minutes!

## Prerequisites

- **Go**: 1.21 or higher
- **Node.js**: 16 or higher (optional, for Node.js generation)
- **macOS, Linux, or WSL**: The scripts are bash-based

## Installation (5 minutes)

### 1. Make Scripts Executable

```bash
chmod +x scripts/*.sh
```

### 2. Install Dependencies

```bash
# Option A: Using the install script
./scripts/install-deps.sh

# Option B: Using Make
make install
```

This will install:

- protoc compiler
- buf CLI tool
- Go protoc plugins (protoc-gen-go, protoc-gen-go-grpc, protoc-gen-grpc-gateway, protoc-gen-validate)
- Node.js dependencies (if Node.js is installed)

## Generate Code

### Quick Generate (Both Go and Node.js)

```bash
# Option A: Using the generate script
./scripts/generate.sh

# Option B: Using Make
make generate
```

### Language-Specific Generation

```bash
# Go only
./scripts/generate.sh --go-only
# or
make generate-go

# Node.js only
./scripts/generate.sh --node-only
# or
make generate-node
```

## Verify Installation

After generation, you should see:

```
gen/
├── go/
│   └── v1/
│       ├── user.pb.go
│       ├── user_grpc.pb.go
│       ├── user.pb.gw.go
│       └── user.pb.validate.go
└── node/
    └── v1/
        ├── user_pb.js
        └── user_grpc_pb.js
```

## Test the Setup

### Option 1: View Generated Files

```bash
# List Go generated files
ls -la gen/go/v1/

# List Node.js generated files
ls -la gen/node/v1/
```

### Option 2: Run Example Server (Node.js)

```bash
# Terminal 1: Start server
npm install
node examples/server.js

# Terminal 2: Run client
node examples/client.js
```

Expected output:

```
=== Creating User ===
Created user: { id: 'user-1', email: 'john.doe@example.com', ... }

=== Getting User ===
Retrieved user: { id: 'user-1', email: 'john.doe@example.com', ... }
...
```

## What's Included

### 1. Sample Proto File (`proto/v1/user.proto`)

A complete user service with:

- ✅ CRUD operations
- ✅ Field validation (email, age, phone, etc.)
- ✅ HTTP REST annotations
- ✅ Pagination support

### 2. HTTP Endpoints

All generated with REST gateway support:

```bash
POST   /api/v1/user/create     # Create user
GET    /api/v1/user/{id}       # Get user
PUT    /api/v1/user/{id}       # Update user
DELETE /api/v1/user/{id}       # Delete user
GET    /api/v1/users           # List users
```

### 3. Validation Rules

Automatic validation with protoc-gen-validate:

- Email format validation
- Age range (18-120)
- Phone number pattern
- String length constraints
- Enum validation for status

### 4. Example Code

- `examples/server.go` - Go server implementation
- `examples/server.js` - Node.js server implementation
- `examples/client.js` - Node.js client example

## Next Steps

### Add Your Own Proto Files

1. Create a new proto file in `proto/v1/`:

```bash
touch proto/v1/order.proto
```

2. Define your service:

```protobuf
syntax = "proto3";
package api.v1;

import "google/api/annotations.proto";
import "validate/validate.proto";

service OrderService {
  rpc CreateOrder(CreateOrderRequest) returns (CreateOrderResponse) {
    option (google.api.http) = {
      post: "/api/v1/order/create"
      body: "*"
    };
  }
}

message CreateOrderRequest {
  string user_id = 1 [(validate.rules).string.min_len = 1];
  repeated string items = 2;
}

message CreateOrderResponse {
  Order order = 1;
}

message Order {
  string id = 1;
  string user_id = 2;
  repeated string items = 3;
}
```

3. Update configuration in `config/proto-config.yaml`

4. Generate:

```bash
./scripts/generate.sh
```

### Set Up GitHub Actions

The project includes a GitHub Actions workflow that automatically generates code when you push proto changes.

Enable it by:

1. Pushing your code to GitHub
2. The workflow triggers on proto file changes
3. Generated code is committed automatically (configurable)

See `.github/workflows/generate-proto.yml`

### Create a New Version

When you need breaking changes:

```bash
# Create v2 directory
mkdir -p proto/v2

# Copy and modify proto files
cp proto/v1/user.proto proto/v2/user.proto

# Update package in proto file
# package api.v2;

# Update config
# Add v2 configuration to proto-config.yaml

# Generate
./scripts/generate.sh
```

## Common Commands

```bash
# Help
make help

# Clean generated files
make clean

# Lint proto files
make lint

# Format proto files
make format

# Update dependencies
make deps-update

# Run Go server example
make test-server-go

# Run Node.js server example
make test-server-node

# Run Node.js client example
make test-client-node
```

## Troubleshooting

### "protoc: command not found"

Install protoc:

```bash
# macOS
brew install protobuf

# Ubuntu/Debian
sudo apt-get install protobuf-compiler
```

### "buf: command not found"

Install buf:

```bash
# macOS
brew install bufbuild/buf/buf

# Other
GO111MODULE=on go install github.com/bufbuild/buf/cmd/buf@latest
```

### Go module errors

```bash
go mod tidy
go mod download
```

### Node.js generation fails

```bash
npm install
./scripts/generate.sh --node-only
```

### Permission denied

```bash
chmod +x scripts/*.sh
```

## Resources

- [README.md](../README.md) - Full project documentation
- [USAGE.md](USAGE.md) - Detailed usage examples
- [ENDPOINT_MATCHING.md](ENDPOINT_MATCHING.md) - Endpoint naming guide
- [config/proto-config.yaml](../config/proto-config.yaml) - Configuration reference

## Getting Help

If you encounter issues:

1. Check the error message carefully
2. Verify all prerequisites are installed
3. Try cleaning and regenerating: `make clean && make generate`
4. Check the example files for reference
5. Review the validation rules in your proto files

## Summary

You now have a working proto code generation system with:

- ✅ Go and Node.js code generation
- ✅ HTTP REST gateway support
- ✅ Built-in validation
- ✅ Versioning structure
- ✅ GitHub Actions integration
- ✅ Example implementations

Start creating your APIs! 🚀
