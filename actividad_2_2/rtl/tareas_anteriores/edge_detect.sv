`timescale 1ns / 1ps
// Detector de flancos.
module edge_detect (
    input  logic clk,
    input  logic rst,
    input  logic d,
    output logic rise,
    output logic fall,
    output logic any
);

    logic d_r, d_next;

    assign d_next = rst ? 1'b0 : d;
    assign rise   = !rst &&  d && !d_r;
    assign fall   = !rst && !d &&  d_r;
    assign any    = rise || fall;

    always_ff @(posedge clk) begin
        d_r <= d_next;
    end

endmodule
