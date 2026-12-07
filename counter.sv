module counter #(
    parameter int WIDTH = 4,
    parameter int MOD   = 10
)(
    input  logic             clk,
    input  logic             rst,
    input  logic             en,
    input  logic             load,
    input  logic             up,
    input  logic [WIDTH-1:0] d,
    output logic [WIDTH-1:0] q,
    output logic             tc
);

    always_ff @(posedge clk) begin
        if (rst)
            q <= '0;
        else if (load)
            q <= (d < MOD) ? d : '0;
        else if (en) begin
            if (up)
                q <= (q == MOD-1) ? '0 : q + 1'b1;
            else
                q <= (q == 0) ? WIDTH'(MOD-1) : q - 1'b1;
        end
    end

    always_comb begin
        tc = en && ((up && q == MOD-1) || (!up && q == 0));
    end

endmodule
