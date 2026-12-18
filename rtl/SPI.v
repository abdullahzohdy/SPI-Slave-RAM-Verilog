module SPI_Slave (
    input MOSI,
    input SS_n,
    input clk,
    input rst,
    input tx_valid,
    input [7:0] tx_data,
    output reg MISO,
    output reg rx_valid,
    output reg [9:0] rx_data
);
/*
    (* fsm_encoding = "gray" *)
    reg [2:0] cs, ns;
    
    localparam IDLE      = 3'b000;
    localparam CHK_CMD   = 3'b001;
    localparam WRITE     = 3'b010;
    localparam READ_ADD  = 3'b011;
    localparam READ_DATA = 3'b100;
*/
// STATE ENCODINGS (One-Hot)
   /* (* fsm_encoding = "one_hot" *)
    reg [4:0] cs, ns;
    
    localparam IDLE      = 5'b00001;
    localparam CHK_CMD   = 5'b00010;
    localparam WRITE     = 5'b00100;
    localparam READ_ADD  = 5'b01000;
    localparam READ_DATA = 5'b10000;
    */
    // STATE ENCODINGS (Sequential)
    (* fsm_encoding = "sequential" *)
    reg [2:0] cs, ns;
    
    localparam IDLE      = 3'b000;
    localparam CHK_CMD   = 3'b001;
    localparam WRITE     = 3'b010;
    localparam READ_ADD  = 3'b011;
    localparam READ_DATA = 3'b100;
    
    reg addr_sent;
    reg [9:0] SIPO;
    reg [7:0] PISO;
    reg [3:0] mod10Counter;

    always @(posedge clk) begin
        if (!rst) begin
            cs <= IDLE;
        end else begin
            cs <= ns;
        end
    end

    always @(*) begin
        case (cs)
            IDLE: begin
                ns = (!SS_n) ? CHK_CMD : IDLE;
            end

            CHK_CMD: begin
                if (SS_n) begin
                    ns = IDLE;
                end else if (!MOSI) begin
                    ns = WRITE;
                end else begin
                    ns = (addr_sent) ? READ_DATA : READ_ADD;
                end
            end

            WRITE: begin
                ns = (!SS_n) ? WRITE : IDLE;
            end

            READ_ADD: begin
                ns = (!SS_n) ? READ_ADD : IDLE;
            end

            READ_DATA: begin
                ns = (!SS_n) ? READ_DATA : IDLE;
            end

            default: ns = IDLE;
        endcase
    end

    always @(posedge clk) begin
        if (!rst) begin
            MISO         <= 1'b0;
            rx_valid     <= 1'b0;
            rx_data      <= 10'b0;
            addr_sent    <= 1'b0;
            PISO         <= 8'b0;
            SIPO         <= 10'b0;
            mod10Counter <= 4'b0;
        end else begin
            rx_valid <= 1'b0;

            if (cs == WRITE || cs == READ_ADD || cs == READ_DATA) begin
                if (SS_n) begin
                    mod10Counter <= 4'b0;
                end else begin
                    SIPO <= {SIPO[8:0], MOSI};
                    
                    if (mod10Counter == 4'd9) begin
                        mod10Counter <= 4'b0;
                        rx_valid     <= 1'b1;
                        rx_data      <= {SIPO[8:0], MOSI};

                        if (cs == READ_ADD) begin
                            addr_sent <= 1'b1;
                        end else if (cs == READ_DATA) begin
                            addr_sent <= 1'b0;
                        end
                    end else begin
                        mod10Counter <= mod10Counter + 1'b1;
                    end
                end
            end else begin
                mod10Counter <= 4'b0;
            end

            if (tx_valid) begin
                PISO <= {tx_data[6:0], 1'b0};
                MISO <= tx_data[7];
            end else if (cs == READ_DATA) begin
                MISO <= PISO[7];
                PISO <= {PISO[6:0], 1'b0};
            end else begin
                MISO <= 1'b0;
            end
        end
    end

endmodule