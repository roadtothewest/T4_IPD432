// Compara el core con los resultados calculados aquí.
#include "coproc.hpp"
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

#ifndef PASO
#define PASO 7      // salto entre raíces probadas; para co-simular: -DPASO=8192
#endif

static int a[N], b[N];      // copia de A y B
static int errores = 0;
static dato_t dout;
static res_t res;

static void escribir(int i, int va, int vb) {
    a[i] = va;  coproc(ESCRIBIR, 0, i, va, &dout, &res);
    b[i] = vb;  coproc(ESCRIBIR, 1, i, vb, &dout, &res);
}

static void comparar() {
    int s = 0, p = 0;
    for (int i = 0; i < N; i++) {
        coproc(LEER, 0, i, 0, &dout, &res);  errores += (dout != a[i]);
        coproc(LEER, 1, i, 0, &dout, &res);  errores += (dout != b[i]);
        s += (a[i] - b[i]) * (a[i] - b[i]);
        p += a[i] * b[i];
    }
    coproc(EUCDIST, 0, 0, 0, &dout, &res);  errores += (res != lround(sqrt(s)));
    coproc(DOTPROD, 0, 0, 0, &dout, &res);  errores += (res != p);
}

int main() {
    // 4 pares extremos y 6 aleatorios
    for (int t = 0; t < 10; t++) {
        for (int i = 0; i < N; i++) {
            if (t < 4) escribir(i, 1023 * (t & 1), 1023 * (t >> 1));
            else       escribir(i, rand() % 1024, rand() % 1024);
        }
        comparar();
    }

    // Sumas donde cambia el redondeo de la raíz: r^2 + r y r^2 + r + 1
    for (int r = 1; r < 32736; r += PASO)
        for (int k = 0; k < 2; k++) {
            int falta = r * r + r + k;
            for (int i = 0; i < N; i++) {
                int v = fmin(1023, floor(sqrt(falta)));
                escribir(i, v, 0);
                falta -= v * v;
            }
            comparar();
        }

    printf("%d errores\n", errores);
    return errores != 0;
}
