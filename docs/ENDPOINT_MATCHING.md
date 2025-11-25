# Endpoint and Request Name Matching Guide

## Overview

This guide explains how request/response names match HTTP endpoints in the proto-genesis project. The configuration ensures
consistency between gRPC method names, HTTP endpoints, and message types.

## Naming Convention

### Pattern

```
{Method}{Entity}{Suffix}
```

Where:

- **Method**: The action (Create, Get, Update, Delete, List)
- **Entity**: The resource name (User, Order, Product, etc.)
- **Suffix**: Either "Request" or "Response"

### Examples

| gRPC Method | HTTP Endpoint            | Request Message   | Response Message   |
|-------------|--------------------------|-------------------|--------------------|
| CreateUser  | POST /api/v1/user/create | CreateUserRequest | CreateUserResponse |
| GetUser     | GET /api/v1/user/{id}    | GetUserRequest    | GetUserResponse    |
| UpdateUser  | PUT /api/v1/user/{id}    | UpdateUserRequest | UpdateUserResponse |
| DeleteUser  | DELETE /api/v1/user/{id} | DeleteUserRequest | DeleteUserResponse |
| ListUsers   | GET /api/v1/users        | ListUsersRequest  | ListUsersResponse  |

## Configuration File Structure

The `config/proto-config.yaml` file defines the mappings:

```yaml
endpoints:
  user_service:
    service_name: "UserService"
    base_path: "/api/v1"
    methods:
      - name: "CreateUser"
        http_method: "POST"
        path: "/user/create"
        request: "CreateUserRequest"
        response: "CreateUserResponse"
```

### Breaking Down the Configuration

1. **service_name**: The proto service name
2. **base_path**: The common prefix for all endpoints
3. **name**: The RPC method name (matches proto service method)
4. **http_method**: The HTTP verb (GET, POST, PUT, DELETE, PATCH)
5. **path**: The endpoint path (appended to base_path)
6. **request**: The proto message for the request
7. **response**: The proto message for the response

## Proto File Annotations

The proto file uses Google API annotations to define HTTP mappings:

```protobuf
service UserService {
  rpc CreateUser(CreateUserRequest) returns (CreateUserResponse) {
    option (google.api.http) = {
      post: "/api/v1/user/create"
      body: "*"
    };
  }

  rpc GetUser(GetUserRequest) returns (GetUserResponse) {
    option (google.api.http) = {
      get: "/api/v1/user/{id}"
    };
  }
}
```

### Key Points:

1. **URL Parameters**: Use `{field_name}` in the path
2. **Request Body**: Use `body: "*"` for POST/PUT to include entire request
3. **Query Parameters**: GET requests automatically map fields to query params

## Validation Rules

### 1. Name Consistency

✅ **Correct:**

```protobuf
rpc CreateUser(CreateUserRequest) returns (CreateUserResponse)
```

❌ **Incorrect:**

```protobuf
rpc CreateUser(UserCreateReq) returns (UserCreateResp)
```

### 2. HTTP Method Alignment

| Operation | HTTP Method | Idempotent |
|-----------|-------------|------------|
| Create    | POST        | No         |
| Read/Get  | GET         | Yes        |
| Update    | PUT/PATCH   | Yes        |
| Delete    | DELETE      | Yes        |
| List      | GET         | Yes        |

### 3. Path Structure

**RESTful Patterns:**

- Collection: `/api/v1/users`
- Single Resource: `/api/v1/user/{id}`
- Action: `/api/v1/user/create`
- Nested: `/api/v1/user/{user_id}/orders`

## Field Naming in Messages

### Request Messages

**CreateUserRequest:**

```protobuf
message CreateUserRequest {
  string email = 1;
  string first_name = 2;
  string last_name = 3;
  // ... no ID field for creation
}
```

**GetUserRequest:**

```protobuf
message GetUserRequest {
  string id = 1;  // Required for retrieval
}
```

**UpdateUserRequest:**

```protobuf
message UpdateUserRequest {
  string id = 1;              // Required
  string email = 2;           // Optional fields
  string first_name = 3;      // to update
  // ...
}
```

**ListUsersRequest:**

```protobuf
message ListUsersRequest {
  int32 page = 1;            // Pagination
  int32 page_size = 2;       // Pagination
  string status = 3;          // Filters
}
```

### Response Messages

**Single Resource Response:**

```protobuf
message CreateUserResponse {
  User user = 1;              // The resource
  string message = 2;         // Optional message
}
```

**List Response:**

```protobuf
message ListUsersResponse {
  repeated User users = 1;    // Array of resources
  int32 total = 2;            // Total count
  int32 page = 3;             // Current page
  int32 page_size = 4;        // Page size
}
```

## Versioning Strategy

### URL Versioning

```
/api/v1/user/create
/api/v2/user/create
```

### Directory Structure

```
proto/
  v1/
    user.proto
  v2/
    user.proto
```

### Package Declaration

```protobuf
package api.v1;
option go_package = "proto-genesis/gen/go/api/v1;apiv1";
```

## Adding a New Endpoint

### Step 1: Define in Proto File

```protobuf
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
  double total = 3 [(validate.rules).double.gte = 0];
}

message CreateOrderResponse {
  Order order = 1;
  string message = 2;
}
```

### Step 2: Add to Configuration

```yaml
endpoints:
  order_service:
    service_name: "OrderService"
    base_path: "/api/v1"
    methods:
      - name: "CreateOrder"
        http_method: "POST"
        path: "/order/create"
        request: "CreateOrderRequest"
        response: "CreateOrderResponse"
```

### Step 3: Generate Code

```bash
./scripts/generate.sh
```

## Validation with protoc-gen-validate

The naming must align with validation rules:

```protobuf
message CreateUserRequest {
  string email = 1 [(validate.rules).string = {
    email: true,
    min_len: 5,
    max_len: 100
  }];
  
  int32 age = 2 [(validate.rules).int32 = {
    gte: 18,
    lte: 120
  }];
  
  string status = 3 [(validate.rules).string = {
    in: ["active", "inactive", "suspended"]
  }];
}
```

## Testing Endpoint Matching

### Using curl:

```bash
# Should match CreateUserRequest
curl -X POST http://localhost:8080/api/v1/user/create \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","first_name":"John","last_name":"Doe","phone":"+1234567890","age":30}'

# Should match GetUserRequest  
curl http://localhost:8080/api/v1/user/123

# Should match ListUsersRequest
curl "http://localhost:8080/api/v1/users?page=1&page_size=10"
```

### Verification:

1. Check generated code matches expected types
2. Validate HTTP method matches operation
3. Ensure URL parameters are correctly extracted
4. Verify request body is properly deserialized

## Common Pitfalls

### ❌ Inconsistent Naming

```protobuf
// Bad: Method is CreateUser but message is UserCreationRequest
    rpc CreateUser(UserCreationRequest) returns (UserCreationResponse)
```

### ❌ Wrong HTTP Method

```protobuf
// Bad: Using GET for creation
    rpc CreateUser(CreateUserRequest) returns (CreateUserResponse) {
option (google.api.http) = {
get: "/api/v1/user/create"  // Should be POST
    };
    }
```

### ❌ Missing Path Parameters

```protobuf
// Bad: ID in request but not in URL
    rpc GetUser(GetUserRequest) returns (GetUserResponse) {
option (google.api.http) = {
get: "/api/v1/user"  // Should be /api/v1/user/{id}
    };
    }
```

## Best Practices

1. ✅ Keep method names consistent with HTTP semantics
2. ✅ Use standard CRUD patterns where applicable
3. ✅ Include proper validation rules in request messages
4. ✅ Version your APIs from the start
5. ✅ Document custom endpoints clearly
6. ✅ Use meaningful, descriptive names
7. ✅ Follow RESTful conventions for URLs
8. ✅ Keep configuration file in sync with proto definitions

## Summary

The key to maintaining consistency:

1. Method name = Request name prefix = Response name prefix
2. HTTP endpoint reflects the operation
3. Configuration file documents all mappings
4. Validation rules align with business logic
5. Versioning is built into the structure

This ensures that your API is predictable, maintainable, and easy to consume.
