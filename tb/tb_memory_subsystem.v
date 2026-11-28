`timescale 1ns / 1ps

module tb_memory_subsystem;

    reg clk   = 1'b0; // FIXED: Saat sinyali
    reg rst_n = 1'b0; // FIXED: Reset sinyali

    // FIXED: Tum sistem top_system uzerinden calistirilir
    top_system dut (
        .clk(clk),
        .rst_n(rst_n)
    );

    always #5 clk = ~clk;

    initial begin
        // Alt modullerin initial bloklarinin bitmesi icin 1ns bekle
        #1;

        // ==========================================
        // 1. RAM BASLANGIC VERILERI (A=3, B=5)
        // ==========================================
        dut.u_mem_subsystem.u_ram_even.mem[0] = 8'h03; // 00000H = 0003H
        dut.u_mem_subsystem.u_ram_odd.mem[0]  = 8'h00;
        dut.u_mem_subsystem.u_ram_even.mem[1] = 8'h05; // 00002H = 0005H
        dut.u_mem_subsystem.u_ram_odd.mem[1]  = 8'h00;
        dut.u_mem_subsystem.u_ram_even.mem[2] = 8'h00; // 00004H (Sonuc buraya yazilacak)
        dut.u_mem_subsystem.u_ram_odd.mem[2]  = 8'h00;

        // ==========================================
        // 2. ROM PROGRAMI (16-bit = Odd ust byte + Even alt byte)
        // ==========================================
        // F0000H: 16'h1000 -> RAM 000H'dan A'yi (3) AX'e oku
        dut.u_mem_subsystem.u_rom_even.mem[0] = 8'h00;
        dut.u_mem_subsystem.u_rom_odd.mem[0]  = 8'h10;

        // F0002H: 16'h3000 -> AX'i Acc 20000H'a (reg_a) yaz
        dut.u_mem_subsystem.u_rom_even.mem[1] = 8'h00;
        dut.u_mem_subsystem.u_rom_odd.mem[1]  = 8'h30;

        // F0004H: 16'h1002 -> RAM 002H'dan B'yi (5) AX'e oku
        dut.u_mem_subsystem.u_rom_even.mem[2] = 8'h02;
        dut.u_mem_subsystem.u_rom_odd.mem[2]  = 8'h10;

        // F0006H: 16'h3002 -> AX'i Acc 20002H'a (reg_b) yaz
        dut.u_mem_subsystem.u_rom_even.mem[3] = 8'h02;
        dut.u_mem_subsystem.u_rom_odd.mem[3]  = 8'h30;

        // F0008H: 16'h4000 -> intr == 1 olana kadar bekle
        dut.u_mem_subsystem.u_rom_even.mem[4] = 8'h00;
        dut.u_mem_subsystem.u_rom_odd.mem[4]  = 8'h40;

        // F000AH: 16'h5008 -> Acc 20008H'dan sonucu (000F) AX'e oku
        dut.u_mem_subsystem.u_rom_even.mem[5] = 8'h08;
        dut.u_mem_subsystem.u_rom_odd.mem[5]  = 8'h50;

        // F000CH: 16'h2004 -> AX'teki sonucu RAM 004H'a kaydet
        dut.u_mem_subsystem.u_rom_even.mem[6] = 8'h04;
        dut.u_mem_subsystem.u_rom_odd.mem[6]  = 8'h20;

        // F000EH: 16'hF000 -> HALT (Dur)
        dut.u_mem_subsystem.u_rom_even.mem[7] = 8'h00;
        dut.u_mem_subsystem.u_rom_odd.mem[7]  = 8'hF0;

        // ==========================================
        // 3. ISLEMCIYI BASLAT
        // ==========================================
        rst_n = 1'b0;
        #20;
        rst_n = 1'b1;

        #500;
        $display("AX = %h, RAM[00004H] = %h%h",
                 dut.u_cpu.ax,
                 dut.u_mem_subsystem.u_ram_odd.mem[2],
                 dut.u_mem_subsystem.u_ram_even.mem[2]);
        $finish;
    end

endmodule
