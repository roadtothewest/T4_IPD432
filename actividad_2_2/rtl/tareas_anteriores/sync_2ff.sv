`timescale 1ns / 1ps
// Sincronizador de 2 flip-flops.
module sync_2ff #(
    parameter bit INIT = 1'b0
)(
    input  logic clk,
    input  logic d,
    output logic q
);

    (* ASYNC_REG = "TRUE" *) logic [1:0] sync = {2{INIT}};
    logic [1:0] sync_next;

    assign sync_next = {sync[0], d};
    assign q         = sync[1];

    always_ff @(posedge clk) begin
        sync <= sync_next;
    end

endmodule
