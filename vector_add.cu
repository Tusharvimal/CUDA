#include <cuda_runtime.h>
// #include <device_launch_parameters.h>
#include <stdlib.h>
#include <stdio.h>
#include <math.h>
#include <assert.h>

__global__ void vectorAdd(int* a, int* b, int* c, int n){
    int tid = (blockIdx.x * blockDim.x) + threadIdx.x;
    // printf("%d\n", blockDim.x); it is the number of threads per block
    // printf("%d\n", threadIdx.x); it is the id of the thread
    // printf("%d\n", tid);
    // printf("%d\n", blockIdx.x); it is the id of the block
    if (tid < n){
        c[tid] = a[tid] + b[tid];
    }
}

__global__ void vectorAddUM(int* a, int* b, int* c, int n){
    // Calculate global thread id 
    int tid = (blockIdx.x * blockDim.x) + threadIdx.x;

    // Boundary check
    if (tid < n){
        c[tid] = a[tid] + b[tid]
    }
}

void matrix_init(int *a, int n){
    for (int i=0; i<n; i++){
        a[i] = rand() % 100;
    }
}


int main(){
    // Vector size of 2^16 (65536 elements) bit shift operation
    int n = 1 << 16;
    // Host vector pointers
    int *h_a, *h_b, *h_c;
    // Device vector pointers
    int *d_a, *d_b, *d_c;
    // Allocation size for all vectors
    size_t bytes = sizeof(int) * n;

    // Allocating host memory
    h_a = (int*)malloc(bytes);
    h_b = (int*)malloc(bytes);
    h_c = (int*)malloc(bytes);

    // Allocate device memory
    cudaMalloc(&d_a, bytes);
    cudaMalloc(&d_b, bytes);
    cudaMalloc(&d_c, bytes);

    // Initialize vectors a and b with random values between 0 and 99
    matrix_init(h_a, n);
    matrix_init(h_b, n);

    // Copy data from
    cudaMemcpy(d_a, h_a, bytes, cudaMemcpyHostToDevice);
    cudaMemcpy(d_b, h_b, bytes, cudaMemcpyHostToDevice);

    // Threadblock size
    int NUM_THREADS = 256;

    // Grid Size
    int NUM_BLOCKS = (int)ceil(n / NUM_THREADS);

    // Launch kernel on default stream w/o shmem
    vectorAdd<<<NUM_BLOCKS, NUM_THREADS>>>(d_a, d_b, d_c, n);
    cudaDeviceSynchronize(); // waiting for the GPU to finish

    // Copy sum vectors from device to host
    cudaMemcpy(h_c, d_c, bytes, cudaMemcpyDeviceToHost);

    for(int i = 0; i< n;i++){
        assert(h_c[i] == h_a[i] + h_b[i]);
    }
    printf("CORRECT!\n");
}