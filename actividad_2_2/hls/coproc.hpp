#pragma once
#include <ap_int.h>

#define N 1024                  // elementos por vector
typedef ap_uint<10> dato_t;
typedef ap_uint<30> res_t;      // 1024 * 1023^2 < 2^30

// Operaciones (op)
#define ESCRIBIR 1
#define LEER     2
#define EUCDIST  6
#define DOTPROD  7

// sel elige el vector al escribir o leer: 0 = A, 1 = B
void coproc(ap_uint<4> op, ap_uint<1> sel, ap_uint<10> addr, dato_t din,
            dato_t *dout, res_t *res);
