"""cocotb test for the chip top (tt_um_uart_tx): checks the design through the chip pins."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge

CLKS_PER_BIT = 87  # same as in project.v


async def receive_byte(dut):
    await FallingEdge(dut.tx)                      # start bit
    await ClockCycles(dut.clk, CLKS_PER_BIT // 2)
    assert int(dut.tx.value) == 0, "Start bit is not 0"
    value = 0
    for i in range(8):
        await ClockCycles(dut.clk, CLKS_PER_BIT)
        value |= int(dut.tx.value) << i
    await ClockCycles(dut.clk, CLKS_PER_BIT)
    assert int(dut.tx.value) == 1, "Stop bit is not 1"
    return value


@cocotb.test()
async def test_chip_pins(dut):
    cocotb.start_soon(Clock(dut.clk, 100, unit="ns").start())   # 10 MHz
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 5)

    random.seed(7)
    for value in [0x41, 0x55] + [random.randint(0, 255) for _ in range(5)]:
        receiver = cocotb.start_soon(receive_byte(dut))
        dut.ui_in.value = value
        dut.uio_in.value = 1            # start pulse
        await RisingEdge(dut.clk)
        dut.uio_in.value = 0
        got = await receiver
        assert got == value, f"sent 0x{value:02X}, received 0x{got:02X}"
        dut._log.info(f"PASS: sent 0x{value:02X}, received 0x{got:02X}")
        while int(dut.busy.value) == 1:
            await RisingEdge(dut.clk)
