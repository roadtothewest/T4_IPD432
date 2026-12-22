`timescale 1ns / 1ps
// Top para la Nexys4 DDR: Clocking Wizard (una salida) + reset sincronizado + coprocesador.
// CLK_FREQ_HZ debe ser igual a la frecuencia de clk_out1 de clk_wiz_0 (genera los baudios);
// scripts/implementar.tcl fija ambos.
module coprocessor_top #(
    parameter int CLK_FREQ_HZ = 100_000_000,
    parameter int BAUD_RATE   = 115_200
)(
    input  logic       CLK100MHZ, CPU_RESETN,
    input  logic       UART_TXD_IN,
    output logic       UART_RXD_OUT,
    output logic [7:0] AN, CA,
    output logic       LED
);

    logic clk, locked, rst;

    clk_wiz_0 _CLK_WIZ (.clk_in1(CLK100MHZ), .reset(1'b0), .clk_out1(clk), .locked(locked));

    sync_2ff #(.INIT(1'b1)) _RST_SYNC (.clk(clk), .d(!CPU_RESETN || !locked), .q(rst));

    coprocessor #(.CLK_FREQ_HZ(CLK_FREQ_HZ), .BAUD_RATE(BAUD_RATE)) _COPROC (
        .clk(clk), .rst(rst), .rx(UART_TXD_IN), .tx(UART_RXD_OUT), .an(AN), .ca(CA), .led(LED)
    );

endmodule
