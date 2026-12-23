// Suma de los 64 elementos de x (Listing 1 del enunciado)
#define N 64
#ifndef U_F
#define U_F 1       // factor de UNROLL
#endif
#ifndef P_F
#define P_F 1       // factor de ARRAY_PARTITION
#endif

void sum_vector_elements(int *res, char x[N]) {
#pragma HLS ARRAY_PARTITION variable=x dim=1 factor=P_F type=block
    int r = 0;

    MAIN_LOOP: for (int i = 0; i < N; i++) {
#pragma HLS UNROLL factor=U_F
        r = r + x[i];
    }

    *res = r;
}
