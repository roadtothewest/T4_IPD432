// coproc.cpp - Processing core del coprocesador (actividad 2.2): EucDist y DotProd sobre
// vectores de 1024 elementos de 10 bits, con las memorias A y B dentro del core.
#include "coproc.hpp"
#include <hls_math.h>

#define U 128                   // elementos procesados por iteración (y por ciclo, con II = 1)

void coproc(ap_uint<4> op, ap_uint<1> sel, ap_uint<10> addr, dato_t din,
            dato_t *dout, res_t *res) {
    // static: las memorias quedan dentro del core y conservan los datos entre llamadas.
    // cyclic: los U elementos consecutivos de cada iteración quedan repartidos en los bancos.
    // U/2 bancos: cada uno entrega 2 elementos por ciclo.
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
        // Un solo for para las dos operaciones: comparten los U multiplicadores.
        ap_uint<30> suma = 0;
        SUMA: for (int i = 0; i < N; i += U) {
#pragma HLS PIPELINE II=1
            // Suma de los U productos, separada de "suma": así la dependencia entre iteraciones
            // es una sola suma y el II puede ser 1.
            int parcial = 0;
            for (int j = 0; j < U; j++) {
#pragma HLS UNROLL
                int d = A[i + j] - B[i + j];
                int x = (op == EUCDIST) ? d : (int)A[i + j];
                int y = (op == EUCDIST) ? d : (int)B[i + j];
                parcial += x * y;
            }
            suma += parcial;
        }
        if (op == EUCDIST) *res = hls::sqrt(suma);  // entera, redondeada al más cercano
        else               *res = suma;
    }
}
