module top (
    input  logic       CLK100MHZ,
    input  logic [3:0] sw,
    input  logic [3:0] btn,
    output logic [3:0] led,
    // We will just ignore these
    output logic       led0_r, led0_g, led0_b,
    output logic       led1_r, led1_g, led1_b,
    output logic       led2_r, led2_g, led2_b,
    output logic       led3_r, led3_g, led3_b
);
    localparam int CLOCK_CYCLE_PER_SEC = 100_000_000; // 100 MHz
    localparam int LED_MAX = 16;
    logic [$clog2(CLOCK_CYCLE_PER_SEC)-1:0] clock_cycle = '0;
    logic [$clog2(LED_MAX)-1:0] led_counter = '0;

    assign {led0_r, led0_g, led0_b, led1_r, led1_g, led1_b, led2_r, led2_g, led2_b, led3_r, led3_g, led3_b} = '0;

    always_ff @(posedge CLK100MHZ) begin
        if (btn[3]) begin
            // Btn 3 always resets, even if paused.
            clock_cycle <= 0;
            led_counter <= 0;
        end else if (sw[0]) begin
            // Switch 0 pauses the increment. Do nothing here.
        end else if (clock_cycle == CLOCK_CYCLE_PER_SEC - 1) begin
            clock_cycle <= 0;
            if (led_counter == LED_MAX - 1) begin
                led_counter <= 0;
            end else begin
                led_counter <= led_counter + 1;
            end
        end else begin
            clock_cycle <= clock_cycle + 1;
        end
    end

    assign led = led_counter;
endmodule