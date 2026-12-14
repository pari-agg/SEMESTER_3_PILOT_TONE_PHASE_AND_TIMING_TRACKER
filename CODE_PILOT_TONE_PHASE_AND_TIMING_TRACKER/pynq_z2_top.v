`timescale 1ns / 1ps

module pynq_z2_top (
    input wire clk_125mhz,
    input wire btn0,
    input wire [1:0] sw,
    output wire [3:0] led
);

    reg [20:0] divider = 0;
    reg [31:0] sample_index = 0;
    reg [15:0] gen_data = 0;
    reg gen_valid = 0;
    reg sequence_done = 0;

    reg pilot_seen = 0;
    reg error_seen = 0;
    reg reacquired_seen = 0;

    wire [15:0] data_out;
    wire data_out_valid;
    wire pilot_detected;
    wire signed [16:0] timing_error;
    wire measurement_valid;
    wire locked;

    // Generate one sample every 10 ms at 125 MHz.
    always @(posedge clk_125mhz) begin
        if (btn0) begin
            divider <= 0;
            sample_index <= 0;
            gen_data <= 0;
            gen_valid <= 0;
            sequence_done <= 0;
        end else begin
            gen_valid <= 0;

            if (!sequence_done) begin
                if (divider == 21'd1249999) begin
                    divider <= 0;

                    if (
                        sample_index == 0   ||
                        sample_index == 16  ||
                        sample_index == 32  ||
                        sample_index == 48  ||
                        sample_index == 65  ||
                        sample_index == 81  ||
                        sample_index == 97  ||
                        sample_index == 113
                    )
                        gen_data <= 16'hA55A;
                    else
                        gen_data <= sample_index[15:0];

                    gen_valid <= 1'b1;

                    if (sample_index == 113)
                        sequence_done <= 1'b1;

                    sample_index <= sample_index + 1'b1;
                end else begin
                    divider <= divider + 1'b1;
                end
            end
        end
    end

    pilot_tracker tracker (
        .clk(clk_125mhz),
        .rst(btn0),
        .data_in(gen_data),
        .data_valid(gen_valid),
        .delay_select(sw),
        .data_out(data_out),
        .data_out_valid(data_out_valid),
        .pilot_detected(pilot_detected),
        .timing_error(timing_error),
        .measurement_valid(measurement_valid),
        .locked(locked)
    );

    always @(posedge clk_125mhz) begin
        if (btn0) begin
            pilot_seen <= 0;
            error_seen <= 0;
            reacquired_seen <= 0;
        end else begin
            if (pilot_detected)
                pilot_seen <= 1'b1;

            if (measurement_valid && (timing_error != 0))
                error_seen <= 1'b1;

            if (error_seen && locked)
                reacquired_seen <= 1'b1;
        end
    end

    assign led[0] = pilot_seen;
    assign led[1] = locked;
    assign led[2] = error_seen;
    assign led[3] = reacquired_seen;

endmodule
