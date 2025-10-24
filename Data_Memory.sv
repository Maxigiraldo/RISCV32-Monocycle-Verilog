module Data_Memory (
    input clk,              // Clock implícito (no dibujado en diagrama)
    input [31:0] addr,      // DMWr en el diagrama
    input [31:0] write_data,
    input mem_write,        // Señal de control
    input mem_read,         // Señal de control
    input [2:0] funct3,
	 output [31:0] read_data // DMCtrl en el diagrama
);

    reg [31:0] mem [0:1023];
    
   // Inicialización
	initial begin
		 for (integer i = 0; i < 1024; i = i + 1) begin
			  mem[i] = 32'b0;
		 end
	end

	// Lectura combinacional con sign/zero extension
	always @(*) begin
		 if (mem_read) begin
			  case (funct3)
					3'b000: begin // LB - Load Byte (sign-extended)
						 case (addr[1:0])
							  2'b00: read_data = {{24{mem[addr[11:2]][7]}},  mem[addr[11:2]][7:0]};
							  2'b01: read_data = {{24{mem[addr[11:2]][15]}}, mem[addr[11:2]][15:8]};
							  2'b10: read_data = {{24{mem[addr[11:2]][23]}}, mem[addr[11:2]][23:16]};
							  2'b11: read_data = {{24{mem[addr[11:2]][31]}}, mem[addr[11:2]][31:24]};
						 endcase
					end

					3'b001: begin // LH - Load Halfword (sign-extended)
						 case (addr[1])
							  1'b0: read_data = {{16{mem[addr[11:2]][15]}}, mem[addr[11:2]][15:0]};
							  1'b1: read_data = {{16{mem[addr[11:2]][31]}}, mem[addr[11:2]][31:16]};
						 endcase
					end

					3'b010: begin // LW - Load Word
						 read_data = mem[addr[11:2]];
					end

					3'b100: begin // LBU - Load Byte Unsigned (zero-extended)
						 case (addr[1:0])
							  2'b00: read_data = {24'b0, mem[addr[11:2]][7:0]};
							  2'b01: read_data = {24'b0, mem[addr[11:2]][15:8]};
							  2'b10: read_data = {24'b0, mem[addr[11:2]][23:16]};
							  2'b11: read_data = {24'b0, mem[addr[11:2]][31:24]};
						 endcase
					end

					3'b101: begin // LHU - Load Halfword Unsigned (zero-extended)
						 case (addr[1])
							  1'b0: read_data = {16'b0, mem[addr[11:2]][15:0]};
							  1'b1: read_data = {16'b0, mem[addr[11:2]][31:16]};
						 endcase
					end

					default: read_data = 32'b0;
			  endcase
		 end else begin
			  read_data = 32'b0;
		 end
	end

	// Escritura síncrona
	always @(posedge clk) begin
		 if (mem_write) begin
			  case (funct3)
					3'b000: begin // SB - Store Byte
						 case (addr[1:0])
							  2'b00: mem[addr[11:2]][7:0]   <= write_data[7:0];
							  2'b01: mem[addr[11:2]][15:8]  <= write_data[7:0];
							  2'b10: mem[addr[11:2]][23:16] <= write_data[7:0];
							  2'b11: mem[addr[11:2]][31:24] <= write_data[7:0];
						 endcase
					end

					3'b001: begin // SH - Store Halfword
						 case (addr[1])
							  1'b0: mem[addr[11:2]][15:0]  <= write_data[15:0];
							  1'b1: mem[addr[11:2]][31:16] <= write_data[15:0];
						 endcase
					end

					3'b010: begin // SW - Store Word
						 mem[addr[11:2]] <= write_data;
					end

					default: begin
						 // No hacer nada
					end
			  endcase
		 end
	end
endmodule
