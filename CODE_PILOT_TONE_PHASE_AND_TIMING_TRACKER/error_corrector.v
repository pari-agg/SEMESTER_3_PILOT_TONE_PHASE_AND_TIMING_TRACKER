`timescale 1ns / 1ps

module error_corrector #(
    parameter DATA_WIDTH = 16
)(
    input wire clk,
    input wire rst,
    input wire [DATA_WIDTH-1:0] data_in,
    input wire data_valid,
    input wire [1:0] delay_select,

    output reg [DATA_WIDTH-1:0] data_out,
    output reg data_out_valid
);

    reg [DATA_WIDTH-1:0] d0, d1, d2;
    reg v0, v1, v2;

    always @(posedge clk) begin
        if (rst) begin
            d0 <= 0;
            d1 <= 0;
            d2 <= 0;

            v0 <= 0;
            v1 <= 0;
            v2 <= 0;

            data_out <= 0;
            data_out_valid <= 0;
        end else begin
            data_out_valid <= 0;

            if (data_valid) begin
                case (delay_select)
                    2'd0: begin
                        data_out <= data_in;
                        data_out_valid <= 1'b1;
                    end

                    2'd1: begin
                        data_out <= d0;
                        data_out_valid <= v0;
                    end

                    2'd2: begin
                        data_out <= d1;
                        data_out_valid <= v1;
                    end

                    2'd3: begin
                        data_out <= d2;
                        data_out_valid <= v2;
                    end
                endcase

                d2 <= d1;
                d1 <= d0;
                d0 <= data_in;

                v2 <= v1;
                v1 <= v0;
                v0 <= 1'b1;
            end
        end
    end

endmodule
