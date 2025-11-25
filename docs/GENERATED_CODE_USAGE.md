# Using Generated Proto Code

This guide explains how to use the generated proto code in both Go and Node.js, similar to how you would use any
compiled library.

## Overview

There are **two ways** to use proto definitions in your applications:

1. **Runtime Loading** (Proto files directly) - Quick for development
2. **Generated Code** (Pre-compiled) - **Recommended for production**

## Go Usage (Generated Code)

Go **always** uses generated code. Here's how:

### 1. Import Generated Package

```go
import (
apiv1 "proto-genesis/gen/go/v1"
)
```

### 2. Use Generated Types

```go
// Create request using generated type
req := &apiv1.CreateUserRequest{
Email:     "john@example.com",
FirstName: "John",
LastName:  "Doe",
Phone:     "+1234567890",
Age:       30,
}

// Call service
resp, err := client.CreateUser(context.Background(), req)
if err != nil {
log.Fatal(err)
}

// Access response
user := resp.User
fmt.Printf("Created user: %s\n", user.Email)
```

### Benefits

- ✅ Type safety at compile time
- ✅ IDE auto-completion
- ✅ Automatic validation (with protoc-gen-validate)
- ✅ Better performance

## Node.js Usage (Two Options)

### Option 1: Runtime Loading (Development)

**File:** `examples/client.js`

```javascript
const grpc = require('@grpc/grpc-js');
const protoLoader = require('@grpc/proto-loader');

// Load .proto file at runtime
const packageDefinition = protoLoader.loadSync('proto/v1/user.proto', {
    keepCase: true,
    longs: String,
    enums: String,
    defaults: true,
    oneofs: true
});

const protoDescriptor = grpc.loadPackageDefinition(packageDefinition);
const userService = protoDescriptor.api.v1;

// Create client
const client = new userService.UserService(
    'localhost:50051',
    grpc.credentials.createInsecure()
);

// Use plain JavaScript objects
client.CreateUser({
    email: 'john@example.com',
    first_name: 'John',
    last_name: 'Doe',
    phone: '+1234567890',
    age: 30
}, (error, response) => {
    if (error) {
        console.error(error);
        return;
    }
    console.log('Created user:', response.user);
});
```

**Pros:**

- Quick to prototype
- No build step needed
- Simple to understand

**Cons:**

- ❌ No type safety
- ❌ Runtime errors only
- ❌ Slower (loads proto at startup)
- ❌ No IDE auto-completion

### Option 2: Generated Code (Production) ✅ **RECOMMENDED**

**File:** `examples/client-generated.js`

```javascript
const grpc = require('@grpc/grpc-js');
const messages = require('../gen/node/v1/user_pb');
const services = require('../gen/node/v1/user_grpc_pb');

// Create client using generated code
const client = new services.UserServiceClient(
    'localhost:50051',
    grpc.credentials.createInsecure()
);

// Create request using generated message type
const request = new messages.CreateUserRequest();
request.setEmail('john@example.com');
request.setFirstName('John');
request.setLastName('Doe');
request.setPhone('+1234567890');
request.setAge(30);

// Call service
client.createUser(request, (error, response) => {
    if (error) {
        console.error(error);
        return;
    }

    // Access response using getter methods
    const user = response.getUser();
    console.log('Created user:', {
        id: user.getId(),
        email: user.getEmail(),
        first_name: user.getFirstName(),
        last_name: user.getLastName(),
        age: user.getAge()
    });
});
```

**Pros:**

- ✅ Better performance (pre-compiled)
- ✅ Type definitions available (.d.ts files)
- ✅ IDE auto-completion with TypeScript
- ✅ Follows the same pattern as Go
- ✅ Production-ready

**Cons:**

- Requires code generation step
- Slightly more verbose syntax

## Running the Examples

### Start the Server

```bash
# Node.js server
npm run server

# Or Go server
go run examples/server.go
```

### Run Clients

```bash
# Runtime loading (plain objects)
npm run client

# Generated code (recommended)
npm run client:generated
```

## File Structure

```
proto-genesis/
├── proto/v1/
│   └── user.proto           # Source proto definition
│
├── gen/
│   ├── go/v1/              # Generated Go code
│   │   ├── user.pb.go
│   │   ├── user_grpc.pb.go
│   │   ├── user.pb.gw.go
│   │   └── user.pb.validate.go
│   │
│   └── node/v1/            # Generated Node.js code
│       ├── user_pb.js           # Message types
│       ├── user_pb.d.ts         # TypeScript definitions for messages
│       ├── user_grpc_pb.js      # Service client
│       └── user_grpc_pb.d.ts    # TypeScript definitions for service
│
└── examples/
    ├── server.go                # Go server (uses generated code)
    ├── server.js                # Node.js server (runtime loading)
    ├── client.js                # Node.js client (runtime loading)
    └── client-generated.js      # Node.js client (generated code) ⭐
```

## TypeScript Support

The generated code includes TypeScript definitions. Here's how to use them:

```typescript
import * as grpc from '@grpc/grpc-js';
import * as messages from '../gen/node/v1/user_pb';
import * as services from '../gen/node/v1/user_grpc_pb';

// Client with type safety
const client = new services.UserServiceClient(
    'localhost:50051',
    grpc.credentials.createInsecure()
);

// Request with type checking
const request = new messages.CreateUserRequest();
request.setEmail('john@example.com');  // TypeScript knows this method exists
request.setFirstName('John');
request.setLastName('Doe');
request.setPhone('+1234567890');
request.setAge(30);

// Async wrapper with types
function createUser(req: messages.CreateUserRequest): Promise<messages.CreateUserResponse> {
    return new Promise((resolve, reject) => {
        client.createUser(req, (error, response) => {
            if (error) reject(error);
            else resolve(response!);
        });
    });
}

// Use it
const response = await createUser(request);
const user = response.getUser()!;
console.log(`Created user: ${user.getEmail()}`);
```

## Best Practices

### ✅ DO

1. **Use generated code in production** for both Go and Node.js
2. **Regenerate code** after every proto file change
3. **Commit generated code** to version control (or use CI/CD to generate)
4. **Use TypeScript** with Node.js for better type safety
5. **Use getter/setter methods** with generated Node.js code

### ❌ DON'T

1. **Don't** manually edit generated files
2. **Don't** mix runtime loading and generated code in the same project
3. **Don't** skip regeneration after proto changes
4. **Don't** use runtime loading in production (Node.js)

## Comparison Table

| Feature          | Go             | Node.js (Runtime)  | Node.js (Generated) |
|------------------|----------------|--------------------|---------------------|
| Type Safety      | ✅ Compile-time | ❌ None             | ⚠️ With TypeScript  |
| Performance      | ✅ Fast         | ⚠️ Slower startup  | ✅ Fast              |
| Auto-completion  | ✅ Yes          | ❌ No               | ✅ Yes (with TS)     |
| Build Step       | Required       | Not needed         | Required            |
| Production Ready | ✅ Yes          | ⚠️ Not recommended | ✅ Yes               |
| Validation       | ✅ Automatic    | ❌ Manual           | ✅ Automatic         |

## Common Patterns

### Creating Messages

**Go:**

```go
user := &apiv1.User{
Id:        "user-123",
Email:     "john@example.com",
FirstName: "John",
LastName:  "Doe",
}
```

**Node.js (Generated):**

```javascript
const user = new messages.User();
user.setId('user-123');
user.setEmail('john@example.com');
user.setFirstName('John');
user.setLastName('Doe');
```

### Accessing Fields

**Go:**

```go
email := user.Email
age := user.Age
```

**Node.js (Generated):**

```javascript
const email = user.getEmail();
const age = user.getAge();
```

### Lists/Arrays

**Go:**

```go
users := response.Users
for _, user := range users {
fmt.Println(user.Email)
}
```

**Node.js (Generated):**

```javascript
const users = response.getUsersList();
users.forEach(user => {
    console.log(user.getEmail());
});
```

## Troubleshooting

### "Cannot find module '../gen/node/v1/user_pb'"

**Solution:** Generate the code first:

```bash
./scripts/generate.sh
# or
npm run generate
```

### TypeScript errors with generated code

**Solution:** Install type definitions:

```bash
npm install --save-dev @types/google-protobuf
```

### "user.getEmail is not a function"

**Cause:** You're using runtime loading syntax with generated code.

**Solution:** Use getter methods:

```javascript
// Wrong (runtime loading style)
const email = user.email;

// Correct (generated code style)
const email = user.getEmail();
```

## Summary

- **Go**: Always uses generated code (no choice, and that's good!)
- **Node.js**: Use `client-generated.js` pattern for production
- **TypeScript**: Strongly recommended with Node.js generated code
- **Pattern**: Generated code follows the same principles across languages

The generated code approach provides better performance, type safety, and follows best practices used in production
systems.
