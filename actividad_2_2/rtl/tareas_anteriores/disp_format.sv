`timescale 1ns / 1ps
// Formato de los 8 digitos del display.
module disp_format (
    input  logic [39:0]     bcd,
    input  logic            on,
    input  logic            page_hi,
    output logic [7:0][3:0] glyph
);

    localparam logic [3:0] GL_BLANK = 4'hA;
    localparam logic [3:0] GL_H     = 4'hB;

    logic [9:0][3:0] d;
    logic            big;
    logic            seen;

    assign d   = bcd;
    assign big = (d[9] != 4'd0) || (d[8] != 4'd0);

    always_comb begin
        glyph = {8{GL_BLANK}};
        seen  = 1'b0;

        if (on) begin
            if (big && page_hi) begin
                glyph[7] = GL_H;
                glyph[1] = (d[9] != 4'd0) ? d[9] : GL_BLANK;
                glyph[0] = d[8];
            end else if (big) begin
                glyph = d[7:0];
            end else begin
                for (int i = 7; i >= 1; i--) begin
                    seen     = seen || (d[i] != 4'd0);
                    glyph[i] = seen ? d[i] : GL_BLANK;
                end
                glyph[0] = d[0];
            end
        end
    end

endmodule
