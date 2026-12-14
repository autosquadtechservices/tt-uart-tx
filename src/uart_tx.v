// uart_tx.v - same UART transmitter as rtl/uart_tx.sv, written in plain Verilog
// for the chip (Tiny Tapeout) flow. 8 data bits, no parity, 1 stop bit.

`default_nettype none

module uart_tx #(
    parameter CLKS_PER_BIT = 87
) (
    input  wire       clk,
    input  wire       rst,       // active-high reset
    input  wire       start,     // start sending data_in
    input  wire [7:0] data_in,   // byte to send
    output reg        tx,        // serial output (idle = 1)
    output reg        busy       // 1 while sending
);

    localparam IDLE      = 2'd0;
    localparam START_BIT = 2'd1;
    localparam DATA_BITS = 2'd2;
    localparam STOP_BIT  = 2'd3;

    reg [1:0]  state;
    reg [15:0] clk_count;
    reg [2:0]  bit_index;
    reg [7:0]  shift_reg;

    wire bit_done = (clk_count == CLKS_PER_BIT - 1);

    always @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;
            tx        <= 1'b1;
            busy      <= 1'b0;
            clk_count <= 16'd0;
            bit_index <= 3'd0;
            shift_reg <= 8'd0;
        end else begin
            case (state)
                IDLE: begin
                    tx        <= 1'b1;
                    busy      <= 1'b0;
                    clk_count <= 16'd0;
                    bit_index <= 3'd0;
                    if (start) begin
                        shift_reg <= data_in;
                        busy      <= 1'b1;
                        state     <= START_BIT;
                    end
                end

                START_BIT: begin
                    tx <= 1'b0;
                    if (bit_done) begin
                        clk_count <= 16'd0;
                        state     <= DATA_BITS;
                    end else begin
                        clk_count <= clk_count + 16'd1;
                    end
                end

                DATA_BITS: begin
                    tx <= shift_reg[bit_index];
                    if (bit_done) begin
                        clk_count <= 16'd0;
                        if (bit_index == 3'd7)
                            state <= STOP_BIT;
                        else
                            bit_index <= bit_index + 3'd1;
                    end else begin
                        clk_count <= clk_count + 16'd1;
                    end
                end

                STOP_BIT: begin
                    tx <= 1'b1;
                    if (bit_done) begin
                        clk_count <= 16'd0;
                        state     <= IDLE;
                    end else begin
                        clk_count <= clk_count + 16'd1;
                    end
                end
            endcase
        end
    end

endmodule
