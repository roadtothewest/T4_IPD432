`timescale 1ns / 1ps
// UART del curso (uart_basic) con interfaz de bytes.
module uart_full_duplex #(
    parameter int CLK_FREQ_HZ = 100_000_000,
    parameter int BAUD_RATE   = 115_200
)(
    input  logic       clk,
    input  logic       rst,

    // Pines serie
    input  logic       rx_serial,
    output logic       tx_serial,

    // Interfaz de bytes
    output logic [7:0] rx_data,
    output logic       rx_valid,
    input  logic       tx_start,
    input  logic [7:0] tx_data,
    output logic       tx_done
);

    logic tx_busy;

    uart_basic #(
        .CLK_FREQUENCY (CLK_FREQ_HZ),
        .BAUD_RATE     (BAUD_RATE)
    ) u_uart (
        .clk      (clk),
        .reset    (rst),
        .rx       (rx_serial),
        .rx_data  (rx_data),
        .rx_ready (rx_valid),
        .tx       (tx_serial),
        .tx_start (tx_start),
        .tx_data  (tx_data),
        .tx_busy  (tx_busy)
    );

    edge_detect u_tx_done (
        .clk  (clk),
        .rst  (rst),
        .d    (tx_busy),
        .rise (),
        .fall (tx_done),
        .any  ()
    );

endmodule
