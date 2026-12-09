module seq_detector (
    input  clk,
    input  rst,
    input  din,
    output dout
);

    parameter S0 = 0, S1 = 1, S2 = 2, S3 = 3, S4 = 4, S5 = 5, S6 = 6;

    reg [2:0] state;

    always @(posedge clk) begin
        if (rst)
            state <= S0;
        else begin
            case (state)
                S0: state <= din ? S0 : S1;
                S1: state <= din ? S0 : S2;
                S2: state <= din ? S3 : S2;
                S3: state <= din ? S0 : S4;
                S4: state <= din ? S0 : S5;
                S5: state <= din ? S6 : S2;
                S6: state <= din ? S0 : S4;
                default: state <= S0;
            endcase
        end
    end

    assign dout = (state == S5) && din;

endmodule
