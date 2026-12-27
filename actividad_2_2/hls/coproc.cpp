// Processing core: eucDist y dotProd. A y B quedan guardados dentro del core.
#include "coproc.hpp"
#include <hls_math.h>

#define U 128       // elementos por iteración; cada banco entrega 2 por ciclo

void coproc(ap_uint<4> op, ap_uint<1> sel, ap_uint<10> addr, dato_t din,
            dato_t *dout, res_t *res) {
    static dato_t A[N];
    static dato_t B[N];
#pragma HLS ARRAY_PARTITION variable=A type=cyclic factor=U/2
#pragma HLS ARRAY_PARTITION variable=B type=cyclic factor=U/2

    if (op == ESCRIBIR) {
        if (sel == 0) A[addr] = din;
        else          B[addr] = din;
    } else if (op == LEER) {
        if (sel == 0) *dout = A[addr];
        else          *dout = B[addr];
    } else if (op == EUCDIST || op == DOTPROD) {
        ap_uint<30> suma = 0;
        SUMA: for (int i = 0; i < N; i += U) {
#pragma HLS PIPELINE II=1
            int parcial = 0;                // separada de suma: menor período en Vivado
            for (int j = 0; j < U; j++) {
#pragma HLS UNROLL
                int d = A[i + j] - B[i + j];
                int x = (op == EUCDIST) ? d : (int)A[i + j];
                int y = (op == EUCDIST) ? d : (int)B[i + j];
                parcial += x * y;           // mismo multiplicador para ambas operaciones
            }
            suma += parcial;
        }
        if (op == EUCDIST) *res = hls::sqrt(suma);
        else               *res = suma;
    }
}
