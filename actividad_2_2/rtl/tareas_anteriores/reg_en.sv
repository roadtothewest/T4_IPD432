`timescale 1ns / 1ps
// Registro con habilitacion de carga.
module reg_en #(
    parameter int W = 8
)(
    input  logic         clk,
    input  logic         rst,
    input  logic         en,
    input  logic [W-1:0] d,
    output logic [W-1:0] q
);

    logic [W-1:0] q_next;

    always_comb begin
        if (rst)     q_next = '0;
        else if (en) q_next = d;
        else         q_next = q;
    end

    always_ff @(posedge clk) begin
        q <= q_next;
    end

endmodule
