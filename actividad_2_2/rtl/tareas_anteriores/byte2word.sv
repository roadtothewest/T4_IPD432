`timescale 1ns / 1ps
// Arma una palabra de W bits a partir de bytes (LSB primero). Admite W <= 8 (1 byte).
module byte2word #(
    parameter int W = 11
)(
    input  logic         clk, rst, clear,
    input  logic [7:0]   byte_in,
    input  logic         byte_valid,
    output logic [W-1:0] word,
    output logic         word_valid
);

    localparam int NB    = (W + 7) / 8;
    localparam int IDX_W = (NB > 1) ? $clog2(NB) : 1;

    logic [8*NB-1:0] shreg, shreg_next, assembled;
    logic            idx_rst;

    assign idx_rst = rst || clear;
    assign word    = assembled[W-1:0];

    if (NB > 1) begin : g_multi
        assign assembled = {byte_in, shreg[8*NB-1:8]};
    end else begin : g_single
        assign assembled = byte_in;
    end

    // Indice de byte 0..NB-1; tick_out = ultimo byte de la palabra
    contador_en #(.N(IDX_W), .MAX(NB - 1)) u_idx_cnt (
        .clk(clk), .rst(idx_rst), .enable(byte_valid), .counter(), .tick_out(word_valid)
    );

    always_comb begin
        shreg_next = shreg;
        if (idx_rst)         shreg_next = '0;
        else if (byte_valid) shreg_next = assembled;
    end

    always_ff @(posedge clk) begin
        shreg <= shreg_next;
    end

endmodule
