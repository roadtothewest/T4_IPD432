`timescale 1ns / 1ps
// Correccion +3 de un digito BCD (double dabble).
module bcd_add3 (
    input  logic [3:0] din,
    output logic [3:0] dout
);

    assign dout = (din >= 4'd5) ? (din + 4'd3) : din;

endmodule
