# Proto-Genesis - Protocol Buffer Code Generator

A comprehensive protocol buffer code generator for **Golang** and **Node.js** with validation, versioning, and HTTP REST
gateway support.

> 🎉 **Generation Successful!** Code has been generated. See [GENERATION_SUCCESS.md](GENERATION_SUCCESS.md) for details.
>
> 📚 **New to the project?** Read [SETUP_COMPLETE.md](SETUP_COMPLETE.md) for next steps.

## Features

- 🔄 Generate code for Golang and Node.js
- ✅ Built-in validation using protoc-gen-validate
- 📦 Version management for proto files
- 🌐 HTTP REST gateway generation
- 🤖 GitHub Actions pipeline support
- 🛠️ Manual generation scripts

## Project Structure

```
proto-genesis/
├── proto/                  # Proto definition files
│   └── v1/                # Version 1 APIs
│       └── user.proto     # Sample user service
├── gen/                   # Generated code output
│   ├── go/               # Generated Go code
│   └── node/             # Generated Node.js code
├── scripts/              # Generation scripts
│   ├── generate.sh       # Manual generation script
│   └── install-deps.sh   # Install dependencies
├── .github/              # GitHub Actions
│   └── workflows/
│       └── generate-proto.yml
├── config/               # Configuration files
│   └── proto-config.yaml # Proto generation config
└── buf.yaml             # Buf configuration
```

## Prerequisites

### For Golang:

- Go 1.21+
- protoc compiler
- protoc-gen-go
- protoc-gen-go-grpc
- protoc-gen-grpc-gateway
- protoc-gen-validate

### For Node.js:

- Node.js 16+
- grpc-tools
- protoc-gen-ts

## Quick Start

### 1. Install Dependencies

```bash
./scripts/install-deps.sh
```

### 2. Generate Code Manually

```bash
# Generate for both Go and Node.js
./scripts/generate.sh

# Generate only for Go
./scripts/generate.sh --go-only

# Generate only for Node.js
./scripts/generate.sh --node-only
```

### 3. GitHub Actions

The project includes a GitHub Actions workflow that automatically generates code on:

- Push to main branch (when proto files change)
- Pull requests
- Manual trigger

Configure the workflow in `.github/workflows/generate-proto.yml`

## Configuration

Edit `config/proto-config.yaml` to customize:

- Output directories
- Package names
- HTTP endpoint mappings
- Validation rules

## Example Usage

The sample `user.proto` demonstrates:

- Field validation (required, email format, length constraints)
- HTTP REST endpoints via grpc-gateway annotations
- Versioning structure
- Request/response message naming conventions

### Example Implementations

1. **Go Server** (`examples/server.go`) - Uses generated code from `gen/go/v1/`
2. **Node.js Server** (`examples/server.js`) - Runtime proto loading
3. **Node.js Client** (`examples/client.js`) - Runtime proto loading (development)
4. **Node.js Client (Generated)** (`examples/client-generated.js`) - Uses generated code from `gen/node/v1/` ⭐ *
   *Recommended**

### Running Examples

```bash
# Start Node.js server
npm run server

# Run client (runtime loading)
npm run client

# Run client (generated code) - Recommended for production
npm run client:generated
```

📖 **See [GENERATED_CODE_USAGE.md](docs/GENERATED_CODE_USAGE.md) for detailed examples of using generated code in both Go
and Node.js.**

## HTTP REST Endpoints

The generated code includes HTTP REST endpoints that match gRPC methods:

| Method | HTTP Endpoint       | gRPC Method |
|--------|---------------------|-------------|
| POST   | /api/v1/user/create | CreateUser  |
| GET    | /api/v1/user/{id}   | GetUser     |
| PUT    | /api/v1/user/{id}   | UpdateUser  |
| DELETE | /api/v1/user/{id}   | DeleteUser  |
| GET    | /api/v1/users       | ListUsers   |

## License

MIT
