
`timescale 1ns / 1ps

module timing (
    input  wire       clk,
    input  wire       reset_n,
    input  wire       tick_1sec,
    input  wire [2:0] state,

    output reg  [5:0] elapsed,
    output reg        time_done
);

    // FSM state encoding
    localparam [2:0]
        A = 3'b000,
        B = 3'b001,
        C = 3'b010,
        D = 3'b011,
        E = 3'b100,
        F = 3'b101;

    reg [2:0] previous_state;
    reg [5:0] duration;

    // Select duration based on the current FSM state
    always @(*) begin
        case (state)
            A:       duration = 6'd45;
            B:       duration = 6'd5;
            C:       duration = 6'd2;
            D:       duration = 6'd15;
            E:       duration = 6'd3;
            F:       duration = 6'd2;
            default: duration = 6'd45;
        endcase
    end

    // Shared timer
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            elapsed        <= 6'd0;
            time_done      <= 1'b0;
            previous_state <= A;
        end
        else begin
            // Default: one-cycle completion pulse
            time_done <= 1'b0;

            // Restart timer when the FSM enters a new state
            if (state != previous_state) begin
                elapsed        <= 6'd0;
                previous_state <= state;
            end
            else if (tick_1sec) begin
                // Finish when the required number of seconds elapses
                if (elapsed == duration - 1'b1) begin
                    elapsed   <= 6'd0;
                    time_done <= 1'b1;
                end
                else begin
                    elapsed <= elapsed + 1'b1;
                end
            end
        end
    end

endmodule
