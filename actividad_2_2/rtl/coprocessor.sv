`timescale 1ns / 1ps
// Coprocesador completo en un solo dominio de reloj:
// UART + Command Decoder + processing core de HLS (con las memorias A y B) + Output Interface + display.
module coprocessor
    import coproc_pkg::*;
#(
    parameter int CLK_FREQ_HZ = 100_000_000,
    parameter int BAUD_RATE   = 115_200,
    parameter int TIMEOUT_MS  = 10
)(
    input  logic       clk, rst, rx,
    output logic       tx,
    output logic [7:0] an, ca,
    output logic       led
);

    logic [7:0]       rx_data, tx_data;
    logic             rx_valid, tx_start, tx_done;
    logic             we, op_start, op_sel, op_done, dec_busy, cmd_done;
    logic [LOGN-1:0]  waddr, rd_addr;
    logic [W-1:0]     wdata, dout;
    opcode_t          op_code;
    logic             rd_req, core_req, core_done;
    logic [DOT_W-1:0] res;

    uart_full_duplex #(.CLK_FREQ_HZ(CLK_FREQ_HZ), .BAUD_RATE(BAUD_RATE)) _UART (
        .clk(clk), .rst(rst), .rx_serial(rx), .tx_serial(tx), .rx_data(rx_data), .rx_valid(rx_valid),
        .tx_start(tx_start), .tx_data(tx_data), .tx_done(tx_done)
    );

    cmd_decoder #(.CLK_FREQ_HZ(CLK_FREQ_HZ), .TIMEOUT_MS(TIMEOUT_MS)) _CMD_DECODER (
        .clk(clk), .rst(rst), .rx_data(rx_data), .rx_valid(rx_valid),
        .we(we), .waddr(waddr), .wdata(wdata),
        .op_start(op_start), .op_code(op_code), .op_sel(op_sel), .op_done(op_done),
        .busy(dec_busy), .cmd_done(cmd_done)
    );

    // Una llamada al core por palabra escrita, por palabra leida o por operacion.
    // La UART entrega una palabra cada 2 bytes, mucho mas lento que una escritura del core.
    assign core_req = we || rd_req || (op_start && op_code != OP_READ);

    core_if _CORE_IF (
        .clk(clk), .rst(rst), .req(core_req), .op(op_code), .sel(op_sel),
        .addr(we ? waddr : rd_addr), .din(wdata), .dout(dout), .res(res), .done(core_done)
    );

    output_interface _OUT_IF (
        .clk(clk), .rst(rst), .op_start(op_start), .op_code(op_code),
        .rd_req(rd_req), .rd_addr(rd_addr), .core_done(core_done), .dout(dout), .res(res),
        .tx_start(tx_start), .tx_data(tx_data), .tx_done(tx_done), .op_done(op_done)
    );

    // Display: ultimo resultado escalar en decimal. LED: device ocupado
    display_logic #(.CLK_FREQ_HZ(CLK_FREQ_HZ)) _DISPLAY (
        .clk(clk), .rst(rst), .load(cmd_done), .on(op_code == OP_EUC || op_code == OP_DOT),
        .value(32'(res)), .an(an), .ca(ca)
    );

    assign led = dec_busy;

endmodule
