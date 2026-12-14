<!---
This file is used to generate your project datasheet.
-->

## How it works

A UART transmitter (8 data bits, no parity, 1 stop bit). When START goes high for one clock,
the byte on DATA0-DATA7 is sent on TX: a start bit (0), the 8 data bits (lowest bit first),
then a stop bit (1). BUSY is high while the byte is being sent. At a 10 MHz clock the speed
is 115200 baud (87 clocks per bit).

## How to test

1. Set the byte to send on ui_in[7:0].
2. Pulse uio_in[0] (START) high for one clock.
3. Read the byte on uo_out[0] (TX) with any UART receiver at 115200 baud, 8N1.

## External hardware

A USB-to-UART adapter connected to uo_out[0] to see the bytes on a PC.
