# ZedBoard OLED display

## 12/26 — Display test

The initialization sequence lit up the entire OLED on the ZedBoard.
![ZedBoard with the OLED lit and the red LD0 LED on](assets/zedboard-oled.jpg)

## SPI timing

The first command is `0xAE` (Display OFF). Read `oled_sdin` on the eight rising edges of `oled_sclk` marked in yellow to see `1010 1110`, most significant bit first. The spi_master.sv handles the timing and clk generation for spi communication...

![Annotated SPI waveform showing the eight rising edges used to sample 0xAE](assets/IMG_1299%20%281%29.jpeg)
