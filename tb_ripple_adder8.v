`timescale 1ns/1ps
module tb_ripple_adder8;
    reg [7:0] a, b;
    reg cin;
    wire [7:0] sum;
    wire cout;
    integer I, errors = 0;
    reg [8:0] expected;
    reg [7:0] test_case = 0;
    ripple_adder8 dut (
        .a(a), .b(b), .cin(cin), .sum(sum), .cout(cout)
    );

    task apply;
        input [7:0] x, y;
        input c;
        begin
            a = x; b = y; cin = c;
            expected = {1'b0, x} + {1'b0, y} + c;
            test_case = test_case + 1'b1;
            #10;
            if ({cout, sum} !== expected) begin
                errors = errors + 1;
                $display("FAIL a=%h b=%h cin=%b got=%h expected=%h", a, b, cin, {cout, sum}, expected);
            end
        end
    endtask

    initial begin
        $dumpfile("tb_ripple_adder8.vcd");
        $dumpvars(0, tb_ripple_adder8);
        apply(8'h00, 8'h00, 1'b0);
        apply(8'hff, 8'h01, 1'b0);
        apply(8'hff, 8'h00, 1'b1);
        apply(8'h7f, 8'h01, 1'b0);
        apply(8'h55, 8'haa, 1'b0);
        apply(8'hff, 8'hff, 1'b1);
        for (I = 0; I < 256; I = I + 1)
            apply($random, $random, $random);
        if (errors == 0) $display("PASS: all adder cases matched");
        else $display("FAIL: %0d mismatches", errors);
        $finish;
    end
endmodule