`timescale 1ns / 1ps

module clk_division (
    input  wire clk,
    input  wire reset_n,
    output reg  tick_1sec
);

    // 100 MHz input clock:
    // 100,000,000 cycles = 1 second
    reg [26:0] clk_count;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            clk_count <= 27'd0;
            tick_1sec <= 1'b0;
        end
        else begin
            if (clk_count == 27'd99_999_999) begin
                clk_count <= 27'd0;
                tick_1sec <= 1'b1;
            end
            else begin
                clk_count <= clk_count + 1'b1;
                tick_1sec <= 1'b0;
            end
        end
    end

endmodule
