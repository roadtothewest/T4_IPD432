`timescale 1ns / 1ps
// Pulso de 1 ciclo a TICK_FREQ_HZ.
module tick #(
    parameter int CLK_FREQ_HZ  = 100_000_000,
    parameter int TICK_FREQ_HZ = 1
)(
    input  logic clk, rst,
    output logic tick
);
    localparam int DIV       = CLK_FREQ_HZ / TICK_FREQ_HZ;
    localparam int COUNT_MAX = (DIV > 1) ? DIV - 1 : 0;
    localparam int N         = (COUNT_MAX > 0) ? $clog2(COUNT_MAX + 1) : 1;

    logic [N-1:0] count_wire;
    logic _rst;

    contador #(.N(N)) _contador (
        .clk(clk),
        .rst(_rst),
        .counter(count_wire)
    );

    always_comb begin
        tick = (count_wire == COUNT_MAX[N-1:0]);
        _rst = rst || tick;
    end
endmodule
