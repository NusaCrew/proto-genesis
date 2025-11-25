// Example Node.js client using GENERATED proto code (gen/node/v1)
// This demonstrates how to use the generated gRPC stubs directly

const grpc = require('@grpc/grpc-js');
const messages = require('../gen/node/v1/user_pb');
const services = require('../gen/node/v1/user_grpc_pb');

// Create client using generated code
const client = new services.UserServiceClient(
    'localhost:50051',
    grpc.credentials.createInsecure(),
);

// Helper function to promisify client methods
function promisify(fn) {
    return function (request) {
        return new Promise((resolve, reject) => {
            fn.call(client, request, (error, response) => {
                if (error) {
                    reject(error);
                } else {
                    resolve(response);
                }
            });
        });
    };
}

const createUser = promisify(client.createUser);
const getUser = promisify(client.getUser);
const updateUser = promisify(client.updateUser);
const deleteUser = promisify(client.deleteUser);
const listUsers = promisify(client.listUsers);

// Example usage with generated message types
async function main() {
    try {
        console.log('=== Creating User (Using Generated Code) ===');

        // Create request using generated CreateUserRequest message
        const createRequest = new messages.CreateUserRequest();
        createRequest.setEmail('john.doe@example.com');
        createRequest.setFirstName('John');
        createRequest.setLastName('Doe');
        createRequest.setPhone('+1234567890');
        createRequest.setAge(30);

        const createResponse = await createUser(createRequest);
        const user = createResponse.getUser();
        console.log('Created user:', {
            id: user.getId(),
            email: user.getEmail(),
            first_name: user.getFirstName(),
            last_name: user.getLastName(),
            phone: user.getPhone(),
            age: user.getAge(),
            status: user.getStatus(),
        });

        const userId = user.getId();

        console.log('\n=== Getting User ===');
        const getRequest = new messages.GetUserRequest();
        getRequest.setId(userId);

        const getResponse = await getUser(getRequest);
        const retrievedUser = getResponse.getUser();
        console.log('Retrieved user:', {
            id: retrievedUser.getId(),
            email: retrievedUser.getEmail(),
            first_name: retrievedUser.getFirstName(),
            last_name: retrievedUser.getLastName(),
        });

        console.log('\n=== Updating User ===');
        const updateRequest = new messages.UpdateUserRequest();
        updateRequest.setId(userId);
        updateRequest.setEmail('john.updated@example.com');
        updateRequest.setFirstName('John');
        updateRequest.setLastName('Doe');
        updateRequest.setPhone('+1234567890');
        updateRequest.setAge(31);
        updateRequest.setStatus('active');

        const updateResponse = await updateUser(updateRequest);
        const updatedUser = updateResponse.getUser();
        console.log('Updated user:', {
            id: updatedUser.getId(),
            email: updatedUser.getEmail(),
            age: updatedUser.getAge(),
        });

        console.log('\n=== Listing Users ===');
        const listRequest = new messages.ListUsersRequest();
        listRequest.setPage(1);
        listRequest.setPageSize(10);
        listRequest.setStatus('active');

        const listResponse = await listUsers(listRequest);
        console.log(`Found ${listResponse.getTotal()} users:`);
        listResponse.getUsersList().forEach(u => {
            console.log(`- ${u.getFirstName()} ${u.getLastName()} (${u.getEmail()})`);
        });

        console.log('\n=== Deleting User ===');
        const deleteRequest = new messages.DeleteUserRequest();
        deleteRequest.setId(userId);

        const deleteResponse = await deleteUser(deleteRequest);
        console.log('Delete response:', deleteResponse.getMessage());

        console.log('\n=== All operations completed successfully ===');
        console.log('\n✅ This example uses the GENERATED proto code from gen/node/v1/');

    } catch (error) {
        console.error('Error:', error.message);
        if (error.details) {
            console.error('Details:', error.details);
        }
    } finally {
        // Close the client connection
        client.close();
    }
}

// Run examples
if (require.main === module) {
    main().catch(console.error);
}

module.exports = {client, messages, services};

