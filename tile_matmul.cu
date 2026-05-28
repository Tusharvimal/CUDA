#include <cuda_runtime.h>
#include <stdlib.h>
#include <assert.h>
#include <math.h>
#include <stdio.h>

#define SHMEM_SIZE 16 *16 *4;

__global__ void tileMatrixMul(int *a, int *b, int *c, int n, int tile_size){
    __shared__ int A[SHMEM_SIZE];
    __shared__ int B[SHMEM_SIZE];

    int tx = threadIdx.x;
    int ty = threadIdx.y;
    int bx = blockIdx.x;
    int by = blockIdx.y;

    int row = by * tile_size + ty;
    int col = bx * tile_size + tx;

    int temp_val = 0;

    for(int i = 0; i < (n / tile_size); i++){
        
    }
}

void init_matrix(int *a, int *b, int n){
    for(int i = 0; i< n; i++){
        for(int j = 0;j < n;j++){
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

    init_matrix(h_a, h_b, n);

    cudaMemcpy(d_a, h_a, bytes, cudaMemcpyHostToDevice);
    cudaMemcpy(d_b, h_b, bytes, cudaMemcpyHostToDevice);

    int BLOCK_SIZE = 16;

    int GRID_SIZE = (int)ceil(n / BLOCK_SIZE);

    dim3 grid(GRID_SIZE, GRID_SIZE);
    dim3 threads(BLOCK_SIZE, BLOCK_SIZE);

    tiledMatrixMul <<<grid, threads>>> (d_a, d_b, d_c, n, BLOCK_SIZE);

    cudaMemcpy(h_c, d_c, bytes, cudaMemcpyDeviceToHost);

    verify_result(h_a, h_b, h_c, n);

    free(h_a);
    free(h_b);
    free(h_c);

    cudaFree(d_a);
    cudaFree(d_b);
    cudaFree(d_c);

    printf("COMPLETED SUCCESSFULLY\n");

    return 0;
}