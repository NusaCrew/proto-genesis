const grpc = require('@grpc/grpc-js');
const protoLoader = require('@grpc/proto-loader');
const path = require('path');

// Load proto file
const PROTO_PATH = path.join(__dirname, '../proto/v1/user.proto');
const packageDefinition = protoLoader.loadSync(PROTO_PATH, {
    keepCase: true,
    longs: String,
    enums: String,
    defaults: true,
    oneofs: true,
    includeDirs: [
        path.join(__dirname, '../proto'),
    ],
});

const protoDescriptor = grpc.loadPackageDefinition(packageDefinition);
const userService = protoDescriptor.api.v1;

// Example server implementation
const userDatabase = new Map();
let userIdCounter = 1;

const server = new grpc.Server();

server.addService(userService.UserService.service, {
    CreateUser: (call, callback) => {
        const request = call.request;

        // Generate user ID
        const userId = `user-${userIdCounter++}`;

        // Create user object
        const user = {
            id: userId,
            email: request.email,
            first_name: request.first_name,
            last_name: request.last_name,
            phone: request.phone,
            age: request.age,
            status: 'active',
            created_at: Date.now(),
            updated_at: Date.now(),
        };

        // Store in database
        userDatabase.set(userId, user);

        // Return response
        callback(null, {
            user: user,
            message: 'User created successfully',
        });
    },

    GetUser: (call, callback) => {
        const userId = call.request.id;
        const user = userDatabase.get(userId);

        if (!user) {
            callback({
                code: grpc.status.NOT_FOUND,
                message: 'User not found',
            });
            return;
        }

        callback(null, {user: user});
    },

    UpdateUser: (call, callback) => {
        const request = call.request;
        const user = userDatabase.get(request.id);

        if (!user) {
            callback({
                code: grpc.status.NOT_FOUND,
                message: 'User not found',
            });
            return;
        }

        // Update user fields
        const updatedUser = {
            ...user,
            email: request.email || user.email,
            first_name: request.first_name || user.first_name,
            last_name: request.last_name || user.last_name,
            phone: request.phone || user.phone,
            age: request.age || user.age,
            status: request.status || user.status,
            updated_at: Date.now(),
        };

        userDatabase.set(request.id, updatedUser);

        callback(null, {
            user: updatedUser,
            message: 'User updated successfully',
        });
    },

    DeleteUser: (call, callback) => {
        const userId = call.request.id;
        const deleted = userDatabase.delete(userId);

        if (!deleted) {
            callback({
                code: grpc.status.NOT_FOUND,
                message: 'User not found',
            });
            return;
        }

        callback(null, {
            message: 'User deleted successfully',
            success: true,
        });
    },

    ListUsers: (call, callback) => {
        const request = call.request;
        const page = request.page || 1;
        const pageSize = request.page_size || 10;
        const status = request.status;

        // Get all users
        let users = Array.from(userDatabase.values());

        // Filter by status if provided
        if (status) {
            users = users.filter(u => u.status === status);
        }

        // Pagination
        const total = users.length;
        const start = (page - 1) * pageSize;
        const end = start + pageSize;
        const paginatedUsers = users.slice(start, end);

        callback(null, {
            users: paginatedUsers,
            total: total,
            page: page,
            page_size: pageSize,
        });
    },
});

// Start server
const PORT = process.env.PORT || '50051';
server.bindAsync(
    `0.0.0.0:${PORT}`,
    grpc.ServerCredentials.createInsecure(),
    (error, port) => {
        if (error) {
            console.error('Failed to start server:', error);
            return;
        }
        console.log(`gRPC server running on port ${port}`);
        server.start();
    },
);

