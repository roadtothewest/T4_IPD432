// tb_coproc.cpp - Testbench del processing core (actividad 2.2).
//
// Los resultados esperados se calculan aquí con enteros de 64 bits. La raíz se comprueba sin
// calcular otra raíz: r es sqrt(s) redondeado al entero más cercano si y solo si
//     (r - 0,5)^2 <= s < (r + 0,5)^2,  que con s entero equivale a  r^2 - r < s <= r^2 + r.
//
// Pruebas:
//   1. Todos los pares (a, b) de 10 bits: A[i] = i, B[i] = (i + k) mod 1024, k = 0..1023.
//   2. Todos los puntos donde cambia el redondeo de la raíz: s = r^2 + r y s = r^2 + r + 1
//      para r = 1..32735 (la distancia máxima es 32736).
//   3. Casos extremos.
//   4. Vectores aleatorios.
// Los vectores se releen con LEER. Con -DCORTO usa un subconjunto,
// para la co-simulación, que simula el RTL ciclo a ciclo.
#include "coproc.hpp"
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

static int a[N], b[N];          // copia de lo que debe haber en A y B
static int errores = 0, pruebas = 0;

static void escribir(int sel, int i, int valor) {
    dato_t dout; res_t res;
    coproc(ESCRIBIR, sel, i, valor, &dout, &res);
    if (sel == 0) a[i] = valor; else b[i] = valor;
}

static void revisar(bool ok, const char *que, long long obtenido) {
    pruebas++;
    if (!ok && errores++ < 10) printf("ERROR en %s: obtenido %lld\n", que, obtenido);
}

static void leer_vectores() {
    dato_t dout; res_t res;
    for (int i = 0; i < N; i++) {
        coproc(LEER, 0, i, 0, &dout, &res); revisar(dout == a[i], "leer A", dout);
        coproc(LEER, 1, i, 0, &dout, &res); revisar(dout == b[i], "leer B", dout);
    }
}

static void operar() {
    dato_t dout; res_t res;
    long long s = 0, p = 0;
    for (int i = 0; i < N; i++) {
        s += (long long)(a[i] - b[i]) * (a[i] - b[i]);
        p += (long long)a[i] * b[i];
    }
    coproc(EUCDIST, 0, 0, 0, &dout, &res);
    long long r = res;
    revisar(s == 0 ? r == 0 : (r * r - r < s && s <= r * r + r), "eucDist", r);
    coproc(DOTPROD, 0, 0, 0, &dout, &res);
    revisar(res == p, "dotProd", res);
}

// Deja en A un vector cuya suma de cuadrados es s (B = 0): en cada elemento, el mayor cuadrado
// que cabe en lo que falta. Solo escribe los elementos que cambian.
static void suma_de_cuadrados(long long s) {
    for (int i = 0; i < N; i++) {
        int v = (int)sqrt((double)s);
        if (v > 1023) v = 1023;
        if (a[i] != v) escribir(0, i, v);
        s -= (long long)v * v;
    }
}

int main() {
#ifdef CORTO
    const int PASO_K = 512, PASO_R = 8192, ALEATORIOS = 2;
#else
    const int PASO_K = 1, PASO_R = 1, ALEATORIOS = 200;
#endif

    for (int k = 0; k < N; k += PASO_K) {
        for (int i = 0; i < N; i++) { escribir(0, i, i); escribir(1, i, (i + k) % N); }
        leer_vectores();
        operar();
    }

    for (int i = 0; i < N; i++) { escribir(0, i, 0); escribir(1, i, 0); }
    for (long long r = 1; r <= 32735; r += PASO_R) {
        suma_de_cuadrados(r * r + r);     operar();
        suma_de_cuadrados(r * r + r + 1); operar();
    }

    const int ext[4][2] = {{0, 0}, {1023, 1023}, {1023, 0}, {0, 1023}};
    for (int e = 0; e < 4; e++) {
        for (int i = 0; i < N; i++) { escribir(0, i, ext[e][0]); escribir(1, i, ext[e][1]); }
        operar();
    }

    srand(432);
    for (int t = 0; t < ALEATORIOS; t++) {
        for (int i = 0; i < N; i++) { escribir(0, i, rand() % 1024); escribir(1, i, rand() % 1024); }
        leer_vectores();
        operar();
    }

    printf("%d comprobaciones, %d errores\n", pruebas, errores);
    return errores != 0;
}
