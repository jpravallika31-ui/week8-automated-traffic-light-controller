
`timescale 1ns/1ps

// Clock Divider
module clock_divider #(
    parameter DIVISOR = 2
)(
    input wire clk,
    input wire rst_n,
    output reg slow_clk
);

    integer count;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= 0;
            slow_clk <= 0;
        end
        else if (count == (DIVISOR/2)-1) begin
            count <= 0;
            slow_clk <= ~slow_clk;
        end
        else begin
            count <= count + 1;
        end
    end

endmodule


// Traffic Light FSM Controller
module fsm_controller #(
    parameter GREEN_TIME = 10,
    parameter YELLOW_TIME = 2
)(
    input wire clk,
    input wire rst_n,
    output reg [1:0] ns_light,
    output reg [1:0] ew_light,
    output reg [1:0] state
);

    localparam RED    = 2'b00;
    localparam YELLOW = 2'b01;
    localparam GREEN  = 2'b10;

    localparam NS_GREEN  = 2'd0;
    localparam NS_YELLOW = 2'd1;
    localparam EW_GREEN  = 2'd2;
    localparam EW_YELLOW = 2'd3;

    integer timer;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= NS_GREEN;
            timer <= 0;
        end
        else begin
            case (state)

                NS_GREEN: begin
                    if (timer == GREEN_TIME-1) begin
                        timer <= 0;
                        state <= NS_YELLOW;
                    end
                    else
                        timer <= timer + 1;
                end

                NS_YELLOW: begin
                    if (timer == YELLOW_TIME-1) begin
                        timer <= 0;
                        state <= EW_GREEN;
                    end
                    else
                        timer <= timer + 1;
                end

                EW_GREEN: begin
                    if (timer == GREEN_TIME-1) begin
                        timer <= 0;
                        state <= EW_YELLOW;
                    end
                    else
                        timer <= timer + 1;
                end

                EW_YELLOW: begin
                    if (timer == YELLOW_TIME-1) begin
                        timer <= 0;
                        state <= NS_GREEN;
                    end
                    else
                        timer <= timer + 1;
                end

                default: begin
                    state <= NS_GREEN;
                    timer <= 0;
                end

            endcase
        end
    end

    // Traffic light output decoding
    always @(*) begin
        ns_light = RED;
        ew_light = RED;

        case (state)
            NS_GREEN: begin
                ns_light = GREEN;
                ew_light = RED;
            end

            NS_YELLOW: begin
                ns_light = YELLOW;
                ew_light = RED;
            end

            EW_GREEN: begin
                ns_light = RED;
                ew_light = GREEN;
            end

            EW_YELLOW: begin
                ns_light = RED;
                ew_light = YELLOW;
            end
        endcase
    end

endmodule


// Top-Level Module
module traffic_top #(
    parameter DIVISOR = 2,
    parameter GREEN_TIME = 10,
    parameter YELLOW_TIME = 2
)(
    input wire clk,
    input wire rst_n,
    output wire [1:0] ns_light,
    output wire [1:0] ew_light,
    output wire [1:0] state,
    output wire slow_clk
);

    clock_divider #(
        .DIVISOR(DIVISOR)
    ) CLK_DIV (
        .clk(clk),
        .rst_n(rst_n),
        .slow_clk(slow_clk)
    );

    fsm_controller #(
        .GREEN_TIME(GREEN_TIME),
        .YELLOW_TIME(YELLOW_TIME)
    ) FSM (
        .clk(slow_clk),
        .rst_n(rst_n),
        .ns_light(ns_light),
        .ew_light(ew_light),
        .state(state)
    );

endmodule
