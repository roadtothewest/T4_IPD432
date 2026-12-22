`timescale 1ns / 1ps
// Display: muestra en decimal el ultimo resultado escalar.
module display_logic #(
    parameter int CLK_FREQ_HZ = 100_000_000,
    parameter int REFRESH_HZ  = 2_000
)(
    input  logic        clk,
    input  logic        rst,
    input  logic        load,
    input  logic        on,
    input  logic [31:0] value,
    output logic [7:0]  an,
    output logic [7:0]  ca
);

    localparam int VAL_W = 32;
    localparam int ND    = 10;

    logic [4*ND-1:0] bcd;
    logic            on_r;
    logic            page_rst, sec_tick;
    logic [1:0]      page_cnt;
    logic            page_hi;
    logic [7:0][3:0] glyph;

    assign page_rst = rst || load;
    assign page_hi  = !page_cnt[1];

    bin2bcd #(
        .BIN_W(VAL_W), .ND(ND)
    ) u_bin2bcd (
        .clk   (clk),
        .rst   (rst),
        .start (load),
        .bin   (value),
        .bcd   (bcd),
        .done  ()
    );

    reg_en #(
        .W(1)
    ) u_on (
        .clk (clk),
        .rst (rst),
        .en  (load),
        .d   (on),
        .q   (on_r)
    );

    // Paginas de 2 s
    tick #(
        .CLK_FREQ_HZ  (CLK_FREQ_HZ),
        .TICK_FREQ_HZ (1)
    ) u_sec_tick (
        .clk  (clk),
        .rst  (page_rst),
        .tick (sec_tick)
    );

    contador_en #(
        .N(2), .MAX(3)
    ) u_page_cnt (
        .clk      (clk),
        .rst      (page_rst),
        .enable   (sec_tick),
        .counter  (page_cnt),
        .tick_out ()
    );

    disp_format u_fmt (
        .bcd     (bcd),
        .on      (on_r),
        .page_hi (page_hi),
        .glyph   (glyph)
    );

    sevenseg_mux #(
        .CLK_FREQ_HZ (CLK_FREQ_HZ),
        .REFRESH_HZ  (REFRESH_HZ)
    ) u_mux (
        .clk   (clk),
        .rst   (rst),
        .glyph (glyph),
        .an    (an),
        .ca    (ca)
    );

endmodule
