module TB_Riscv_CPU;
    reg clk, rst;
	 //wire [31:0] out_alu_result;
    //wire [6:0] hex0, hex1, hex2, hex3, hex4;
    
    Riscv_CPU DUT (
        .clk(clk),
        .rst(rst),
		  //.out_alu_result(out_alu_result),
        //.hex0(hex0),
        //.hex1(hex1),
        //.hex2(hex2),
        //.hex3(hex3),
        //.hex4(hex4)
    );
    
    // Generador de clock
    initial clk = 0;
    always #5 clk = ~clk;
    
    
    // Secuencia de reset y ejecución
    initial begin
		$display("========================================");
        $display("Simulación RISC-V Pipeline COMPLETO");
        $display("========================================");
        $display("Soporta:");
        $display("  R-type: ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU");
        $display("  I-type: ADDI, ANDI, ORI, XORI, SLLI, SRLI, SRAI, SLTI, SLTIU");
        $display("  Load:   LW, LH, LB, LHU, LBU");
        $display("  Store:  SW, SH, SB");
        $display("  Branch: BEQ, BNE, BLT, BGE, BLTU, BGEU");
        $display("  Jump:   JAL, JALR");
        $display("  Upper:  LUI, AUIPC");
        $display("========================================");
        $display("");

        rst = 0;      // Activar reset (bajo = activo)
        #50;
		  #10 rst = 1;  // Desactivar reset (alto = inactivo)
		  
        #2000 $finish;
		  
		  $display("");
        $display("========================================");
        $display("Estado final de registros:");
        $display("========================================");
        $display("x1  = %h", DUT.REG_FILE.registers[1]);
        $display("x2  = %h", DUT.REG_FILE.registers[2]);
        $display("x3  = %h", DUT.REG_FILE.registers[3]);
        $display("x4  = %h", DUT.REG_FILE.registers[4]);
        $display("x5  = %h", DUT.REG_FILE.registers[5]);
        $display("x6  = %h", DUT.REG_FILE.registers[6]);
        $display("x7  = %h", DUT.REG_FILE.registers[7]);
        $display("x8  = %h", DUT.REG_FILE.registers[8]);
        $display("x9  = %h", DUT.REG_FILE.registers[9]);
        $display("x10 = %h", DUT.REG_FILE.registers[10]);
        $display("x11 = %h", DUT.REG_FILE.registers[11]);
        $display("x12 = %h", DUT.REG_FILE.registers[12]);
        $display("x13 = %h", DUT.REG_FILE.registers[13]);
        $display("x14 = %h", DUT.REG_FILE.registers[14]);
        $display("x15 = %h", DUT.REG_FILE.registers[15]);
        $display("x16 = %h", DUT.REG_FILE.registers[16]);
        $display("");
        $display("========================================");
        $display("Simulación terminada");
        $display("========================================");
        $finish;
    end
    
    // Volcado de formas de onda
    initial begin
        $dumpfile("Riscv_CPU.vcd");
        $dumpvars(0, TB_Riscv_CPU);
    end
endmodule