
`timescale 1ns/1ps

module traffic_tb;

    reg clk;
    reg rst_n;

    wire [1:0] ns_light;
    wire [1:0] ew_light;
    wire [1:0] state;
    wire slow_clk;

    integer errors;

    localparam RED = 2'b00;
    localparam YELLOW = 2'b01;
    localparam GREEN = 2'b10;

    traffic_top #(
        .DIVISOR(2),
        .GREEN_TIME(10),
        .YELLOW_TIME(2)
    ) DUT (
        .clk(clk),
        .rst_n(rst_n),
        .ns_light(ns_light),
        .ew_light(ew_light),
        .state(state),
        .slow_clk(slow_clk)
    );

    always #5 clk = ~clk;

    task check_signal;
        input [1:0] expected_ns;
        input [1:0] expected_ew;
        begin
            if (ns_light !== expected_ns ||
                ew_light !== expected_ew) begin
                $display("FAIL: NS=%b EW=%b",
                         ns_light, ew_light);
                errors = errors + 1;
            end
            else begin
                $display("PASS: State=%0d NS=%b EW=%b",
                         state, ns_light, ew_light);
            end
        end
    endtask

    initial begin
        clk = 0;
        rst_n = 0;
        errors = 0;

        $dumpfile("week8.vcd");
        $dumpvars(0, traffic_tb);

        #20;
        rst_n = 1;

        #1;
        check_signal(GREEN, RED);

        repeat (10) @(posedge slow_clk);
        #1;
        check_signal(YELLOW, RED);

        repeat (2) @(posedge slow_clk);
        #1;
        check_signal(RED, GREEN);

        repeat (10) @(posedge slow_clk);
        #1;
        check_signal(RED, YELLOW);

        repeat (2) @(posedge slow_clk);
        #1;
        check_signal(GREEN, RED);

        repeat (10) @(posedge slow_clk);
        #1;
        check_signal(YELLOW, RED);

        if (errors == 0)
            $display("ALL TRAFFIC LIGHT TESTS PASSED!");
        else
            $display("TESTS FAILED: %0d errors", errors);

        #20;
        $finish;
    end

endmodule
