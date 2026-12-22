`timescale 1ns / 1ps
// Interfaz entre el resto del sistema y el processing core generado por Vitis HLS (coproc).
// Una peticion (req, 1 ciclo) = una llamada al core. Protocolo ap_ctrl_hs de HLS:
//   - ap_start se mantiene en 1, con los argumentos estables, hasta que el core responde ap_ready;
//   - ap_done dura 1 ciclo, y dout/res son validos cuando su ap_vld vale 1.
// done (1 ciclo) avisa que dout y res ya estan guardados aqui.

// Solo al implementar con la opcion ila: conserva estas senales para conectarlas al ILA
`ifdef ILA
    `define DEPURAR (* mark_debug = "true" *)
`else
    `define DEPURAR
`endif

module core_if
    import coproc_pkg::*;
(
    input  logic             clk, rst,
    input  logic             req,
    input  opcode_t          op,
    input  logic             sel,
    input  logic [LOGN-1:0]  addr,
    input  logic [W-1:0]     din,
    output logic [W-1:0]     dout,
    `DEPURAR output logic [DOT_W-1:0] res,
    output logic             done
);

    `DEPURAR logic       ap_start, ap_done;
    `DEPURAR logic [3:0] op_r;
    logic             ap_idle, ap_ready;
    logic             sel_r;
    logic [LOGN-1:0]  addr_r;
    logic [W-1:0]     din_r;
    logic [W-1:0]     core_dout;
    logic [DOT_W-1:0] core_res;
    logic             dout_vld, res_vld;

    // Argumentos de la llamada: se capturan con req y quedan fijos
    always_ff @(posedge clk) begin
        if (req) begin
            op_r   <= op;
            sel_r  <= sel;
            addr_r <= addr;
            din_r  <= din;
        end
    end

    always_ff @(posedge clk) begin
        if (rst)           ap_start <= 1'b0;
        else if (req)      ap_start <= 1'b1;
        else if (ap_ready) ap_start <= 1'b0;
    end

    // Processing core: Verilog generado por Vitis HLS a partir de hls/coproc.cpp
    coproc _CORE (
        .ap_clk      (clk),
        .ap_rst      (rst),
        .ap_start    (ap_start),
        .ap_done     (ap_done),
        .ap_idle     (ap_idle),
        .ap_ready    (ap_ready),
        .op          (op_r),
        .sel         (sel_r),
        .addr        (addr_r),
        .din         (din_r),
        .dout        (core_dout),
        .dout_ap_vld (dout_vld),
        .res         (core_res),
        .res_ap_vld  (res_vld)
    );

    // Resultados: se guardan cuando el core los marca como validos
    always_ff @(posedge clk) begin
        if (dout_vld) dout <= core_dout;
        if (res_vld)  res  <= core_res;
    end

    always_ff @(posedge clk) begin
        if (rst) done <= 1'b0;
        else     done <= ap_done;
    end

endmodule
