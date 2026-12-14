`timescale 1ns / 1ps

module pilot_tracker #(
    parameter DATA_WIDTH = 16,
    parameter COUNTER_WIDTH = 32,
    parameter ERROR_WIDTH = 17,
    parameter PILOT_PERIOD = 16,
    parameter LOCK_COUNT = 3
)(
    input wire clk,
    input wire rst,
    input wire [DATA_WIDTH-1:0] data_in,
    input wire data_valid,
    input wire [1:0] delay_select,

    output wire [DATA_WIDTH-1:0] data_out,
    output wire data_out_valid,
    output wire pilot_detected,
    output wire signed [ERROR_WIDTH-1:0] timing_error,
    output wire measurement_valid,
    output wire locked
);

    wire [COUNTER_WIDTH-1:0] pilot_timestamp;
    wire [COUNTER_WIDTH-1:0] previous_timestamp;

    pilot_detector #(
        .DATA_WIDTH(DATA_WIDTH),
        .COUNTER_WIDTH(COUNTER_WIDTH),
        .PILOT_WORD(16'hA55A)
    ) detector (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .data_valid(data_valid),
        .pilot_detected(pilot_detected),
        .pilot_timestamp(pilot_timestamp),
        .data_out(),
        .data_out_valid()
    );

    phase_error_tracker #(
        .COUNTER_WIDTH(COUNTER_WIDTH),
        .ERROR_WIDTH(ERROR_WIDTH),
        .PILOT_PERIOD(PILOT_PERIOD),
        .LOCK_COUNT(LOCK_COUNT)
    ) tracker (
        .clk(clk),
        .rst(rst),
        .pilot_detected(pilot_detected),
        .pilot_timestamp(pilot_timestamp),
        .timing_error(timing_error),
        .measurement_valid(measurement_valid),
        .locked(locked),
        .previous_timestamp(previous_timestamp)
    );

    error_corrector #(
        .DATA_WIDTH(DATA_WIDTH)
    ) corrector (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .data_valid(data_valid),
        .delay_select(delay_select),
        .data_out(data_out),
        .data_out_valid(data_out_valid)
    );

endmodule
