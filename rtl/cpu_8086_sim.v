`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.10.2026 19:02:56
// Design Name: 
// Module Name: cpu_8086_sim
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module cpu_8086 (
    input  wire        intr,
    input  wire        clk,
    input  wire        rst_n,           
    output reg  [19:0] cpu_addr,     // FIXED: always icinden suruldugu icin reg yapildi
    output wire        cpu_bhe_n,
    output reg         cpu_rd_n,     // FIXED: always icinden suruldugu icin reg yapildi
    output reg         cpu_wr_n,     // FIXED: always icinden suruldugu icin reg yapildi
    inout  wire [15:0] cpu_data_bus
);
    // FIXED: 16-bit erisim icin BHE# aktif (0) tutulur
    assign cpu_bhe_n = 1'b0;

    // FIXED: Durum sabitleri (localparam) tanimlandi
    localparam S_FETCH_START = 3'd0;
    localparam S_FETCH_CAP   = 3'd1;
    localparam S_DECODE      = 3'd2;
    localparam S_READ_CAP    = 3'd3;
    localparam S_WRITE_END   = 3'd4;
    localparam S_WRITE_HOLD  = 3'd5;
    localparam S_HALT        = 3'd6;

    reg [19:0] pc;        // FIXED: 20-bit adres genisligi
    reg [15:0] ir;        // FIXED: 16-bit komut genisligi
    reg [15:0] ax;        // FIXED: 16-bit veri genisligi
    reg [2:0]  state;     // FIXED: 3-bit durum degiskeni
    reg        drive_bus; // FIXED: 1-bit bus kontrol bayragi
    
    assign cpu_data_bus = (drive_bus) ? ax : 16'hZZZZ;
    always @(posedge clk) begin
        if (!rst_n) begin
            pc <= 20'hF0000; 
            cpu_rd_n <= 1'b1;
            cpu_wr_n <= 1'b1;
            drive_bus <= 1'b0;
            state <= S_FETCH_START;
        end
        else begin
            case (state)
                S_FETCH_START: begin
                    cpu_addr <= pc; cpu_rd_n <= 1'b0; 
                    state <= S_FETCH_CAP;
                end
                S_FETCH_CAP: begin
                    ir <= cpu_data_bus; cpu_rd_n <= 1'b1; pc <= pc + 20'd2;
                    state <= S_DECODE;
                end
                S_DECODE: begin
                    case (ir[15:12])
                        4'h1: begin
                            cpu_rd_n <= 1'b0;
                            cpu_addr <= {8'h00, ir[11:0]}; // FIXED: Alt 12-bit RAM adresi
                            state <= S_READ_CAP;
                        end
                        4'h5: begin
                            cpu_rd_n <= 1'b0;
                            cpu_addr <= {8'h20, ir[11:0]}; // FIXED: Alt 12-bit Acc adresi
                            state <= S_READ_CAP;
                        end
                        4'h2: begin
                            cpu_addr <= {8'h00, ir[11:0]}; // FIXED: Alt 12-bit RAM adresi
                            drive_bus <= 1;
                            cpu_wr_n <= 0;
                            state <= S_WRITE_END;
                        end
                        4'h3: begin
                            cpu_addr <= {8'h20, ir[11:0]}; // FIXED: Alt 12-bit Acc adresi
                            drive_bus <= 1;
                            cpu_wr_n <= 0;
                            state <= S_WRITE_END;
                        end
                        4'h4: begin
                            if (intr) begin
                                state <= S_FETCH_START;
                            end
                            else begin
                                state <= S_DECODE;
                            end
                        end
                        4'hF: begin
                            state <= S_HALT;
                        end
                    endcase
                end
                S_READ_CAP: begin
                    ax <= cpu_data_bus; cpu_rd_n <= 1'b1; 
                    state <= S_FETCH_START;
                end
                S_WRITE_END: begin
                    cpu_wr_n <= 1'b1; 
                    state <= S_WRITE_HOLD;
                end
                S_WRITE_HOLD: begin
                    drive_bus <= 1'b0; 
                    state <= S_FETCH_START;
                end
                S_HALT: begin 
                    state <= S_HALT;
                end
            endcase
        end
     end
endmodule