vlib work
vlog SPI.v spi_wrap.v spi_tb.v RAM.v
vsim -voptargs="+acc" work.SPI_RAM_TB
add wave *
run -all
#quit -sim