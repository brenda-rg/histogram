#include <stdio.h>
#define BLOCK_SIZE 512
#define GRID_SIZE 16
__global__ void histo_kernel(unsigned int* input, unsigned int* bins, unsigned int num_elements, unsigned int num_bins)
{
	
    /*************************************************************************/
    // INSERT KERNEL CODE HERE
    extern __shared__ unsigned int private_histo[];
    unsigned int tid = threadIdx.x;
    unsigned int i = threadIdx.x + blockIdx.x * blockDim.x;
    unsigned int stride = blockDim.x * gridDim.x;

    for (unsigned int j = tid; j < num_bins; j += blockDim.x) {
        private_histo[j] = 0;
    }

    __syncthreads();

    while (i < num_elements) {
        if (input[i] < num_bins) {
            atomicAdd(&(private_histo[input[i]]), 1);
        }
        i += stride;
    }

    __syncthreads();

    for (unsigned int k = tid; k < num_bins; k += blockDim.x) {
        atomicAdd(&(bins[k]), private_histo[k]);
    }

	  /*************************************************************************/
}

void histogram(unsigned int* input, unsigned int* bins, unsigned int num_elements, unsigned int num_bins) {

	  /*************************************************************************/
    //INSERT CODE HERE
	dim3 DimGrid(GRID_SIZE);
	dim3 DimBlock(BLOCK_SIZE);
	histo_kernel<<<DimGrid, DimBlock, num_bins * sizeof(unsigned int)>>>(input, bins, num_elements, num_bins);

	  /*************************************************************************/

}


