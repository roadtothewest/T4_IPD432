`timescale 1ns / 1ps
// Códigos de operación, iguales en el protocolo UART, en el RTL y en el core de HLS (coproc.hpp).
// Comando UART: byte = {opcode, 3'b000, sel}, sel: 0 = A, 1 = B.
package coproc_pkg;

    typedef enum logic [3:0] {
        OP_NOP   = 4'h0,
        OP_WRITE = 4'h1,
        OP_READ  = 4'h2,
        OP_EUC   = 4'h6,
        OP_DOT   = 4'h7
    } opcode_t;

    localparam int N      = 1024;   // elementos por vector
    localparam int LOGN   = 10;
    localparam int W      = 10;     // bits por elemento
    localparam int EUC_W  = 15;     // distancia maxima: 1023 * sqrt(1024) = 32736
    localparam int DOT_W  = 30;     // maximo: 1024 * 1023^2 < 2^30

    // Bytes por palabra de 'bits' bits (se envian LSB primero)
    function automatic int n_bytes(input int bits);
        return (bits + 7) / 8;
    endfunction

endpackage
