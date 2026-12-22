`timescale 1ns / 1ps
// Conversor binario a BCD iterativo (double dabble).
module bin2bcd #(
    parameter int BIN_W = 32,
    parameter int ND    = 10
)(
    input  logic             clk,
    input  logic             rst,
    input  logic             start,
    input  logic [BIN_W-1:0] bin,
    output logic [4*ND-1:0]  bcd,
    output logic             done
);

    localparam int SR_W = 4*ND + BIN_W;
    localparam int CW   = $clog2(BIN_W);

    enum logic [1:0] {IDLE, SHIFT, FIN} state, next_state;

    logic [SR_W-1:0] sr, sr_next;
    logic [4*ND-1:0] adj;
    logic            it_rst, last_it;

    // Correccion por digito
    generate
        for (genvar i = 0; i < ND; i++) begin : g_add3
            bcd_add3 u_add3 (
                .din  (sr[BIN_W + 4*i +: 4]),
                .dout (adj[4*i +: 4])
            );
        end
    endgenerate

    assign it_rst = rst || (state != SHIFT);

    // Iteraciones 0..BIN_W-1; tick_out = ultima
    contador_en #(
        .N(CW), .MAX(BIN_W - 1)
    ) u_it_cnt (
        .clk      (clk),
        .rst      (it_rst),
        .enable   (1'b1),
        .counter  (),
        .tick_out (last_it)
    );

    always_comb begin
        next_state = state;
        sr_next    = sr;

        if (rst) begin
            next_state = IDLE;
            sr_next    = '0;
        end else begin
            case (state)
                IDLE: begin
                    if (start) begin
                        sr_next    = {{(4*ND){1'b0}}, bin};
                        next_state = SHIFT;
                    end
                end
                SHIFT: begin
                    sr_next = {adj, sr[BIN_W-1:0]} << 1;
                    if (last_it) next_state = FIN;
                end
                FIN:     next_state = IDLE;
                default: next_state = IDLE;
            endcase
        end
    end

    assign bcd  = sr[SR_W-1 -: 4*ND];
    assign done = (state == FIN);

    always_ff @(posedge clk) begin
        state <= next_state;
        sr    <= sr_next;
    end

endmodule
