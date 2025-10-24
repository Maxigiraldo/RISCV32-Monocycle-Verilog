module Program_Counter (
    input wire clk,
    input wire rst,
    output reg [31:0] pc_out
);
    always @(posedge clk or negedge rst) begin
        if (!rst)
            pc_out <= 32'b0;        // reset
        else
            pc_out <= pc_out + 32'b100;   // incrementar PC
    end
endmodule
