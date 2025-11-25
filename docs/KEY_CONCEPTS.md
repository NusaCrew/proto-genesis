# Proto-Genesis - Key Concepts Summary

## Important Points for a Standardized Proto Library

### 1. **Swagger/OpenAPI Generation** ✅

- **Location**: `gen/openapi/v1/*.swagger.json` (separate file per service)
- **Language-agnostic**: Swagger is NOT Go-specific, it's in its own directory
- **Plugin used**: `protoc-gen-openapiv2` from grpc-gateway
- **Generated from**: Proto files with `google.api.http` annotations
- **Modularity**: Each proto file generates its own swagger for better readability
- **View with**: Swagger UI, Postman, or any OpenAPI tool

```bash
# View User Service with Swagger UI
docker run -p 8080:8080 \
  -e SWAGGER_JSON=/swagger/user.swagger.json \
  -v $(pwd)/gen/openapi/v1:/swagger \
  swaggerapi/swagger-ui

# View Order Service
docker run -p 8081:8081 \
  -e SWAGGER_JSON=/swagger/order.swagger.json \
  -v $(pwd)/gen/openapi/v1:/swagger \
  swaggerapi/swagger-ui
```

### 2. **Code Generation Structure** ✅

**Clean, version-based structure:**

```
gen/
├── go/v1/              # Go generated code (not go/api/v1)
│   ├── user.pb.go
│   ├── user_grpc.pb.go
│   ├── user.pb.gw.go
│   ├── user.pb.validate.go
│   ├── order.pb.go
│   ├── order_grpc.pb.go
│   ├── order.pb.gw.go
│   └── order.pb.validate.go
├── node/v1/            # Node.js generated code (not node/api/v1)
│   ├── user_pb.js
│   ├── user_pb.d.ts
│   ├── user_grpc_pb.js
│   ├── user_grpc_pb.d.ts
│   ├── order_pb.js
│   ├── order_pb.d.ts
│   ├── order_grpc_pb.js
│   └── order_grpc_pb.d.ts
└── openapi/            # Swagger/OpenAPI docs (language-agnostic)
    └── v1/             # Separate swagger per service (modular)
        ├── user.swagger.json
        └── order.swagger.json
```

**Why this structure?**

- Direct paths: `gen/go/v1`, `gen/node/v1`
- Version in path: Easy to add v2, v3 later
- Swagger separate: Not tied to any language
- No redundant `/api` folder

### 3. **Config File Updates** ⚠️

**Question**: Do we need to update `config/proto-config.yaml` every time?

**Answer**: **NO** ✅ (Currently)

**Current behavior:**

- The `generate.sh` script **automatically finds all `.proto` files** in the `proto/` directory
- It uses `find proto/ -name "*.proto"` to discover files
- No manual config needed for new files

**When you DO need to update config:**

- When adding a **new version** (e.g., `proto/v2/`)
- When changing **output directories**
- When adding **custom protoc flags**
- When configuring **breaking change detection**

**Example: Adding v2**

```yaml
# config/proto-config.yaml
versions:
  - v1
  - v2  # Add this

go:
  output_dir: gen/go
  module: proto-genesis

node:
  output_dir: gen/node
```

### 4. **Usage Patterns**

#### Go (Always Generated Code)

```go
import apiv1 "proto-genesis/gen/go/v1"

req := &apiv1.CreateUserRequest{
Email: "user@example.com",
FirstName: "John",
}
resp, err := client.CreateUser(ctx, req)
```

#### Node.js (Two Options)

**Option A: Runtime Loading** (Development/Quick prototyping)

```javascript
const protoLoader = require('@grpc/proto-loader');
const packageDefinition = protoLoader.loadSync('proto/v1/user.proto');
```

**Option B: Generated Code** (Production) ⭐

```javascript
const messages = require('./user_pb');
const services = require('./user_grpc_pb');

const request = new messages.CreateUserRequest();
request.setEmail('user@example.com');
```

### 5. **Key Files & Their Purpose**

| File                            | Purpose                                         |
|---------------------------------|-------------------------------------------------|
| `proto/v1/*.proto`              | Source proto definitions                        |
| `gen/go/v1/*.pb.go`             | Generated Go messages                           |
| `gen/go/v1/*_grpc.pb.go`        | Generated Go gRPC services                      |
| `gen/go/v1/*.pb.gw.go`          | Generated HTTP REST gateway (Go)                |
| `gen/go/v1/*.pb.validate.go`    | Generated validation code (Go)                  |
| `gen/node/v1/*_pb.js`           | Generated Node.js messages                      |
| `gen/node/v1/*_grpc_pb.js`      | Generated Node.js gRPC services                 |
| `gen/node/v1/*.d.ts`            | TypeScript definitions                          |
| `gen/openapi/v1/*.swagger.json` | OpenAPI/Swagger documentation (one per service) |
| `scripts/generate.sh`           | Main code generation script                     |
| `config/proto-config.yaml`      | Configuration (optional for basic use)          |

### 6. **Generation Flow**

```
proto/v1/user.proto
    ↓
    ├── (protoc-gen-go)
    │   → gen/go/v1/user.pb.go
    │
    ├── (protoc-gen-go-grpc)
    │   → gen/go/v1/user_grpc.pb.go
    │
    ├── (protoc-gen-grpc-gateway)
    │   → gen/go/v1/user.pb.gw.go
    │
    ├── (protoc-gen-validate)
    │   → gen/go/v1/user.pb.validate.go
    │
    ├── (grpc_tools_node_protoc)
    │   → gen/node/v1/user_pb.js
    │   → gen/node/v1/user_grpc_pb.js
    │
    └── (protoc-gen-openapiv2)
        → gen/openapi/v1/user.swagger.json

proto/v1/order.proto
    ↓
    └── (same plugins)
        → gen/openapi/v1/order.swagger.json
        → ... (other generated files)
```

### 7. **Best Practices for Standardized Library**

#### ✅ DO:

1. **Version your APIs**: Use `proto/v1/`, `proto/v2/` structure
2. **Generate Swagger**: Always include HTTP annotations for REST API docs
3. **Use validation**: Add `validate.proto` rules to all input fields
4. **Commit generated code**: Or use CI/CD to regenerate consistently
5. **Use generated code in production**: Especially for Node.js
6. **Document examples**: Show both Go and Node.js usage patterns
7. **Separate concerns**: Keep Swagger in its own directory (not language-specific)

#### ❌ DON'T:

1. **Don't** manually edit generated files
2. **Don't** mix proto versions (v1, v2) in same file
3. **Don't** put language-agnostic outputs (Swagger) in language folders
4. **Don't** skip validation rules on user inputs
5. **Don't** use runtime proto loading in production (Node.js)

### 8. **Automation & CI/CD**

**GitHub Actions workflow** (`.github/workflows/generate-proto.yml`):

```yaml
on:
  push:
    paths:
      - 'proto/**/*.proto'  # Trigger on proto changes

jobs:
  generate:
    runs-on: ubuntu-latest
    steps:
      - name: Generate Code
        run: ./scripts/generate.sh

      - name: Commit Generated Code
        run: |
          git add gen/
          git commit -m "chore: regenerate proto code"
          git push
```

### 9. **Swagger Generation Details**

**Why Swagger is important:**

- 📖 **Documentation**: Auto-generated API docs per service
- 🧪 **Testing**: Use Swagger UI to test endpoints
- 🔄 **Client Generation**: Generate clients for other languages
- 📝 **Contracts**: Share API specs with frontend teams
- 🎯 **Modularity**: Separate swagger per service for better organization

**How it works:**

1. Add HTTP annotations to proto file:

```protobuf
rpc CreateUser(CreateUserRequest) returns (CreateUserResponse) {
option (google.api.http) = {
post: "/api/v1/user/create"
    body: "*"
    };
    }
```

2. Run generation:

```bash
./scripts/generate.sh
```

3. View output:

```bash
# Each proto generates its own swagger file
ls gen/openapi/v1/
# user.swagger.json
# order.swagger.json

# View specific service
cat gen/openapi/v1/user.swagger.json | jq
```

**Benefits of separate swagger files:**

- ✅ Each service documented independently
- ✅ Easier to read and navigate
- ✅ Can version services separately
- ✅ Better for microservices architecture
- ✅ Import only what you need in frontend

### 10. **Quick Commands**

```bash
# Generate everything
./scripts/generate.sh

# Generate Go only
./scripts/generate.sh --go-only

# Generate Node.js only
./scripts/generate.sh --node-only

# View Swagger
cat gen/openapi/apidocs.swagger.json | jq

# Run examples
npm run server          # Start server
npm run client:generated # Run client with generated code

# Add new proto file (no config update needed)
touch proto/v1/order.proto
# Edit the file, then:
./scripts/generate.sh
```

### 11. **When to Update Config**

**Current**: Auto-discovery of proto files ✅

**Update `config/proto-config.yaml` when:**

1. **Adding new version:**

```bash
mkdir proto/v2
# Update config to include v2
```

2. **Changing output structure:**

```yaml
go:
  output_dir: gen/golang  # Changed from gen/go
```

3. **Custom protoc options:**

```yaml
go:
  options:
    - paths=source_relative
    - module=myproject
```

4. **Breaking change detection:**

```yaml
buf:
  breaking:
    use:
      - FILE
```

### Summary

✅ **Swagger generated**: Separate files per service in `gen/openapi/v1/`  
✅ **Clean structure**: `gen/go/v1/`, `gen/node/v1/`  
✅ **Auto-discovery**: No config update needed for new proto files  
✅ **Two client patterns**: Runtime loading (dev) vs Generated code (prod)  
✅ **Complete docs**: See `GENERATED_CODE_USAGE.md` for detailed examples  
✅ **Modular swagger**: Each service has its own readable documentation

**Key insight**: The library is designed to be **low-maintenance** - just add proto files and run
`./scripts/generate.sh`!
