module RAM #(
    parameter MEM_DEPTH = 256,
    parameter ADDR_SIZE = 8,
    parameter width_din = 10,
    parameter width_out = 8
)
(
    input clk,
    input rst,
    input [width_din-1:0] din,
    input rx_valid,
    output reg [width_out-1:0] dout,
    output reg tx_valid
);

localparam WR_ADDR = 2'b00;     // Command: Store Write Address
localparam WR_DATA = 2'b01;     // Command: Write Data into RAM
localparam RD_ADDR = 2'b10;     // Command: Store Read Address
localparam RD_DATA = 2'b11;     // Command: Read Data from RAM

reg [ADDR_SIZE-1:0] mem [MEM_DEPTH-1:0];   // RAM Memory
reg [ADDR_SIZE-1:0] write_addr;            // Register to store write address
reg [ADDR_SIZE-1:0] read_addr;             // Register to store read address

always @(posedge clk) begin                // Sequential logic

    if (!rst) begin                        // Stage 1: Active Low Synchronous Reset
        dout <= {width_out{1'b0}};         // Clear output data
        tx_valid <= 1'b0;                  // Output data is invalid
        write_addr <= {ADDR_SIZE{1'b0}};   // Clear write address
        read_addr <= {ADDR_SIZE{1'b0}};    // Clear read address
    end

    else begin
        tx_valid <= 1'b0;                  // Default: No valid output every clock

        if (rx_valid) begin                // Execute command only if input is valid

            case (din[9:8])

                WR_ADDR: begin
                    write_addr <= din[7:0];    // Stage 2: Store write address
                end

                WR_DATA: begin
                    mem[write_addr] <= din[7:0];   // Stage 3: Write data into memory
                end

                RD_ADDR: begin
                    read_addr <= din[7:0];     // Stage 4: Store read address
                end

                RD_DATA: begin
                    dout <= mem[read_addr];    // Stage 5: Read data from memory
                    tx_valid <= 1'b1;          // Output data is now valid
                end

                default: begin
                    dout <= {width_out{1'b0}}; // Invalid command
                    tx_valid <= 1'b0;          // Output is invalid
                end

            endcase
        end

        else begin
            tx_valid <= 1'b0;              // Ignore command when rx_valid = 0
        end
    end

end

endmodule