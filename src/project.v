/*
 * Tiny Tapeout chip top: UART transmitter
 *
 * Pins:
 *   ui_in[7:0]  = byte to send
 *   uio_in[0]   = start (pulse high for one clock to send ui_in)
 *   uo_out[0]   = tx (UART serial output, idle high)
 *   uo_out[1]   = busy (high while sending)
 *
 * Clock: 10 MHz -> 10_000_000 / 115200 = 87 clocks per bit
 */

`default_nettype none

module tt_um_uart_tx (
    input  wire [7:0] ui_in,    // dedicated inputs
    output wire [7:0] uo_out,   // dedicated outputs
    input  wire [7:0] uio_in,   // bidirectional pins: input path
    output wire [7:0] uio_out,  // bidirectional pins: output path
    output wire [7:0] uio_oe,   // bidirectional pins: 1 = output
    input  wire       ena,      // always 1 when the design is powered
    input  wire       clk,      // clock
    input  wire       rst_n     // reset, active low
);

    wire tx;
    wire busy;

    uart_tx #(.CLKS_PER_BIT(87)) u_uart_tx (
        .clk     (clk),
        .rst     (~rst_n),
        .start   (uio_in[0]),
        .data_in (ui_in),
        .tx      (tx),
        .busy    (busy)
    );

    assign uo_out  = {6'b0, busy, tx};
    assign uio_out = 8'b0;
    assign uio_oe  = 8'b0;   // all bidirectional pins used as inputs

    // tell the tools these inputs are not used
    wire _unused = &{ena, uio_in[7:1], 1'b0};

endmodule
