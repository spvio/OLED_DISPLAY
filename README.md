# ZedBoard OLED display

## 12/26 — Display test

The initialization sequence lit up the entire OLED on the ZedBoard.

![ZedBoard with the OLED lit and the red LD0 LED on](assets/zedboard-oled.jpg)

## Set the startup text

Edit `LINES` at the top of [generate_frame.py](oled_ram/generate_frame.py). Each line fills one 8-pixel page. You can use up to four lines of 21 printable ASCII characters each. An empty string leaves a page blank.

```python
LINES = [
    "MAC_SRC",
    "00:11:22:33:44:55",
    "MAC_DST",
    "AA:BB:CC:DD:EE:FF",
]
```

From the project root, run `python3 oled_ram/generate_frame.py`. The script writes 512 hex bytes to `oled_ram/mem/display.mem`. Each character uses five columns plus one blank column.

For MAC updates, put the source label on page 0 and the destination label on page 2. Leave pages 1 and 3 empty. During frame loading, the reader finds the last nonblank character on each label page. The next twelve hex digits start immediately after that character, or on the following page if the label occupies more than nine characters. Trailing spaces are treated as blank pixels. Each pulse of `next_line` while `init_done && !busy` requests one character. After both fields, the cursor returns to the source. The board test issues just one request for A.

Rebuild the frame test with `source vivado_oled.tcl` in Vivado and program the new bitstream. If you build on Windows and edit in WSL, copy the updated project to Windows first. The Tcl script uses `display.mem` when present and falls back to `oled_ram/mem/mac_debug` otherwise.

### Hardware result

I set `LINES` to `["WOW", "THIS", "WORKS", ": )"]` and programmed the ZedBoard. The OLED displayed all four lines from BRAM.

![ZedBoard OLED showing WOW, THIS, WORKS, and a smiley face on four separate lines](assets/oled-startup-text.jpg)

## Hardware and SPI clock

This project targets the ZedBoard Zynq-7000 development board and its
onboard WiseChip UG-2832HSWEG04 128×32 monochrome OLED.

The SPI master uses the board’s 100 MHz FPGA clock. With `clk_div = 5`,
`oled_sclk` toggles every five system clock cycles. A full SPI clock
period takes ten cycles (100 ns), giving 10 MHz, the maximum SPI clock
frequency specified for the SSD1306 controller.

## SPI timing

The first command is `0xAE` (Display OFF). Read `oled_sdin` on the eight rising edges of `oled_sclk` marked in yellow to see `1010 1110`, most significant bit first.

![Annotated SPI waveform showing the eight rising edges used to sample 0xAE](assets/IMG_1299%20%281%29.jpeg)

## BRAM read timing

When SPI finishes a frame byte, `new_val` pulses and `frame_counter` advances. At 805 ns, the reader requests address `1`. Two system clocks later, at 825 ns, `data_stream` changes from `0x7F` to `0x02`. The first clock is for the BRAM read and the second is for the reader’s output register. This screenshot assumes that we are in the "SEND" state the entire time. But the switch of states is validated on hardware.

![Annotated BRAM waveform showing the frame counter advancing from 0 to 2 as data_stream changes from 7F to 02 to 0C](assets/bram.jpeg)

## SPI controller modules

- [spi_master.sv](SPI_CONTROLLER/spi_master.sv) loads a byte and sends it MSB first on `oled_sdin`. The internal `shift_en` advances one bit on each falling edge of `oled_sclk`. On the eighth falling edge, `pix_en` signals that the byte is complete.

- [spi_init.sv](SPI_CONTROLLER/spi_init.sv) stores the OLED initialization commands in a byte array. Its finite state machine advances to the next command on `byte_done`. After initialization, [spi_top.sv](SPI_CONTROLLER/spi_top.sv) routes the byte-complete pulse to the pixel sender as `pix_en`.

- [oled_ram.sv](SPI_CONTROLLER/oled_ram.sv) — The OLED has four pages of 128 bytes each. Each byte represents eight vertical pixels. I chose BRAM over flip-flops so I can store the 512-byte frame and update individual bytes as the debug values change.


