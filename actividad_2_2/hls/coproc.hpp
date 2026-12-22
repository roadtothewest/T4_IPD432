// coproc.hpp - Tipos e interfaz del processing core (actividad 2.2).
#pragma once
#include <ap_int.h>

#define N 1024                  // elementos por vector

typedef ap_uint<10> dato_t;     // elemento de A o B
typedef ap_uint<30> res_t;      // resultado: a lo más 1024 * 1023^2 < 2^30

// Operaciones: mismos códigos que el protocolo UART de la T3.
#define ESCRIBIR 1              // A[addr] o B[addr] = din
#define LEER     2              // dout = A[addr] o B[addr]
#define EUCDIST  6              // res = sqrt(sum (A[i] - B[i])^2), al entero más cercano
#define DOTPROD  7              // res = sum A[i] * B[i]

// sel elige el vector al escribir o leer: 0 = A, 1 = B.
void coproc(ap_uint<4> op, ap_uint<1> sel, ap_uint<10> addr, dato_t din,
            dato_t *dout, res_t *res);
