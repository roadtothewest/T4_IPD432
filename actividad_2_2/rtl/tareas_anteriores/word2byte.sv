`timescale 1ns / 1ps
// Envia una palabra como n_bytes bytes (LSB primero). W no necesita ser multiplo de 8.
module word2byte #(
    parameter int W    = 32,
    parameter int NB_W = 3
)(
    input  logic            clk, rst, start,
    input  logic [W-1:0]    word,
    input  logic [NB_W-1:0] n_bytes,
    output logic            tx_start,
    output logic [7:0]      tx_data,
    input  logic            tx_done,
    output logic            done
);

    localparam int NB_MAX = (W + 7) / 8;
    localparam int PW     = 8 * NB_MAX;
    localparam int IDX_W  = (NB_MAX > 1) ? $clog2(NB_MAX) : 1;

    enum logic [1:0] {IDLE, SEND, WAIT_TX} state, next_state;

    logic [PW-1:0]    word_r, word_next;
    logic [NB_W-1:0]  nb_r, nb_next;
    logic [IDX_W-1:0] idx;
    logic             idx_rst, idx_adv, last_byte;

    assign idx_rst   = rst || (state == IDLE);
    assign last_byte = (NB_W'(idx) == (nb_r - 1'b1));

    contador_en #(.N(IDX_W), .MAX(NB_MAX - 1)) u_idx_cnt (
        .clk(clk), .rst(idx_rst), .enable(idx_adv), .counter(idx), .tick_out()
    );

    always_comb begin
        next_state = state;
        word_next  = word_r;
        nb_next    = nb_r;
        idx_adv    = 1'b0;
        done       = 1'b0;
        if (rst) begin
            next_state = IDLE;
            word_next  = '0;
            nb_next    = '0;
        end else begin
            case (state)
                IDLE: if (start) begin
                    word_next  = PW'(word);
                    nb_next    = n_bytes;
                    next_state = SEND;
                end
                SEND:    next_state = WAIT_TX;
                WAIT_TX: if (tx_done) begin
                    if (last_byte) begin
                        done       = 1'b1;
                        next_state = IDLE;
                    end else begin
                        idx_adv    = 1'b1;
                        next_state = SEND;
                    end
                end
                default: next_state = IDLE;
            endcase
        end
    end

    assign tx_start = (state == SEND);
    assign tx_data  = word_r[8*idx +: 8];

    always_ff @(posedge clk) begin
        state  <= next_state;
        word_r <= word_next;
        nb_r   <= nb_next;
    end

endmodule
