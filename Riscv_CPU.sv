module Riscv_CPU (
    input clk,
    input rst
	 //output [31:0] out_alu_result,
	 //output [6:0] hex0,
	 //output [6:0] hex1,
	 //output [6:0] hex2,
	 //output [6:0] hex3,
	 //output [6:0] hex4
);

// ========== SEÑALES ENTRE ETAPAS ==========
    
   // Fetch (IF)
   wire [31:0] pc_out;
	wire [31:0] pc_next;
   wire [31:0] pc_plus_4;
   wire [31:0] instruction;
    
   // Decode (ID)
   wire [4:0] rs1, rs2, rd;
   wire [31:0] rd1_data, rd2_data;
   wire [31:0] immediate;
   wire [6:0] opcode;
   wire [2:0] funct3;
   wire [6:0] funct7;
   
   // Control signals
   wire branch, mem_read, mem_to_reg, mem_write, alu_src, reg_write;
   wire jump, jalr, auipc, lui;   
   wire [1:0] alu_op;
    
   // Execute (IE)
   wire [3:0] alu_control;
   wire [31:0] alu_operand_a;
   wire [31:0] alu_operand_b;
   wire [31:0] alu_result;
   wire alu_zero;
   wire branch_taken;
    
   // PC calculation
   wire [31:0] branch_target;
   wire [31:0] jump_target;
   wire [31:0] jalr_target;
   wire [1:0] pc_src;
   
   // Memory (MEM)
   wire [31:0] mem_read_data;
   
   // Write Back (WB)
   wire [31:0] write_back_data;
   wire [1:0] wb_src;
	 
	// ========== CÁLCULO DE DIRECCIONES DE PC ==========
   assign pc_plus_4 = pc_out + 4;
   assign branch_target = pc_out + immediate;
   assign jump_target = pc_out + immediate;
   assign jalr_target = (rs1_data + immediate) & 32'hFFFFFFFE;  // Clear bit 0
    
   // Selección de PC
   assign pc_src = (branch_taken) ? 2'b01 :
                   (jump && !jalr) ? 2'b10 :
                   (jalr) ? 2'b11 :
                   2'b00;
	
	// ========== EXTRACCIÓN DE CAMPOS DE LA INSTRUCCIÓN ==========
   assign opcode = instruction[6:0];
   assign rd     = instruction[11:7];
   assign funct3 = instruction[14:12];
   assign rs1    = instruction[19:15];
   assign rs2    = instruction[24:20];
   assign funct7 = instruction[31:25];
	 
// ========== ETAPA 1: FETCH (IF) ==========
	mux4to1 #(.WIDTH(32)) PC_MUX (
       .in0(pc_plus_4),
       .in1(branch_target),
       .in2(jump_target),
       .in3(jalr_target),
       .sel(pc_src),
       .out(pc_next)
   );
	
   Program_Counter PC (
       .pc_in(pc_next),     
       .clk(clk),
       .rst(rst),
       .pc_out(pc_out)
   );
    
   Instruction_Memory IMEM (
       .addr(pc_out),
       .instruction(instruction)
   );
   
// ========== ETAPA 2: DECODE (ID) ==========
    
   Register_Unit REG_FILE (
       .clk(clk),
		 .rst(rst),
       .rs1(rs1),
       .rs2(rs2),
       .rd(rd),
       .wr_data(write_back_data),
       .wr_en(reg_write),
       .rd1(rd1_data),
       .rd2(rd2_data)
   );
    
   Imm_generator IMM_GEN (
       .instruction(instruction),
       .imm(immediate)
   );
    
   Control_Unit CONTROL (
       .opcode(opcode),
       .funct3(funct3),
       .funct7(funct7),
       .branch(branch),           // No usado por ahora
       .mem_read(mem_read),         // No usado por ahora
       .mem_to_reg(mem_to_reg),       // No usado por ahora
       .alu_op(alu_op),
       .mem_write(mem_write),        // No usado por ahora
       .alu_src(alu_src),
       .reg_write(reg_write),
		 .jump(jump),
       .jalr(jalr),
       .auipc(auipc),
       .lui(lui)
   );

// ========== ETAPA 3: EXECUTE (IE) ==========
    
	// MUX para primer operando de ALU (PC para AUIPC)
    assign alu_operand_a = auipc ? pc_out : rs1_data;
	
   // MUX para seleccionar segundo operando de la ALU (registro o inmediato)
   mux2to1 #(.WIDTH(32)) ALU_SRC_MUX (
       .in0(rd2_data),      // Operando desde registro (R-type)
       .in1(immediate),     // Operando inmediato (I-type)
       .sel(alu_src),
       .out(alu_operand_b)
   );
    
   ALU_Control ALU_CTRL (
       .alu_op(alu_op),
       .funct3(funct3),
       .funct7(funct7),
       .alu_control(alu_control)
   );
    
   ALU_Module ALU_UNIT (
       .operand_a(alu_operand_a),
       .operand_b(alu_operand_b),
       .alu_control(alu_control),
       .result(alu_result),
       .zero(alu_zero)      // No usado por ahora
   );
	
	Branch_Unit BRANCH (
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .funct3(funct3),
        .branch(branch),
        .branch_taken(branch_taken)
    );

// ========== ETAPA 4: MEMORY (MEM) ==========
    
    Data_Memory DMEM (
        .clk(clk),
        .addr(alu_result),
        .write_data(rs2_data),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .funct3(funct3),
        .read_data(mem_read_data)
    );
	 
// ========== ETAPA 5: WRITE BACK (WB) ==========
   // Selección de datos para write back
    assign wb_src = (jump) ? 2'b10 :        // PC+4 para JAL/JALR
                    (mem_to_reg) ? 2'b01 :  // Datos de memoria
                    2'b00;                   // Resultado de ALU
    
    mux4to1 #(.WIDTH(32)) WB_MUX (
        .in0(alu_result),
        .in1(mem_read_data),
        .in2(pc_plus_4),
        .in3(32'b0),
        .sel(wb_src),
        .out(write_back_data)
    );
	
	/*wire [3:0] hex_d0;
	wire [3:0] hex_d1;
	wire [3:0] hex_d2;
	wire [3:0] hex_d3;
	wire [3:0] hex_d4;
	
	assign hex_d0 = alu_result[3:0];
	assign hex_d1 = alu_result[7:4];
	assign hex_d2 = alu_result[11:8];
	assign hex_d3 = alu_result[15:12];
	assign hex_d4 = alu_result[19:16];
	
	hex7seg result4 (
		.hex_in(hex_d4),
		.segments(hex4)
	);
	hex7seg result3 (
		.hex_in(hex_d3),
		.segments(hex3)
	);
	hex7seg result2 (
		.hex_in(hex_d2),
		.segments(hex2)
	);
	hex7seg result1 (
		.hex_in(hex_d1),
		.segments(hex1)
	);
	hex7seg result0 (
		.hex_in(hex_d0),
		.segments(hex0)
	);*/
	
	// ========== MONITOR PARA DEPURACIÓN ==========
   always @(posedge clk) begin
       if (!rst) begin
           $display("======================");
           $display("Ciclo | PC    | Instr    | Operación");
           $display("------|-------|----------|----------");
       end
       if (reg_write && rd != 0) begin
           $display("%5d | %5h | %8h | x%2d = %h", 
                    $time/2, pc_out, instruction, rd, alu_result);
       end
   end
endmodule
