`timescale 1ns / 1ps
// Linea de retardo de N ciclos.
module pipe_delay #(
    parameter int W = 1,
    parameter int N = 1
)(
    input  logic         clk,
    input  logic         rst,
    input  logic [W-1:0] d,
    output logic [W-1:0] q
);

    logic [N-1:0][W-1:0] stage, stage_next;

    always_comb begin
        stage_next[0] = rst ? '0 : d;
        for (int i = 1; i < N; i++) begin
            stage_next[i] = rst ? '0 : stage[i-1];
        end
    end

    assign q = stage[N-1];

    always_ff @(posedge clk) begin
        stage <= stage_next;
    end

endmodule
