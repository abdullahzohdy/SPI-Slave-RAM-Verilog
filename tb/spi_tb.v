module SPI_RAM_TB ();
  reg MOSI, SS_n, clk, rst;
  wire MISO;

  SPI_Wrapper m2 (
      .MOSI(MOSI),
      .MISO(MISO),
      .SS_n(SS_n),
      .clk (clk),
      .rst (rst)
  );

  reg [9:0] rx_data_ex_write_add;
  reg [9:0] rx_data_ex_write_data;
  reg [9:0] rx_data_ex_read_add;

  integer i;

  initial begin
    clk = 0;
    forever #1 clk = ~clk;
  end

  initial begin
    $readmemh("mem.dat", m2.m1.mem);
    rst  = 0;
    SS_n = 1;
    MOSI = 1;

    @(negedge clk);
    rst = 1;

    repeat (2) begin

      SS_n = 0;
      MOSI = 0;
      repeat (2) @(negedge clk);

      MOSI = 0;
      rx_data_ex_write_add[9] = MOSI;
      @(negedge clk);
      MOSI = 0;
      rx_data_ex_write_add[8] = MOSI;
      @(negedge clk);

      for (i = 7; i >= 0; i = i - 1) begin
        MOSI = $random;
        rx_data_ex_write_add[i] = MOSI;
        @(negedge clk);
      end

      if (m2.rx_data_din != rx_data_ex_write_add) begin
        $display("Mismatch in rx buffer during write address sequence");
        $stop;
      end

      SS_n = 1;
      @(negedge clk);

      if (m2.m1.write_addr != rx_data_ex_write_add[7:0]) begin
        $display("RAM target write address mismatch detected");
        $stop;
      end

      SS_n = 0;
      MOSI = 0;
      repeat (2) @(negedge clk);

      MOSI = 0;
      rx_data_ex_write_data[9] = MOSI;
      @(negedge clk);
      MOSI = 1;
      rx_data_ex_write_data[8] = MOSI;
      @(negedge clk);

      for (i = 7; i >= 0; i = i - 1) begin
        MOSI = $random;
        rx_data_ex_write_data[i] = MOSI;
        @(negedge clk);
      end

      if (m2.rx_data_din != rx_data_ex_write_data) begin
        $display("Mismatch in rx buffer during write data sequence");
        $stop;
      end

      SS_n = 1;
      @(negedge clk);

      if (m2.m1.mem[rx_data_ex_write_add[7:0]] != rx_data_ex_write_data[7:0]) begin
        $display("Verification failed for memory write output");
        $stop;
      end

      SS_n = 0;
      MOSI = 1;
      repeat (2) @(negedge clk);

      MOSI = 1;
      rx_data_ex_read_add[9] = MOSI;
      @(negedge clk);
      MOSI = 0;
      rx_data_ex_read_add[8] = MOSI;
      @(negedge clk);

      for (i = 7; i >= 0; i = i - 1) begin
        MOSI = rx_data_ex_write_add[i];
        rx_data_ex_read_add[i] = MOSI;
        @(negedge clk);
      end

      if (m2.rx_data_din != rx_data_ex_read_add) begin
        $display("Mismatch in rx buffer during read address sequence");
        $stop;
      end

      SS_n = 1;
      @(negedge clk);

      if (m2.m1.read_addr != rx_data_ex_read_add[7:0]) begin
        $display("RAM target read address mismatch detected");
        $stop;
      end

      SS_n = 0;
      MOSI = 1;
      repeat (2) @(negedge clk);

      MOSI = 1;
      @(negedge clk);
      MOSI = 1;
      @(negedge clk);

      repeat (8) begin
        MOSI = $random;
        @(negedge clk);
      end

      @(negedge clk);

      if (m2.tx_data_dout != m2.m1.mem[rx_data_ex_read_add[7:0]]) begin
        $display("Verification failed for memory read output");
        $stop;
      end

      for (i = 7; i >= 0; i = i - 1) begin
        @(negedge clk);
        if (MISO != m2.tx_data_dout[i]) begin
          $display("Serial line MISO data comparison failed");
          $stop;
        end
      end

      SS_n = 1;
      @(negedge clk);

    end 
    $display("Testbench execution completed with no errors.");
    $stop;
  end

endmodule