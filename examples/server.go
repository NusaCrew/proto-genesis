package main

import (
	"context"
	"fmt"
	"log"
	"net"
	"net/http"
	apiv1 "proto-genesis/gen/go/v1"
	"time"

	"github.com/grpc-ecosystem/grpc-gateway/v2/runtime"
	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials/insecure"
	apiv1 "proto-genesis/gen/go/api/v1"
)

const (
	grpcPort = ":50051"
	httpPort = ":8080"
)

// Example server implementation
// Uncomment after generating proto code

type userServer struct {
	apiv1.UnimplementedUserServiceServer
}

func (s *userServer) CreateUser(ctx context.Context, req *apiv1.proto) (*apiv1.CreateUserResponse, error) {
	// Validation is automatic via protoc-gen-validate
	user := &apiv1.User{
		Id:        "user-123",
		Email:     req.Email,
		FirstName: req.FirstName,
		LastName:  req.LastName,
		Phone:     req.Phone,
		Age:       req.Age,
		Status:    "active",
		CreatedAt: time.Now().Unix(),
		UpdatedAt: time.Now().Unix(),
	}

	return &apiv1.CreateUserResponse{
		User:    user,
		Message: "User created successfully",
	}, nil
}

func (s *userServer) GetUser(ctx context.Context, req *apiv1.GetUserRequest) (*apiv1.GetUserResponse, error) {
	// Implementation here
	return &apiv1.GetUserResponse{}, nil
}

func (s *userServer) UpdateUser(ctx context.Context, req *apiv1.UpdateUserRequest) (*apiv1.UpdateUserResponse, error) {
	// Implementation here
	return &apiv1.UpdateUserResponse{}, nil
}

func (s *userServer) DeleteUser(ctx context.Context, req *apiv1.DeleteUserRequest) (*apiv1.DeleteUserResponse, error) {
	// Implementation here
	return &apiv1.DeleteUserResponse{
		Message: "User deleted successfully",
		Success: true,
	}, nil
}

func (s *userServer) ListUsers(ctx context.Context, req *apiv1.ListUsersRequest) (*apiv1.ListUsersResponse, error) {
	// Implementation here
	return &apiv1.ListUsersResponse{}, nil
}

func main() {
	// Start gRPC server
	go func() {
		if err := startGRPCServer(); err != nil {
			log.Fatalf("Failed to start gRPC server: %v", err)
		}
	}()

	// Start HTTP gateway server
	if err := startHTTPServer(); err != nil {
		log.Fatalf("Failed to start HTTP server: %v", err)
	}
}

func startGRPCServer() error {
	lis, err := net.Listen("tcp", grpcPort)
	if err != nil {
		return fmt.Errorf("failed to listen: %v", err)
	}

	s := grpc.NewServer()

	// Register your service here after generating proto code
	apiv1.RegisterUserServiceServer(s, &userServer{})

	log.Printf("gRPC server listening on %s", grpcPort)
	return s.Serve(lis)
}

func startHTTPServer() error {
	ctx := context.Background()
	ctx, cancel := context.WithCancel(ctx)
	defer cancel()

	// Create gRPC-Gateway mux
	mux := runtime.NewServeMux()

	// Register gateway handlers after generating proto code
	opts := []grpc.DialOption{grpc.WithTransportCredentials(insecure.NewCredentials())}
	err := apiv1.RegisterUserServiceHandlerFromEndpoint(ctx, mux, "localhost"+grpcPort, opts)
	if err != nil {
		return fmt.Errorf("failed to register gateway: %v", err)
	}

	log.Printf("HTTP server listening on %s", httpPort)
	log.Printf("Endpoints available at http://localhost%s/api/v1/", httpPort)
	return http.ListenAndServe(httpPort, mux)
}
