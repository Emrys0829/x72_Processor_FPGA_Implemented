/*
Monash University ECE2072: Assignment 
This file contains Verilog code to implement individual components to be used in 
    the CPU.

Please enter your name and student ID:
1. Jing Yuen Ng (35657774)

*/


module sign_extender(
    input [8:0] in,
    output [15:0] ext
);

// todo: implement logic to extend sign from 9 bits to 16 bits
	//The MSB is the sign so we just have to concatenate them together.
	assign ext = {{7{in[8]}},in};

endmodule


//module tick_FSM(
//	input rst,
//	input clk,
//	input enable,
//	output reg [3:0] tick);
//	
//	reg [3:0] count;
//	
//initial begin
//	tick<=4'b0000;
//	count <= 4'b0000;
//	end
//	
//always @(posedge clk) begin
//	if (rst) begin
//		count <= 4'b0000;
//	end else if (count == 10) begin
//		count <= 4'b0001;
//	
//	end else begin
//		count <= count + 1;
//	end
//	
//always @(count) begin	
//	case (count)
//		4'd0  : tick <= 4'b0000;
//		4'd1  : tick <= 4'b0001;
//		4'd2  : tick <= 4'b0001;
//		4'd3  : tick <= 4'b0001;
//		4'd4  : tick <= 4'b0010;
//		4'd5  : tick <= 4'b0010;
//		4'd6  : tick <= 4'b0010;
//		4'd7  : tick <= 4'b0100;
//		4'd8  : tick <= 4'b0100;
//		4'd9  : tick <= 4'b1000;
//		4'd10 : tick <= 4'b1000;
//		default : tick <= 4'b1111;     //useless tick that doesnt have any meaning 
//	endcase
//end
//endmodule

module tick_FSM(
	input rst,
	input clk,
	input enable,
	output reg [3:0] tick);
	
initial begin
	tick<=4'b0000;
	end

always @(posedge clk) begin
	if (rst) begin
		tick<=4'b0000;
	end else if (enable) begin
		case(tick)
			4'b0000 : tick <= 4'b0001;
			4'b0001 : tick <= 4'b0010;
			4'b0010 : tick <= 4'b0100;
			4'b0100 : tick <= 4'b1000;
			4'b1000 : tick <= 4'b0001;
			default : tick <= 4'b0000;
		endcase
	end
	end
endmodule

			


module multiplexer(
    input [15:0] SignExtDin, R0, R1, R2, R3, R4, R5, R6, R7, G,
    input [3:0] sel,
    output reg [15:0] Bus
);


always @(*) begin
    case (sel)
        4'd0 : Bus <= R0;
        4'd1 : Bus <= R1;
        4'd2 : Bus <= R2;
        4'd3 : Bus <= R3;
        4'd4 : Bus <= R4;
        4'd5 : Bus <= R5;
        4'd6 : Bus <= R6;
        4'd7 : Bus <= R7;
        4'd8 : Bus <= G;
        4'd9 : Bus <= SignExtDin;
        default: Bus <= 15'h0;
    endcase
end

endmodule


//module alu(
//    input [15:0] input_a,
//    input [15:0] input_b,
//    input [2:0] alu_op,
//    output reg [15:0] result
//);
//
//wire signed [15:0] signed_a = input_a;
//wire signed [15:0] signed_b = input_b;
//wire[15:0] abs_a = (signed_a < 0) ? -signed_a : signed_a;
//wire [3:0] shift_amount = abs_a[3:0]; //Larger than 15 gets wipe out
//
//
//// todo: implement ALU logic here
//	always @(*) begin
//		case(alu_op)
//			3'b000: result = input_a * input_b;
//			3'b001: result = input_a + input_b;
//			3'b010: result = input_a - input_b;
//			3'b011: result = (signed_a < 0) ? signed_b >>> shift_amount : signed_b <<< shift_amount;
//			default: result = 16'bx;
//		endcase
//	end
//
//endmodule

module alu(
    input  [15:0] input_a,
    input  [15:0] input_b,
    input [2:0] alu_op,
    output reg [15:0] result
);

//wire signed [15:0] signed_a = input_a;
//wire[15:0] abs_a = (signed_a < 0) ? -signed_a : signed_a;
	wire [15:0] out_add;
	wire [15:0] out_minus;

	wire [15:0] out_shift;
	
	wire [31:0] output_mult;   
	wire [15:0] out_mult;
	
	assign out_mult = output_mult[15:0];

	add add1(
	.data0x(input_a),
	.data1x(input_b),
	.result(out_add));
	
	 minus minus1(
	.data0x(input_a),
	.data1x(input_b),
	.result(out_minus));

	 multiplier mult1(
	.dataa(input_a),
	.datab(input_b),
	.result(output_mult));
	
	signed_shift ss1(
	.input_a(input_a), 
	.input_b(input_b), 
	.result(out_shift));
	


// todo: implement ALU logic here
	always @(*) begin
		case(alu_op)
			3'b000: begin
				result = out_mult;
            end
				
			3'b001: begin
				result = out_add;
				end
			
			3'b010:  begin
				result = out_minus;
				end
				
			
			3'b011: result <= out_shift;
			
			default: begin
				result <= 16'hFFFF;
				end
		endcase
	end


endmodule


module register_n #(
	parameter N  = 16)
	(
	input [N-1:0] data_in,
	input r_in,
	input clk,
	input rst,
	output reg [N-1:0] Q);

always @(posedge clk) begin
	if (rst) begin
		Q <= {N{1'b0}};
	end else if (r_in) begin
		Q <= data_in;
		end
	end
	
endmodule


