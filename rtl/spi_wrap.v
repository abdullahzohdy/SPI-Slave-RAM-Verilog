module SPI_Wrapper (MOSI , MISO , SS_n , clk , rst);
    input MOSI , SS_n , clk , rst;
    output MISO;

    wire[9:0] rx_data_din;
    wire rx_valid , tx_valid;
    wire[7:0] tx_data_dout;

    SPI_Slave INTERFACE(.MOSI(MOSI) , .MISO(MISO) , .SS_n(SS_n) , .clk(clk) , .rst(rst) , .rx_data(rx_data_din) , .rx_valid(rx_valid) , .tx_valid(tx_valid) , .tx_data(tx_data_dout));
    RAM m1(.clk(clk) , .rst(rst) , .din(rx_data_din) , .rx_valid(rx_valid) , .tx_valid(tx_valid) , .dout(tx_data_dout));
endmodule