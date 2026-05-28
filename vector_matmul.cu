#include <cuda_runtime.h>
#include <math.h>
#include <stdlib.h>
#include <assert.h>
#include <stdio.h>

__global__ void matrixMul(int *a, int *b, int *c, int n){
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;

    int temp_sum = 0;

    if ((row < n) && (col < n)) {
        for (int k = 0; k < n; k++){
            temp_sum += a[row*n + k] * b[k*n + col];
        }
        c[row * n + col] = temp_sum;
    }
}

void init_matrices(int *a, int *b, int n){
    for(int i = 0; i < n; i++){
        for(int j = 0; j< n;j++){
            a[i*n + j] = rand() % 100;
            b[i*n + j] = rand() % 100;
        }
    }
}

void verify_result(int *a, int *b, int *c, int n){
    int *verify_c;
    verify_c = (int*)malloc(n * n * sizeof(int));
    for (int i = 0;i< n; i++){
        for(int j =0; j<n;j++){
            for(int k = 0;k<n;k++){
                verify_c[i*n +j] += a[i*n +k] *b[k*n + j];
            }
        }
    }

    for(int i = 0;i<n;i++){
        for(int j = 0;j<n;j++){
            assert(c[i*n + j] == verify_c[i*n+j]);
        }
    }
}

int main(){
    int n = 1 << 10;

    size_t bytes = n * n * sizeof(int);

    int *h_a, *h_b, *h_c;

    h_a = (int*)malloc(bytes);
    h_b = (int*)malloc(bytes);
    h_c = (int*)malloc(bytes);

    int *d_a, *d_b, *d_c;

    cudaMalloc(&d_a, bytes);
    cudaMalloc(&d_b, bytes);
    cudaMalloc(&d_c, bytes);

    init_matrices(h_a, h_b, n);

    cudaMemcpy(d_a, h_a, bytes, cudaMemcpyHostToDevice);
    cudaMemcpy(d_b, h_b, bytes, cudaMemcpyHostToDevice);

    int BLOCK_SIZE = 16;

    int GRID_SIZE = (int)ceil(n/BLOCK_SIZE);

    dim3 grid(GRID_SIZE, GRID_SIZE);
    dim3 threads(BLOCK_SIZE, BLOCK_SIZE);

    matrixMul <<<grid, threads>>> (d_a, d_b, d_c, n);

    cudaMemcpy(h_c, d_c, bytes, cudaMemcpyDeviceToHost);

    // verify_result(h_a, h_b, h_c, n);

    printf("COMPLETED SUCCESSFULLY\n");

    return 0;
}