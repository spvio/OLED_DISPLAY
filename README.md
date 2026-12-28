# ZedBoard OLED display

## 12/26 — Display test

The initialization sequence lit up the entire OLED on the ZedBoard.

![ZedBoard with the OLED lit and the red LD0 LED on](assets/zedboard-oled.jpg)

## SPI timing

The first command is `0xAE` (Display OFF). Read `oled_sdin` on the eight rising edges of `oled_sclk` marked in yellow to see `1010 1110`, most significant bit first.

![Annotated SPI waveform showing the eight rising edges used to sample 0xAE](assets/IMG_1299%20%281%29.jpeg)

## SPI controller modules

- [spi_master.sv](SPI_CONTROLLER/spi_master.sv) generates `oled_sclk` and sends one bit at a time on `oled_sdin`. It pulses `shift_en` once per bit on the falling edge of `oled_sclk`. It also pulses 'pixel_en' to increment the mem_addr I want to load.

- [spi_init.sv](SPI_CONTROLLER/spi_init.sv) stores the OLED initialization commands in a byte array. Its finite state machine loads each byte into a shift register and uses `shift_en` to advance to the next bit.

- [oled_ram.sv](oled_ram/oled_ram.sv) — The OLED has four pages of 128 bytes each. Each byte represents eight vertical pixels. I chose BRAM over flip-flops so I can store the 512-byte frame and update individual bytes as the debug values change.