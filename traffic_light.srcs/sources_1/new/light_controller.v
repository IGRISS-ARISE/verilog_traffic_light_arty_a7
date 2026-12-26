
`timescale 1ns / 1ps

module light_controller (
    input  wire       clk,
    input  wire       reset_n,
    output reg  [2:0] y1,
    output reg  [2:0] y2
);

    // State encoding
    localparam [2:0]
        A = 3'b000,
        B = 3'b001,
        C = 3'b010,
        D = 3'b011,
        E = 3'b100,
        F = 3'b101;

    // LED encoding
    localparam [2:0]
        GREEN  = 3'b001,
        YELLOW = 3'b010,
        RED    = 3'b100;

    reg [2:0] state;
    reg [2:0] next_state;

    wire tick_1sec;
    wire [5:0] elapsed;
    wire time_done;

    // One-second enable pulse
    clk_division u_clk_division (
        .clk      (clk),
        .reset_n  (reset_n),
        .tick_1sec(tick_1sec)
    );

    // Shared state timer
    timing u_timing (
        .clk      (clk),
        .reset_n  (reset_n),
        .tick_1sec(tick_1sec),
        .state    (state),
        .elapsed  (elapsed),
        .time_done(time_done)
    );

    // State register
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            state <= A;
        else
            state <= next_state;
    end

    // Next-state logic
    always @(*) begin
        next_state = state;

        if (time_done) begin
            case (state)
                A:       next_state = B;
                B:       next_state = C;
                C:       next_state = D;
                D:       next_state = E;
                E:       next_state = F;
                F:       next_state = A;
                default: next_state = A;
            endcase
        end
    end

    // Traffic-light output decoding
    always @(*) begin
        y1 = RED;
        y2 = RED;

        case (state)
            A: begin
                y1 = GREEN;
                y2 = RED;
            end

            B: begin
                y1 = YELLOW;
                y2 = RED;
            end

            C: begin
                y1 = RED;
                y2 = RED;
            end

            D: begin
                y1 = RED;
                y2 = GREEN;
            end

            E: begin
                y1 = RED;
                y2 = YELLOW;
            end

            F: begin
                y1 = RED;
                y2 = RED;
            end

            default: begin
                y1 = RED;
                y2 = RED;
            end
        endcase
    end

endmodule
