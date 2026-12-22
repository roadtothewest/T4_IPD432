`timescale 1ns / 1ps
// Testbench autoverificable del coprocesador completo, visto desde el PC: todo pasa por la UART
// (8N1, BIT ciclos por bit) con el mismo protocolo que usa Matlab. El core es el Verilog de HLS.
//   Por par de vectores: write A/B, readVec A/B, eucDist, dotProd.
//   Ademas: comandos no soportados se descartan, trama WRITE cortada (timeout), latencia del core
//   (ap_start a ap_done), digitos del display y sin bytes extra.
// Termina con RESULT: PASS o RESULT: FAIL.
module tb_coprocessor;
    import coproc_pkg::*;

    localparam int NUM_RANDOM = 3;
    localparam int BIT        = 16;         // ciclos de reloj por bit UART
    localparam int CLK_HZ     = 1_000_000;  // solo importan los ciclos: BAUD = CLK_HZ / BIT
    localparam int NB_IN      = n_bytes(W);

    logic         clk = 1'b0, rst = 1'b1, rx = 1'b1, tx, led;
    logic [7:0]   an, ca;
    logic [W-1:0] va [0:N-1], vb [0:N-1];
    logic [7:0]   rxq [$];
    int           errors = 0, checks = 0;

    coprocessor #(.CLK_FREQ_HZ(CLK_HZ), .BAUD_RATE(CLK_HZ / BIT), .TIMEOUT_MS(2)) dut (
        .clk(clk), .rst(rst), .rx(rx), .tx(tx), .an(an), .ca(ca), .led(led)
    );

    always #5 clk = ~clk;

    task automatic check(input string what, input longint got, input longint exp);
        checks++;
        if (got !== exp) begin
            errors++;
            if (errors <= 20) $display("[%0t] ERROR %s: esperado=%0d recibido=%0d", $time, what, exp, got);
        end
    endtask

    // ---------------- Latencia del core: ciclos entre ap_start y ap_done ----------------
    int lat_cnt = 0, lat_euc = 0, lat_dot = 0;
    always @(posedge clk) begin
        if (dut._CORE_IF.ap_start) begin
            if (dut._CORE_IF.ap_done) begin
                if (dut._CORE_IF.op_r == OP_EUC) lat_euc = lat_cnt;
                if (dut._CORE_IF.op_r == OP_DOT) lat_dot = lat_cnt;
                lat_cnt = 0;
            end else lat_cnt++;
        end
    end

    // ---------------- PC: UART ----------------
    task automatic send_byte(input logic [7:0] b);
        rx = 1'b0;
        repeat (BIT) @(posedge clk);
        for (int i = 0; i < 8; i++) begin
            rx = b[i];
            repeat (BIT) @(posedge clk);
        end
        rx = 1'b1;
        repeat (BIT) @(posedge clk);
    endtask

    initial begin : host_rx
        logic [7:0] b;
        forever begin
            @(negedge tx);
            repeat (BIT/2) @(posedge clk);
            if (tx === 1'b0) begin
                for (int i = 0; i < 8; i++) begin
                    repeat (BIT) @(posedge clk);
                    b[i] = tx;
                end
                repeat (BIT) @(posedge clk);
                check("bit de stop", tx, 1);
                rxq.push_back(b);
            end
        end
    end

    task automatic recv_word(input int nb, output longint w);
        logic [63:0] acc = '0;
        logic [7:0]  b;
        for (int k = 0; k < nb; k++) begin
            int t = 0;
            while (rxq.size() == 0) begin
                @(posedge clk);
                if (++t > 40*BIT) begin
                    check("timeout esperando byte del device", 1, 0);
                    return;
                end
            end
            b = rxq.pop_front();
            acc[8*k +: 8] = b;
        end
        w = acc;
    endtask

    // ---------------- PC: comandos ----------------
    task automatic cmd(input logic [3:0] op, input logic sel = 1'b0);
        send_byte({op, 3'b000, sel});
    endtask

    task automatic write_vec(input logic sel);
        cmd(OP_WRITE, sel);
        for (int i = 0; i < N; i++)
            for (int k = 0; k < NB_IN; k++)
                send_byte(8'((sel ? vb[i] : va[i]) >> (8*k)));
    endtask

    task automatic read_vec(input logic sel);
        longint w;
        cmd(OP_READ, sel);
        for (int i = 0; i < N; i++) begin
            recv_word(NB_IN, w);
            check($sformatf("readVec %s[%0d]", sel ? "B" : "A", i), w, sel ? vb[i] : va[i]);
        end
    endtask

    // eucDist: r correcto si r^2 - r < s <= r^2 + r (sqrt(s) al entero mas cercano)
    task automatic operar;
        longint w, s = 0, p = 0;
        for (int i = 0; i < N; i++) begin
            s += (longint'(va[i]) - longint'(vb[i])) * (longint'(va[i]) - longint'(vb[i]));
            p += longint'(va[i]) * longint'(vb[i]);
        end
        cmd(OP_EUC); recv_word(n_bytes(EUC_W), w);
        check($sformatf("eucDist = %0d, suma = %0d", w, s), (s == 0) ? (w == 0) : (w*w - w < s && s <= w*w + w), 1);
        check_display(w);
        cmd(OP_DOT); recv_word(n_bytes(DOT_W), w);
        check("dotProd", w, p);
        check_display(w);
    endtask

    // Display: los 10 digitos decimales (BCD) deben ser los del ultimo resultado
    task automatic check_display(input longint v);
        longint d = v;
        repeat (100) @(posedge clk);
        for (int i = 0; i < 10; i++) begin
            check($sformatf("display, digito %0d de %0d", i, v), dut._DISPLAY.bcd[4*i +: 4], d % 10);
            d = d / 10;
        end
    endtask

    task automatic idle_check(input string what);
        repeat (12*BIT) @(posedge clk);
        check({what, ": bytes extra"}, rxq.size(), 0);
        check({what, ": LED"}, led, 0);
        rxq.delete();
    endtask

    task automatic test_pair;
        write_vec(1'b0); write_vec(1'b1);
        read_vec(1'b0);  read_vec(1'b1);
        operar();
        idle_check("par");
    endtask

    initial begin
        repeat (4) @(posedge clk);
        rst = 1'b0;
        repeat (4) @(posedge clk);

        // Comandos no soportados: se descartan sin responder
        send_byte(8'h00); send_byte(8'h30); send_byte(8'h50); send_byte(8'hF0);
        idle_check("comandos descartados");

        // Casos extremos
        for (int i = 0; i < N; i++) begin va[i] = '1; vb[i] = '0; end  test_pair();   // distancia maxima
        for (int i = 0; i < N; i++) begin va[i] = '1; vb[i] = '1; end  test_pair();   // producto maximo
        for (int i = 0; i < N; i++) begin va[i] = W'(i); vb[i] = W'(N-1-i); end test_pair();

        for (int r = 0; r < NUM_RANDOM; r++) begin
            for (int i = 0; i < N; i++) begin va[i] = W'($urandom); vb[i] = W'($urandom); end
            test_pair();
        end

        // Trama WRITE cortada: 100 palabras completas, 1 byte suelto y silencio > TIMEOUT_MS.
        // Las palabras completas quedan escritas en A[0..99]; el byte suelto se descarta.
        cmd(OP_WRITE, 1'b0);
        for (int i = 0; i < 100; i++) begin
            va[i] = W'($urandom);
            for (int b = 0; b < NB_IN; b++) send_byte(8'(va[i] >> (8*b)));
        end
        send_byte(8'hA5);
        repeat (3 * CLK_HZ / 1000) @(posedge clk);
        check("trama cortada: LED", led, 0);
        read_vec(1'b0);
        operar();
        idle_check("trama cortada");

        $display("Latencia del core (ap_start a ap_done): eucDist %0d ciclos, dotProd %0d ciclos", lat_euc, lat_dot);
        $display("Checks: %0d   Errores: %0d", checks, errors);
        if (errors == 0) $display("RESULT: PASS");
        else             $display("RESULT: FAIL");
        $finish;
    end

endmodule
