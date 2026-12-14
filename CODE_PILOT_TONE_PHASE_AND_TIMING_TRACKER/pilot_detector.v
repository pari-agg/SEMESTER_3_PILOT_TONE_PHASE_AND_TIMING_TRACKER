`timescale 1ns / 1ps

module pilot_detector #(
    parameter DATA_WIDTH = 16,
    parameter COUNTER_WIDTH = 32,
    parameter [DATA_WIDTH-1:0] PILOT_WORD = 16'hA55A
)(
    input  wire clk,
    input  wire rst,
    input  wire [DATA_WIDTH-1:0] data_in,
    input  wire data_valid,

    output reg pilot_detected,
    output reg [COUNTER_WIDTH-1:0] pilot_timestamp,
    output reg [DATA_WIDTH-1:0] data_out,
    output reg data_out_valid
);

    reg [COUNTER_WIDTH-1:0] sample_count;

    always @(posedge clk) begin
        if (rst) begin
            sample_count    <= 0;
            pilot_detected  <= 0;
            pilot_timestamp <= 0;
            data_out        <= 0;
            data_out_valid  <= 0;
        end else begin
            pilot_detected <= 0;
            data_out_valid <= 0;

            if (data_valid) begin
                data_out       <= data_in;
                data_out_valid <= 1'b1;

                if (data_in == PILOT_WORD) begin
                    pilot_detected  <= 1'b1;
                    pilot_timestamp <= sample_count;
                end

                sample_count <= sample_count + 1'b1;
            end
        end
    end

endmodule
