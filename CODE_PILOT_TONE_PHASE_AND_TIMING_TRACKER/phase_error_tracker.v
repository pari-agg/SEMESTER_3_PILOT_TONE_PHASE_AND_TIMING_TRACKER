`timescale 1ns / 1ps

module phase_error_tracker #(
    parameter COUNTER_WIDTH = 32,
    parameter ERROR_WIDTH = 17,
    parameter PILOT_PERIOD = 16,
    parameter LOCK_COUNT = 3
)(
    input  wire clk,
    input  wire rst,
    input  wire pilot_detected,
    input  wire [COUNTER_WIDTH-1:0] pilot_timestamp,

    output reg signed [ERROR_WIDTH-1:0] timing_error,
    output reg measurement_valid,
    output reg locked,
    output reg [COUNTER_WIDTH-1:0] previous_timestamp
);

    reg have_previous;
    reg [$clog2(LOCK_COUNT+1)-1:0] good_count;
    reg signed [COUNTER_WIDTH:0] interval_signed;
    reg signed [COUNTER_WIDTH:0] error_signed;

    always @(posedge clk) begin
        if (rst) begin
            timing_error       <= 0;
            measurement_valid  <= 0;
            locked             <= 0;
            previous_timestamp <= 0;
            have_previous      <= 0;
            good_count         <= 0;
            interval_signed    <= 0;
            error_signed       <= 0;
        end else begin
            measurement_valid <= 0;

            if (pilot_detected) begin
                if (!have_previous) begin
                    previous_timestamp <= pilot_timestamp;
                    have_previous <= 1'b1;
                end else begin
                    interval_signed =
                        $signed({1'b0, pilot_timestamp}) -
                        $signed({1'b0, previous_timestamp});

                    error_signed = interval_signed - PILOT_PERIOD;

                    timing_error <= error_signed[ERROR_WIDTH-1:0];
                    measurement_valid <= 1'b1;
                    previous_timestamp <= pilot_timestamp;

                    if (error_signed == 0) begin
                        if (good_count < LOCK_COUNT)
                            good_count <= good_count + 1'b1;

                        if (good_count >= LOCK_COUNT-1)
                            locked <= 1'b1;
                    end else begin
                        good_count <= 0;
                        locked <= 1'b0;
                    end
                end
            end
        end
    end

endmodule
