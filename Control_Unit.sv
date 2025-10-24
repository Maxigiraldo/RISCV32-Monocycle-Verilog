module Control_Unit (
   input [6:0] opcode,
   input [2:0] funct3,
   input [6:0] funct7,
   output reg branch,
   output reg mem_read,
   output reg mem_to_reg,
   output reg [1:0] alu_op,
   output reg mem_write,
   output reg alu_src,
   output reg reg_write,
	output reg jump,
   output reg jalr,
   output reg auipc,
   output reg lui
);

   always @(*) begin
       // Valores por defecto
       {branch, mem_read, mem_to_reg, mem_write, alu_src, reg_write, jump, jalr, auipc, lui} = 10'b0;
        alu_op = 2'b00;
       
       case (opcode)
           7'b0110011: begin // R-type (ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU)
                reg_write = 1;
                alu_op = 2'b10;
            end

            7'b0010011: begin // I-type ALU (ADDI, ANDI, ORI, XORI, SLLI, SRLI, SRAI, SLTI, SLTIU)
                alu_src = 1;
                reg_write = 1;
                alu_op = 2'b10;
            end
           
           7'b0000011: begin // Load
               alu_src = 1;
               mem_to_reg = 1;
               reg_write = 1;
               mem_read = 1;
               alu_op = 2'b00;
           end
           
           7'b0100011: begin // Store
               alu_src = 1;
               mem_write = 1;
               alu_op = 2'b00;
           end
           
           7'b1100011: begin // Branch
               branch = 1;
               alu_op = 2'b01;
           end
			  
			  7'b1101111: begin // JAL
                jump = 1;
                reg_write = 1;
                alu_op = 2'b00;
            end
            
            7'b1100111: begin // JALR
                jalr = 1;
                jump = 1;
                alu_src = 1;
                reg_write = 1;
                alu_op = 2'b00;  // ADD para calcular dirección
            end
            
            7'b0110111: begin // LUI
                lui = 1;
                reg_write = 1;
                alu_src = 1;
                alu_op = 2'b11;  // Pass immediate
            end
            
            7'b0010111: begin // AUIPC
                auipc = 1;
                reg_write = 1;
                alu_src = 1;
                alu_op = 2'b11;  // Pass para sumar con PC
            end
            
            default: begin
                // NOP o instrucción no reconocida
                {branch, mem_read, mem_to_reg, mem_write, alu_src, reg_write, jump, jalr, auipc, lui} = 10'b0;
                alu_op = 2'b00;
            end
       endcase
   end

endmodule
