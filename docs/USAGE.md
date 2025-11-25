# Proto-Genesis Usage Examples

## Manual Generation

### Generate Code for Both Go and Node.js

```bash
./scripts/generate.sh
```

### Generate Only for Go

```bash
./scripts/generate.sh --go-only
```

### Generate Only for Node.js

```bash
./scripts/generate.sh --node-only
```

## Using Generated Code

### Go Example

```go
package main

import (
	"context"
	"log"

	apiv1 "proto-genesis/gen/go/api/v1"
	"google.golang.org/grpc"
)

func main() {
	// Connect to gRPC server
	conn, err := grpc.Dial("localhost:50051", grpc.WithInsecure())
	if err != nil {
		log.Fatalf("Failed to connect: %v", err)
	}
	defer conn.Close()

	client := apiv1.NewUserServiceClient(conn)

	// Create a user
	req := &apiv1.CreateUserRequest{
		Email:     "john.doe@example.com",
		FirstName: "John",
		LastName:  "Doe",
		Phone:     "+1234567890",
		Age:       30,
	}

	// Validation is automatic based on proto rules
	resp, err := client.CreateUser(context.Background(), req)
	if err != nil {
		log.Fatalf("CreateUser failed: %v", err)
	}

	log.Printf("Created user: %v", resp.User)
}
```

### Node.js Example

```javascript
const grpc = require('@grpc/grpc-js');
const protoLoader = require('@grpc/proto-loader');
const path = require('path');

// Load proto file
const PROTO_PATH = path.join(__dirname, 'proto/v1/user.proto');
const packageDefinition = protoLoader.loadSync(PROTO_PATH, {
    keepCase: true,
    longs: String,
    enums: String,
    defaults: true,
    oneofs: true
});

const userProto = grpc.loadPackageDefinition(packageDefinition).api.v1;

// Create client
const client = new userProto.UserService(
    'localhost:50051',
    grpc.credentials.createInsecure()
);

// Create a user
const request = {
    email: 'jane.doe@example.com',
    first_name: 'Jane',
    last_name: 'Doe',
    phone: '+1234567890',
    age: 28
};

client.CreateUser(request, (error, response) => {
    if (error) {
        console.error('Error:', error);
        return;
    }
    console.log('Created user:', response.user);
});
```

## HTTP REST Gateway Example

The generated code includes HTTP REST endpoints that map to gRPC methods:

### Create User

```bash
curl -X POST http://localhost:8080/api/v1/user/create \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "first_name": "John",
    "last_name": "Doe",
    "phone": "+1234567890",
    "age": 30
  }'
```

### Get User

```bash
curl http://localhost:8080/api/v1/user/{user_id}
```

### Update User

```bash
curl -X PUT http://localhost:8080/api/v1/user/{user_id} \
  -H "Content-Type: application/json" \
  -d '{
    "id": "user_id",
    "email": "updated@example.com",
    "first_name": "John",
    "last_name": "Smith",
    "phone": "+1234567890",
    "age": 31,
    "status": "active"
  }'
```

### Delete User

```bash
curl -X DELETE http://localhost:8080/api/v1/user/{user_id}
```

### List Users

```bash
curl "http://localhost:8080/api/v1/users?page=1&page_size=10&status=active"
```

## Validation Examples

The proto files include validation rules using `protoc-gen-validate`. Here are some examples:

### Email Validation

```protobuf
string email = 1 [(validate.rules).string = {
email: true,
    min_len: 5,
    max_len: 100
    }];
```

### Age Validation

```protobuf
int32 age = 2 [(validate.rules).int32 = {
gte: 18,
    lte: 120
    }];
```

### Phone Number Validation

```protobuf
string phone = 3 [(validate.rules).string = {
pattern: "^\\+?[1-9]\\d{1,14}$"
    }];
```

### Enum Validation

```protobuf
string status = 4 [(validate.rules).string = {
in: ["active", "inactive", "suspended"]
    }];
```

## Versioning

The project uses versioned proto files in the `proto/v1/` directory. To create a new version:

1. Create a new directory: `proto/v2/`
2. Copy and modify proto files as needed
3. Update `config/proto-config.yaml` to include v2
4. Run generation script

This ensures backward compatibility and allows multiple API versions to coexist.

## GitHub Actions

The project includes automatic code generation via GitHub Actions:

### Triggers:

- Push to main/develop branches (when proto files change)
- Pull requests (with breaking change detection)
- Manual workflow dispatch

### Configuration:

Edit `.github/workflows/generate-proto.yml` to customize:

- Target branches
- Go/Node versions
- Auto-commit behavior
- Artifact retention

## OpenAPI/Swagger Documentation

After running generation, you'll find OpenAPI documentation in:

```
gen/openapi/apidocs.swagger.json
```

You can view this with Swagger UI or import into tools like Postman.

## Troubleshooting

### Proto dependencies not found

```bash
buf mod update
```

### Permission denied on scripts

```bash
chmod +x scripts/*.sh
```

### Go module errors

```bash
go mod tidy
go mod download
```

### Node module errors

```bash
rm -rf node_modules package-lock.json
npm install
```
