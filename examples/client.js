const grpc = require('@grpc/grpc-js');
const protoLoader = require('@grpc/proto-loader');
const path = require('path');

// NOTE: This client loads .proto files directly at runtime using protoLoader.
// For production use or to use generated code (like Go does), see client-generated.js
// which uses the generated code from gen/node/v1/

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

// Create client
const client = new userService.UserService(
    'localhost:50051',
    grpc.credentials.createInsecure(),
);

// Helper function to promisify client methods
function promisify(fn) {
    return function (...args) {
        return new Promise((resolve, reject) => {
            fn.call(client, ...args, (error, response) => {
                if (error) {
                    reject(error);
                } else {
                    resolve(response);
                }
            });
        });
    };
}

const createUser = promisify(client.CreateUser);
const getUser = promisify(client.GetUser);
const updateUser = promisify(client.UpdateUser);
const deleteUser = promisify(client.DeleteUser);
const listUsers = promisify(client.ListUsers);

// Example usage
async function main() {
    try {
        console.log('=== Creating User ===');
        const createResponse = await createUser({
            email: 'john.doe@example.com',
            first_name: 'John',
            last_name: 'Doe',
            phone: '+1234567890',
            age: 30,
        });
        console.log('Created user:', createResponse.user);
        const userId = createResponse.user.id;

        console.log('\n=== Getting User ===');
        const getResponse = await getUser({id: userId});
        console.log('Retrieved user:', getResponse.user);

        console.log('\n=== Updating User ===');
        const updateResponse = await updateUser({
            id: userId,
            email: 'john.updated@example.com',
            first_name: 'John',
            last_name: 'Doe',
            phone: '+1234567890',
            age: 31,
            status: 'active',
        });
        console.log('Updated user:', updateResponse.user);

        console.log('\n=== Listing Users ===');
        const listResponse = await listUsers({
            page: 1,
            page_size: 10,
            status: 'active',
        });
        console.log(`Found ${listResponse.total} users:`);
        listResponse.users.forEach(user => {
            console.log(`- ${user.first_name} ${user.last_name} (${user.email})`);
        });

        console.log('\n=== Deleting User ===');
        const deleteResponse = await deleteUser({id: userId});
        console.log('Delete response:', deleteResponse.message);

        console.log('\n=== All operations completed successfully ===');

    } catch (error) {
        console.error('Error:', error.message);
    }
}

// Run examples
main();

