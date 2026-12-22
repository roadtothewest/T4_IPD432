// sum_vector.cpp - Actividad 2.1: Listing 1 del enunciado.
//
// Los factores de los pragmas son macros para que todas las configuraciones usen este mismo
// archivo: cada componente HLS los define en su hls_config.cfg,
//   syn.cflags=-DU_F=YYY -DP_F=XXX
// Sin cflags, ambos valen 1 (configuración base).

#define N 64        // elementos del vector x

#ifndef U_F
#define U_F 1       // factor de UNROLL (YYY)
#endif
#ifndef P_F
#define P_F 1       // factor de ARRAY_PARTITION (XXX)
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
