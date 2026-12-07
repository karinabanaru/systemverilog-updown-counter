`timescale 1ns/1ps

module tb_counter;

    localparam int WIDTH = 4;
    localparam int MOD   = 10;

    logic             clk = 0;
    logic             rst, en, load, up;
    logic [WIDTH-1:0] d;
    logic [WIDTH-1:0] q;
    logic             tc;

    int errors = 0;
    int ref_q  = 0;

    counter #(.WIDTH(WIDTH), .MOD(MOD)) dut (.*);

    always #5 clk = ~clk;

    always_ff @(posedge clk) begin
        if (rst)
            ref_q <= 0;
        else if (load)
            ref_q <= (d < MOD) ? d : 0;
        else if (en)
            ref_q <= up ? (ref_q + 1) % MOD
                        : (ref_q == 0 ? MOD - 1 : ref_q - 1);
    end

    always @(negedge clk) begin
        if (q !== ref_q[WIDTH-1:0]) begin
            $display("ERROR @%0t: q=%0d expected=%0d", $time, q, ref_q);
            errors++;
        end
    end

    task automatic step(int n = 1);
        repeat (n) @(negedge clk);
    endtask

    initial begin
        $dumpfile("counter.vcd");
        $dumpvars(0, tb_counter);

        rst = 1; en = 0; load = 0; up = 1; d = '0;
        step(2);
        rst = 0;

        en = 1; up = 1;
        step(12);

        en = 0;
        step(3);

        en = 1; up = 0;
        step(12);

        load = 1; d = 7;
        step();
        load = 0;
        step(4);

        load = 1; d = 12;
        step();
        load = 0;

        repeat (500) begin
            step();
            rst  = ($urandom_range(0, 19) == 0);
            load = ($urandom_range(0, 9)  == 0);
            en   = $urandom_range(0, 1);
            up   = $urandom_range(0, 1);
            d    = $urandom_range(0, 2**WIDTH - 1);
        end
        step(2);

        if (errors == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED: %0d errors", errors);
        $finish;
    end

endmodule
