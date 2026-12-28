# ZedBoard OLED display

## 12/26 — Display test

The initialization sequence lit up the entire OLED on the ZedBoard.

![ZedBoard with the OLED lit and the red LD0 LED on](assets/zedboard-oled.jpg)

## SPI timing

The first command is `0xAE` (Display OFF). Read `oled_sdin` on the eight rising edges of `oled_sclk` marked in yellow to see `1010 1110`, most significant bit first.

![Annotated SPI waveform showing the eight rising edges used to sample 0xAE](assets/IMG_1299%20%281%29.jpeg)

## SPI controller modules

- [spi_master.sv](SPI_CONTROLLER/spi_master.sv) loads a byte and sends it MSB first on `oled_sdin`. The internal `shift_en` advances one bit on each falling edge of `oled_sclk`. On the eighth falling edge, `pix_en` signals that the byte is complete.

- [spi_init.sv](SPI_CONTROLLER/spi_init.sv) stores the OLED initialization commands in a byte array. Its finite state machine advances to the next command on `byte_done`. After initialization, [spi_top.sv](SPI_CONTROLLER/spi_top.sv) routes the byte-complete pulse to the pixel sender as `pix_en`.

- [oled_ram.sv](oled_ram/oled_ram.sv) — The OLED has four pages of 128 bytes each. Each byte represents eight vertical pixels. I chose BRAM over flip-flops so I can store the 512-byte frame and update individual bytes as the debug values change.
