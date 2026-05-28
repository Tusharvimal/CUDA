#include <cuda_runtime.h>
#include <stdlib.h>
#include <stdio.h>
#include <math.h>
#include <assert.h>

__global__ void vectorAddUM(int *a, int *b, int *c, int n){
    int tid = (blockIdx.x * blockDim.x) + threadIdx.x;

    if (tid < n){
        c[tid] = a[tid] + b[tid];
    }
}

void init_vector(int *a,int *b, int n){
    for(int i = 0; i< n;i++){
        a[i] = rand() % 100;
        b[i] = rand() % 100;
    }
}

void check_answer(int *a, int *b, int *c, int n){
    for(int i = 0;i < n;i++){
        assert(c[i] == a[i] + b[i]);
    }
}

int main(){

    int myGpuID = cudaGetDevice(&myGpuID);
    cudaMemLocation location = {.type = cudaMemLocationTypeDevice, .id = myGpuID};
    // printf(location);

    int n = 1 << 16;

    size_t bytes = n * sizeof(int);

    int *a, *b, *c;

    cudaMallocManaged(&a, bytes);
    cudaMallocManaged(&b, bytes);
    cudaMallocManaged(&c, bytes);

    init_vector(a, b, n);

    int BLOCK_SIZE = 256;

    int GRID_SIZE = (int)ceil(n / BLOCK_SIZE);

    cudaMemPrefetchAsync(a, bytes, location, 0);
    cudaMemPrefetchAsync(b, bytes, location, 0);
    vectorAddUM <<<GRID_SIZE, BLOCK_SIZE>>> (a, b, c, n);

    cudaDeviceSynchronize();

    location = {.type = cudaMemLocationTypeHost};
    cudaMemPrefetchAsync(c, bytes, location, 0);
    cudaDeviceSynchronize();
    check_answer(a, b, c, n);

    printf("COMPLETED SUCCESSFULLY\n");

    return 0;

    // cudaDeviceProp prop;
    // cudaGetDeviceProperties(&prop, 0);
    // printf("GPU Name: %s\n", prop.name);
    // printf("Memory: %zu MB\n", prop.totalGlobalMem / 1024 / 1024);
    // printf("Multiprocessors: %d\n", prop.multiProcessorCount);
}