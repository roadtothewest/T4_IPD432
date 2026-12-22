`timescale 1ns / 1ps
// Multiplexor de los 8 displays de 7 segmentos.
module sevenseg_mux #(
    parameter int CLK_FREQ_HZ = 100_000_000,
    parameter int REFRESH_HZ  = 2_000
)(
    input  logic            clk,
    input  logic            rst,
    input  logic [7:0][3:0] glyph,
    output logic [7:0]      an,
    output logic [7:0]      ca
);

    logic       digit_tick;
    logic [2:0] idx;
    logic [6:0] seg;
    logic [7:0] an_h, ca_h;
    logic [7:0] an_q, ca_q;

    tick #(
        .CLK_FREQ_HZ  (CLK_FREQ_HZ),
        .TICK_FREQ_HZ (REFRESH_HZ)
    ) u_tick (
        .clk  (clk),
        .rst  (rst),
        .tick (digit_tick)
    );

    contador_en #(
        .N(3), .MAX(7)
    ) u_digit_cnt (
        .clk      (clk),
        .rst      (rst),
        .enable   (digit_tick),
        .counter  (idx),
        .tick_out ()
    );

    glyph2seg u_dec (
        .glyph (glyph[idx]),
        .seg   (seg)
    );

    assign an_h = 8'b0000_0001 << idx;
    assign ca_h = {1'b0, seg};

    pipe_delay #(
        .W(16), .N(1)
    ) u_out_reg (
        .clk (clk),
        .rst (rst),
        .d   ({an_h, ca_h}),
        .q   ({an_q, ca_q})
    );

    assign an = ~an_q;
    assign ca = ~ca_q;

endmodule
