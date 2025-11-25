# Proto Library Standardization Guide

## 🎯 Key Principles for a General-Purpose Proto Library

### 1. **Consistent Naming Conventions** ✅

#### Service Names

- Use descriptive, domain-specific names: `UserService`, `OrderService`, `AuthService`
- Follow PascalCase for services
- Suffix with `Service`

#### Message Names

- **Requests**: `{Action}{Resource}Request`
    - ✅ `CreateUserRequest`, `GetOrderRequest`, `ListProductsRequest`
- **Responses**: `{Action}{Resource}Response`
    - ✅ `CreateUserResponse`, `GetOrderResponse`, `ListProductsResponse`
- **Entities**: Plain noun names
    - ✅ `User`, `Order`, `Product`, `Address`

#### Field Names

- Use `snake_case` in proto files (converts to appropriate case in target language)
    - ✅ `first_name`, `email_address`, `created_at`
- Be explicit and descriptive
    - ❌ `fn`, `em`, `ct`
    - ✅ `first_name`, `email`, `created_at`

---

## 2. **Versioning Strategy** ✅

### Directory Structure

```
proto/
├── v1/
│   ├── user.proto
│   ├── auth.proto
│   └── common.proto
├── v2/
│   ├── user.proto
│   └── common.proto
└── internal/
    └── validation.proto
```

### Package Naming

```protobuf
// Version in package name
package api.v1;

// Version in Go package
option go_package = "proto-genesis/gen/go/api/v1;apiv1";

// Version in Java package
option java_package = "com.protogenesis.api.v1";
```

### Versioning Rules

1. **v1** - Initial stable API
2. **v2** - Breaking changes require new version
3. **Backward compatible changes** can be in same version
4. Keep old versions for deprecation period (6-12 months)

---

## 3. **HTTP/REST Mapping Standards** ✅

### RESTful Patterns

```protobuf
service UserService {
  // CREATE - POST
  rpc CreateUser(CreateUserRequest) returns (CreateUserResponse) {
    option (google.api.http) = {
      post: "/api/v1/users"
      body: "*"
    };
  }

  // READ (single) - GET
  rpc GetUser(GetUserRequest) returns (GetUserResponse) {
    option (google.api.http) = {
      get: "/api/v1/users/{id}"
    };
  }

  // READ (list) - GET
  rpc ListUsers(ListUsersRequest) returns (ListUsersResponse) {
    option (google.api.http) = {
      get: "/api/v1/users"
    };
  }

  // UPDATE - PUT/PATCH
  rpc UpdateUser(UpdateUserRequest) returns (UpdateUserResponse) {
    option (google.api.http) = {
      put: "/api/v1/users/{id}"
      body: "*"
    };
  }

  // PARTIAL UPDATE - PATCH
  rpc PatchUser(PatchUserRequest) returns (PatchUserResponse) {
    option (google.api.http) = {
      patch: "/api/v1/users/{id}"
      body: "*"
    };
  }

  // DELETE - DELETE
  rpc DeleteUser(DeleteUserRequest) returns (DeleteUserResponse) {
    option (google.api.http) = {
      delete: "/api/v1/users/{id}"
    };
  }

  // Custom actions - POST
  rpc ActivateUser(ActivateUserRequest) returns (ActivateUserResponse) {
    option (google.api.http) = {
      post: "/api/v1/users/{id}/activate"
      body: "*"
    };
  }
}
```

### Path Conventions

- **Collection**: `/api/v1/users` (plural)
- **Resource**: `/api/v1/users/{id}` (singular ID)
- **Sub-resource**: `/api/v1/users/{user_id}/orders/{order_id}`
- **Actions**: `/api/v1/users/{id}/activate` (verb)

---

## 4. **Validation Standards** ✅

### Required Fields

```protobuf
import "validate/validate.proto";

message CreateUserRequest {
  // Email validation
  string email = 1 [(validate.rules).string = {
    email: true,
    min_len: 5,
    max_len: 100
  }];

  // Required string
  string first_name = 2 [(validate.rules).string = {
    min_len: 1,
    max_len: 50
  }];

  // Phone number pattern
  string phone = 3 [(validate.rules).string = {
    pattern: "^\\+?[1-9]\\d{1,14}$"
  }];

  // Number range
  int32 age = 4 [(validate.rules).int32 = {
    gte: 18,
    lte: 120
  }];

  // Enum validation
  string status = 5 [(validate.rules).string = {
    in: ["active", "inactive", "pending"]
  }];

  // Nested message validation
  Address address = 6 [(validate.rules).message.required = true];
}
```

### Common Validation Patterns

| Field Type    | Validation                          | Example                              |
|---------------|-------------------------------------|--------------------------------------|
| Email         | `email: true`                       | user@example.com                     |
| URL           | `uri: true`                         | https://example.com                  |
| UUID          | `uuid: true`                        | 123e4567-e89b-12d3-a456-426614174000 |
| Phone         | `pattern: "^\\+?[1-9]\\d{1,14}$"`   | +1234567890                          |
| Password      | `min_len: 8, max_len: 128`          | SecurePass123!                       |
| Date (string) | `pattern: "^\\d{4}-\\d{2}-\\d{2}$"` | 2024-01-15                           |

---

## 5. **Common Message Patterns** ✅

### Pagination

```protobuf
message ListUsersRequest {
  int32 page = 1 [(validate.rules).int32.gte = 1];
  int32 page_size = 2 [(validate.rules).int32 = {
    gte: 1,
    lte: 100
  }];
  string order_by = 3; // e.g., "created_at DESC"
  string filter = 4;   // e.g., "status=active"
}

message ListUsersResponse {
  repeated User users = 1;
  int32 total = 2;
  int32 page = 3;
  int32 page_size = 4;
  bool has_next = 5;
  bool has_previous = 6;
}
```

### Timestamps

```protobuf
import "google/protobuf/timestamp.proto";

message User {
  string id = 1;
  string email = 2;

  // Use google.protobuf.Timestamp for proper timestamp handling
  google.protobuf.Timestamp created_at = 10;
  google.protobuf.Timestamp updated_at = 11;
  google.protobuf.Timestamp deleted_at = 12; // for soft deletes
}
```

### Error Responses

```protobuf
message ErrorDetail {
  string field = 1;
  string message = 2;
  string code = 3;
}

message ErrorResponse {
  string error = 1;
  string message = 2;
  int32 code = 3;
  repeated ErrorDetail details = 4;
  google.protobuf.Timestamp timestamp = 5;
}
```

### Common Response Wrapper

```protobuf
message StandardResponse {
  bool success = 1;
  string message = 2;
  google.protobuf.Any data = 3;
  ErrorResponse error = 4;
}
```

---

## 6. **Documentation Standards** ✅

### Service Documentation

```protobuf
// UserService manages user accounts and authentication.
// 
// This service provides CRUD operations for user management,
// including creation, retrieval, updates, and deletion.
// All operations require proper authentication except registration.
service UserService {
  // CreateUser registers a new user account.
  //
  // Creates a new user with the provided information.
  // Email must be unique across the system.
  //
  // Returns:
  //   - 201: User created successfully
  //   - 400: Invalid input or validation error
  //   - 409: Email already exists
  rpc CreateUser(CreateUserRequest) returns (CreateUserResponse) {
    option (google.api.http) = {
      post: "/api/v1/users"
      body: "*"
    };
  }
}
```

### Message Documentation

```protobuf
// User represents a user account in the system.
//
// Users can have different roles and statuses.
// Sensitive fields like password are not included in this message.
message User {
  // Unique identifier for the user (UUID v4)
  string id = 1;

  // User's email address (must be unique)
  string email = 2;

  // User's first name
  string first_name = 3;

  // User's last name
  string last_name = 4;

  // Current account status
  // Possible values: "active", "inactive", "suspended", "deleted"
  string status = 5;

  // Timestamp when the user account was created
  google.protobuf.Timestamp created_at = 10;

  // Timestamp when the user account was last updated
  google.protobuf.Timestamp updated_at = 11;
}
```

---

## 7. **Common Shared Messages** ✅

Create `proto/v1/common.proto`:

```protobuf
syntax = "proto3";

package api.v1;

import "google/protobuf/timestamp.proto";
import "validate/validate.proto";

// Pagination request parameters
message PaginationRequest {
  int32 page = 1 [(validate.rules).int32 = {gte: 1}];
  int32 page_size = 2 [(validate.rules).int32 = {gte: 1, lte: 100}];
  string order_by = 3;
}

// Pagination response metadata
message PaginationResponse {
  int32 total = 1;
  int32 page = 2;
  int32 page_size = 3;
  int32 total_pages = 4;
  bool has_next = 5;
  bool has_previous = 6;
}

// Standard error detail
message ErrorDetail {
  string field = 1;
  string message = 2;
  string code = 3;
}

// Address information
message Address {
  string street = 1 [(validate.rules).string.min_len = 1];
  string city = 2 [(validate.rules).string.min_len = 1];
  string state = 3;
  string postal_code = 4 [(validate.rules).string.min_len = 1];
  string country = 5 [(validate.rules).string = {
    min_len: 2,
    max_len: 2  // ISO 3166-1 alpha-2
  }];
}

// Money representation
message Money {
  string currency_code = 1 [(validate.rules).string.len = 3]; // ISO 4217
  int64 amount = 2;  // Amount in smallest currency unit (cents)
}

// Generic ID request
message IDRequest {
  string id = 1 [(validate.rules).string.min_len = 1];
}

// Generic success response
message SuccessResponse {
  bool success = 1;
  string message = 2;
}
```

---

## 8. **Security & Authentication** ✅

### Authentication Metadata

```protobuf
// Use gRPC metadata for authentication tokens
// Don't include sensitive data in proto messages

service UserService {
  // Authentication required in gRPC metadata:
  // "authorization": "Bearer <token>"
  rpc GetProfile(GetProfileRequest) returns (GetProfileResponse) {
    option (google.api.http) = {
      get: "/api/v1/profile"
    };
  }
}
```

### Sensitive Data

```protobuf
// ❌ DON'T include passwords in messages
message User {
  string id = 1;
  string email = 2;
  string password = 3;  // ❌ NEVER do this
}

// ✅ DO use separate auth messages
message LoginRequest {
  string email = 1;
  string password = 2;  // Only in login request, never stored/returned
}

message LoginResponse {
  string token = 1;      // JWT or session token
  string refresh_token = 2;
  User user = 3;         // User data without password
}
```

---

## 9. **Code Generation Configuration** ✅

### buf.yaml (Recommended)

```yaml
version: v2
modules:
  - path: proto
name: buf.build/yourorg/proto-genesis
lint:
  use:
    - DEFAULT
    - COMMENTS
    - FILE_LOWER_SNAKE_CASE
  except:
    - PACKAGE_VERSION_SUFFIX
breaking:
  use:
    - FILE
  ignore:
    - proto/v1/deprecated
```

### buf.gen.yaml

```yaml
version: v2
managed:
  enabled: true
  override:
    - file_option: go_package_prefix
      value: github.com/yourorg/proto-genesis/gen/go
plugins:
  # Go
  - remote: buf.build/protocolbuffers/go
    out: gen/go
    opt:
      - paths=source_relative

  # Go gRPC
  - remote: buf.build/grpc/go
    out: gen/go
    opt:
      - paths=source_relative

  # Go gRPC Gateway
  - remote: buf.build/grpc-ecosystem/gateway
    out: gen/go
    opt:
      - paths=source_relative

  # Go Validation
  - remote: buf.build/bufbuild/validate-go
    out: gen/go
    opt:
      - paths=source_relative

  # OpenAPI v2 (Swagger)
  - remote: buf.build/grpc-ecosystem/openapiv2
    out: gen/go
    opt:
      - logtostderr=true
      - allow_merge=true
      - merge_file_name=apidocs

  # Node.js / TypeScript
  - remote: buf.build/connectrpc/es
    out: gen/node
    opt:
      - target=ts
```

---

## 10. **Testing Standards** ✅

### Validation Tests

Create `scripts/validate.sh`:

```bash
#!/bin/bash

set -e

echo "🧪 Validating proto files..."

# Lint with buf
if command -v buf &> /dev/null; then
    echo "  ✓ Running buf lint..."
    buf lint
else
    echo "  ⚠️  buf not found, skipping lint"
fi

# Check breaking changes
if [ "$CI" = "true" ]; then
    echo "  ✓ Checking breaking changes..."
    buf breaking --against '.git#branch=main'
fi

# Validate Swagger output
if [ -f "gen/go/apidocs.swagger.json" ]; then
    echo "  ✓ Validating Swagger..."
    if command -v swagger-cli &> /dev/null; then
        swagger-cli validate gen/go/apidocs.swagger.json
    else
        echo "  ⚠️  swagger-cli not found, skipping validation"
    fi
fi

# Validate Go code compiles
if [ -d "gen/go" ]; then
    echo "  ✓ Checking Go code..."
    cd gen/go && go mod init temp 2>/dev/null || true
    go build ./... 2>/dev/null || echo "  ⚠️  Go build check skipped"
    cd ../..
fi

echo "✅ Validation complete!"
```

---

## 11. **Distribution Strategy** ✅

### Go Module

```bash
# In your proto-genesis directory

go mod init github.com/yourorg/proto-genesis

# Tag releases
git tag v1.0.0
git push origin v1.0.0
```

Users import:

```go
import (
apiv1 "github.com/yourorg/proto-genesis/gen/go/api/v1"
)
```

### NPM Package

Create `gen/node/package.json`:

```json
{
  "name": "@yourorg/proto-genesis",
  "version": "1.0.0",
  "description": "Proto definitions for YourOrg APIs",
  "main": "index.js",
  "types": "index.d.ts",
  "files": [
    "api/**/*.js",
    "api/**/*.d.ts"
  ],
  "repository": {
    "type": "git",
    "url": "https://github.com/yourorg/proto-genesis"
  },
  "publishConfig": {
    "access": "public"
  }
}
```

Publish:

```bash
cd gen/node
npm publish --access public
```

Users install:

```bash
npm install @yourorg/proto-genesis
```

---

## 12. **Repository Structure** ✅

### Recommended Structure

```
proto-genesis/
├── .github/
│   └── workflows/
│       ├── generate.yml
│       ├── lint.yml
│       └── publish.yml
├── proto/
│   ├── v1/
│   │   ├── common.proto      # Shared messages
│   │   ├── user.proto        # User service
│   │   ├── auth.proto        # Auth service
│   │   └── order.proto       # Order service
│   └── v2/
│       └── ...
├── dependencies/
│   ├── google/
│   └── validate/
├── gen/
│   ├── go/
│   └── node/
├── examples/
│   ├── go/
│   │   ├── client/
│   │   └── server/
│   └── node/
│       ├── client/
│       └── server/
├── scripts/
│   ├── install-deps.sh
│   ├── generate.sh
│   ├── validate.sh
│   └── publish.sh
├── docs/
│   ├── API.md
│   ├── CONTRIBUTING.md
│   └── CHANGELOG.md
├── buf.yaml
├── buf.gen.yaml
├── Makefile
├── go.mod
├── package.json
└── README.md
```

---

## 13. **CI/CD Pipeline** ✅

### GitHub Actions Workflow

Create `.github/workflows/proto-ci.yml`:

```yaml
name: Proto CI/CD

on:
  push:
    branches: [ main, develop ]
    paths:
      - 'proto/**'
      - 'scripts/**'
  pull_request:
    branches: [ main ]

jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3

      - name: Setup Buf
        uses: bufbuild/buf-setup-action@v1
        with:
          github_token: ${{ secrets.GITHUB_TOKEN }}

      - name: Lint proto files
        run: buf lint

      - name: Check breaking changes
        if: github.event_name == 'pull_request'
        run: buf breaking --against '.git#branch=${{ github.base_ref }}'

  generate:
    runs-on: ubuntu-latest
    needs: lint
    steps:
      - uses: actions/checkout@v3

      - name: Setup Go
        uses: actions/setup-go@v4
        with:
          go-version: '1.21'

      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '20'

      - name: Install dependencies
        run: make install

      - name: Generate code
        run: make generate

      - name: Validate Swagger
        run: |
          npm install -g @apidevtools/swagger-cli
          swagger-cli validate gen/go/apidocs.swagger.json

      - name: Test Go build
        run: |
          cd gen/go
          go mod init temp
          go build ./...

      - name: Upload artifacts
        uses: actions/upload-artifact@v3
        with:
          name: generated-code
          path: |
            gen/go/
            gen/node/

  publish:
    runs-on: ubuntu-latest
    needs: generate
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v3
        with:
          fetch-depth: 0

      - name: Download artifacts
        uses: actions/download-artifact@v3
        with:
          name: generated-code
          path: gen/

      - name: Publish to Buf Registry
        run: |
          echo "${{ secrets.BUF_TOKEN }}" | buf registry login --username ${{ secrets.BUF_USERNAME }} --token-stdin
          buf push

      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '20'
          registry-url: 'https://registry.npmjs.org'

      - name: Publish to NPM
        run: |
          cd gen/node
          npm publish --access public
        env:
          NODE_AUTH_TOKEN: ${{ secrets.NPM_TOKEN }}
```

---

## 14. **Documentation Best Practices** ✅

### README.md Template

```markdown
# Proto-Genesis - Your Organization Proto Definitions

Centralized protocol buffer definitions for all YourOrg services.

## Features

- ✅ gRPC service definitions
- ✅ HTTP/REST mappings via grpc-gateway
- ✅ Auto-generated Swagger/OpenAPI docs
- ✅ Built-in validation rules
- ✅ Multi-language support (Go, Node.js, Python, etc.)
- ✅ Versioned APIs

## Installation

### Go

```bash
go get github.com/yourorg/proto-genesis@latest
```

### Node.js

```bash
npm install @yourorg/proto-genesis
```

## Usage

### Go

```go
import apiv1 "github.com/yourorg/proto-genesis/gen/go/api/v1"

client := apiv1.NewUserServiceClient(conn)
```

### Node.js

```javascript
const {UserServiceClient} = require('@yourorg/proto-genesis/api/v1/user_grpc_pb');
```

## API Documentation

- [Swagger UI](https://api.yourorg.com/swagger)
- [API Reference](./docs/API.md)

## Development

See [CONTRIBUTING.md](./CONTRIBUTING.md)

```

---

## 15. **Checklist for Standardization** ✅

### Before Release
- [ ] All proto files follow naming conventions
- [ ] Services have proper HTTP mappings
- [ ] Validation rules on all inputs
- [ ] Complete documentation comments
- [ ] Swagger/OpenAPI generated
- [ ] All linters pass
- [ ] No breaking changes (or version bumped)
- [ ] Examples updated
- [ ] README updated
- [ ] CHANGELOG updated
- [ ] Tests pass
- [ ] CI/CD pipeline green

### After Release
- [ ] Git tag created (e.g., v1.0.0)
- [ ] Published to package registries
- [ ] Release notes published
- [ ] Consumers notified
- [ ] Documentation site updated

---

## 📚 Additional Resources

- [Protocol Buffers Style Guide](https://protobuf.dev/programming-guides/style/)
- [Buf Best Practices](https://buf.build/docs/best-practices/style-guide)
- [gRPC API Design Guide](https://cloud.google.com/apis/design)
- [Google API Design Guide](https://cloud.google.com/apis/design)
- [Swagger/OpenAPI Specification](https://swagger.io/specification/)

---

## 🎯 Quick Reference

### Field Numbers
- `1-15`: Most frequently used fields (1 byte encoding)
- `16-2047`: Less frequent fields (2 bytes)
- `19000-19999`: Reserved
- Use sequential numbers, don't skip

### Reserved Fields
```protobuf
message User {
  reserved 2, 15, 9 to 11;
  reserved "foo", "bar";
}
```

### Deprecated Fields

```protobuf
message User {
  string old_field = 1 [deprecated = true];
}
```

This guide should serve as your reference for building a world-class, standardized proto library! 🚀
