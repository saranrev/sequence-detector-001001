`timescale 1ns / 1ps
module tb_seq_detector;

    reg  clk = 0, rst = 1, din = 0;
    wire dout;

    seq_detector dut (clk, rst, din, dout);

    always #5 clk = ~clk;

    task send(input b);
        begin
            @(negedge clk);
            din = b;
        end
    endtask

    always @(posedge clk)
        if (!rst) $display("din=%b  dout=%b  %s", din, dout, dout ? "<-- 001001 found" : "");

    initial begin
        repeat (2) @(negedge clk);
        rst = 0;

        send(0); send(0); send(1); send(0); send(0); send(1);
        send(0); send(0); send(1);

        send(1); send(0); send(1);

        send(0); send(0); send(1); send(0); send(0); send(0);
        send(1); send(0); send(0); send(1);

        repeat (2) @(negedge clk);
        $finish;
    end

endmodule
