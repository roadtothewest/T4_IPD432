`timescale 1ns / 1ps
// Command Decoder: interpreta los bytes recibidos por UART (byte de comando = {opcode, 3'b000, sel}).
//   WRITE: N palabras de W bits (LSB primero); por cada una, we de 1 ciclo con su direccion.
//   READ, EUC, DOT: op_start de 1 ciclo y espera op_done (fin del envio).
// Opcodes desconocidos se descartan. Trama WRITE cortada: vuelve a IDLE tras TIMEOUT_MS sin bytes.
// Basado en el de la Tarea 2. Cada palabra recibida es ahora una llamada al core (we, waddr, wdata).
module cmd_decoder
    import coproc_pkg::*;
#(
    parameter int CLK_FREQ_HZ = 100_000_000,
    parameter int TIMEOUT_MS  = 10
)(
    input  logic            clk, rst,
    input  logic [7:0]      rx_data,
    input  logic            rx_valid,
    output logic            we,
    output logic [LOGN-1:0] waddr,
    output logic [W-1:0]    wdata,
    output logic            op_start,
    output opcode_t         op_code,
    output logic            op_sel,
    input  logic            op_done,
    output logic            busy, cmd_done
);

    enum logic [1:0] {S_IDLE, S_PAYLOAD, S_EXEC, S_WAIT_DONE} state, state_next;

    opcode_t code_r, code_next, rx_op;
    logic    sel_r, sel_next;
    logic    is_exec, in_frame, word_valid, last_word, cnt_rst, to_rst, timeout;

    assign rx_op    = opcode_t'(rx_data[7:4]);
    assign is_exec  = (rx_op == OP_READ) || (rx_op == OP_EUC) || (rx_op == OP_DOT);
    assign in_frame = (state == S_PAYLOAD);
    assign cnt_rst  = rst || !in_frame;
    assign to_rst   = rst || rx_valid || !in_frame;

    byte2word #(.W(W)) u_byte2word (
        .clk(clk), .rst(rst), .clear(!in_frame), .byte_in(rx_data),
        .byte_valid(in_frame && rx_valid), .word(wdata), .word_valid(word_valid)
    );

    // Palabras recibidas 0..N-1 = direccion de escritura; tick_out marca la ultima
    contador_en #(.N(LOGN), .MAX(N - 1)) u_word_cnt (
        .clk(clk), .rst(cnt_rst), .enable(word_valid), .counter(waddr), .tick_out(last_word)
    );

    timeout_timer #(.CLK_FREQ_HZ(CLK_FREQ_HZ), .TIMEOUT_MS(TIMEOUT_MS)) u_timeout (
        .clk(clk), .rst(to_rst), .enable(in_frame), .timeout(timeout)
    );

    always_comb begin
        state_next = state;
        code_next  = code_r;
        sel_next   = sel_r;
        if (rst) begin
            state_next = S_IDLE;
            code_next  = OP_NOP;
            sel_next   = 1'b0;
        end else begin
            case (state)
                S_IDLE: if (rx_valid && (rx_op == OP_WRITE || is_exec)) begin
                    code_next  = rx_op;
                    sel_next   = rx_data[0];
                    state_next = (rx_op == OP_WRITE) ? S_PAYLOAD : S_EXEC;
                end
                S_PAYLOAD:   if (last_word || timeout) state_next = S_IDLE;
                S_EXEC:      state_next = S_WAIT_DONE;
                S_WAIT_DONE: if (op_done) state_next = S_IDLE;
                default:     state_next = S_IDLE;
            endcase
        end
    end

    always_ff @(posedge clk) begin
        state  <= state_next;
        code_r <= code_next;
        sel_r  <= sel_next;
    end

    assign we       = word_valid;
    assign op_start = (state == S_EXEC);
    assign op_code  = code_r;
    assign op_sel   = sel_r;
    assign busy     = (state != S_IDLE);
    assign cmd_done = (in_frame && (last_word || timeout)) || ((state == S_WAIT_DONE) && op_done);

endmodule
