`timescale 1ns / 1ps
// Output Interface: envia por UART la respuesta de cada operacion (LSB primero).
//   READ:     N palabras de W bits. Por cada una pide al core el elemento cnt y luego lo envia.
//   EUC, DOT: 1 palabra, cuando el core termina.
// Basado en el de la Tarea 2. Los elementos se piden al core por direccion (rd_req, rd_addr) en vez de
// leerse de una BRAM de resultados.
module output_interface
    import coproc_pkg::*;
(
    input  logic             clk, rst,
    input  logic             op_start,      // comienza READ, EUC o DOT
    input  opcode_t          op_code,
    output logic             rd_req,        // pide al core el elemento rd_addr
    output logic [LOGN-1:0]  rd_addr,
    input  logic             core_done,     // dout o res listos
    input  logic [W-1:0]     dout,
    input  logic [DOT_W-1:0] res,
    output logic             tx_start,
    output logic [7:0]       tx_data,
    input  logic             tx_done,
    output logic             op_done
);

    localparam int NB_W = 3;

    enum logic [2:0] {S_IDLE, S_READ, S_CORE, S_SEND, S_WAIT, S_DONE} state, state_next;

    logic [DOT_W-1:0] word;
    logic [NB_W-1:0]  nb;
    logic [LOGN-1:0]  cnt;
    logic             last_word, word_adv, cnt_rst, ser_start, ser_done;

    assign last_word = (op_code != OP_READ) || (cnt == LOGN'(N - 1));
    assign cnt_rst   = rst || (state == S_IDLE);
    assign ser_start = (state == S_SEND);
    assign rd_req    = (state == S_READ);
    assign rd_addr   = cnt;
    assign op_done   = (state == S_DONE);

    always_comb begin
        case (op_code)
            OP_READ: begin word = DOT_W'(dout); nb = NB_W'(n_bytes(W));     end
            OP_EUC:  begin word = res;          nb = NB_W'(n_bytes(EUC_W)); end
            default: begin word = res;          nb = NB_W'(n_bytes(DOT_W)); end
        endcase
    end

    // Palabras enviadas 0..N-1
    contador_en #(.N(LOGN), .MAX(N - 1)) u_word_cnt (
        .clk(clk), .rst(cnt_rst), .enable(word_adv), .counter(cnt), .tick_out()
    );

    word2byte #(.W(DOT_W), .NB_W(NB_W)) u_word2byte (
        .clk(clk), .rst(rst), .start(ser_start), .word(word), .n_bytes(nb),
        .tx_start(tx_start), .tx_data(tx_data), .tx_done(tx_done), .done(ser_done)
    );

    always_comb begin
        state_next = state;
        word_adv   = 1'b0;
        if (rst) begin
            state_next = S_IDLE;
        end else begin
            case (state)
                S_IDLE: if (op_start) state_next = (op_code == OP_READ) ? S_READ : S_CORE;
                S_READ: state_next = S_CORE;
                S_CORE: if (core_done) state_next = S_SEND;
                S_SEND: state_next = S_WAIT;
                S_WAIT: if (ser_done) begin
                    if (last_word) state_next = S_DONE;
                    else begin
                        word_adv   = 1'b1;
                        state_next = S_READ;
                    end
                end
                default: state_next = S_IDLE;
            endcase
        end
    end

    always_ff @(posedge clk) begin
        state <= state_next;
    end

endmodule
