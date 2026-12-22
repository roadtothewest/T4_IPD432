`timescale 1ns / 1ps
// Timeout de TIMEOUT_MS ms.
module timeout_timer #(
    parameter int CLK_FREQ_HZ = 100_000_000,
    parameter int TIMEOUT_MS  = 10
)(
    input  logic clk,
    input  logic rst,
    input  logic enable,
    output logic timeout
);

    logic ms_tick, ms_en;

    assign ms_en = enable && ms_tick;

    tick #(
        .CLK_FREQ_HZ  (CLK_FREQ_HZ),
        .TICK_FREQ_HZ (1000)
    ) u_ms_tick (
        .clk  (clk),
        .rst  (rst),
        .tick (ms_tick)
    );

    contador_en #(
        .N($clog2(TIMEOUT_MS)), .MAX(TIMEOUT_MS - 1)
    ) u_ms_cnt (
        .clk      (clk),
        .rst      (rst),
        .enable   (ms_en),
        .counter  (),
        .tick_out (timeout)
    );

endmodule
