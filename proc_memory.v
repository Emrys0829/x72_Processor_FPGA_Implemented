/*
Monash University ECE2072: Assignment 
This file contains Verilog code to implement individual the CPU.

Please enter your student ID:
1. Jing Yuen Ng (35657774)
2. Emrys Pham (35124180)
*/
module proc_memory(clk, rst, din, bus, display, tick_en, PC);

    // Note: The skeleton you are provided with includes output ports to output the values of the internal registers R0 - R7, for the purpose of test benching. When instantiating the processor to program your DE10-lite, you can leave these ports unused.

    // TODO: Declare inputs and outputs:
	 input clk;
	 input rst;
	 input [8:0] din;
	 input tick_en;
	 
	 output [15:0] bus;
	 wire [15:0] R0, R1, R2, R3, R4, R5, R6, R7;
	 output [15:0] PC; //Program counter
	 wire [15:0] G, A; //For monitoring
	 wire [8:0] IR;	//For monitoring
	 reg [3:0] bus_control;
	 wire [3:0] tick_out;
	 output [15:0] display;     //to display Rx

    // TODO: declare wires:
	 wire  [15:0] sign_ext_din; 
	 wire [15:0] ALU_out;
	 //wire [15:0] G, A;
	 //wire [8:0] IR;
	 wire is_movi  = (IR[8:6] == 3'b111);    // MOVI
	 
	 //Declare register
	 reg [2:0] ALU_op;
	 reg c0,c1,c2,c3,c4,c5,c6,c7,cG,cA,cIR, cDisp;
	 reg [1:0] instruction_type;
	 reg [17:0] memory_sync; // A word is 9 bits
	 
	 reg branch_activated;
	 reg [1:0] rst_sync;
	
	 
	 // Program Counter
	 reg [15:0] pc_reg;
	 reg [15:0] pc_next;
	 assign PC = pc_reg;
	 
	 wire signed [15:0] branch_off = $signed(sign_ext_din) <<< 1; // Effectively multiply the imm by 2
	 
    // TODO: instantiate registers:
	 register_n reg0(
	 .data_in(bus), 
	 .r_in(c0), 
	 .clk(clk), 
	 .rst(rst), 
	 .Q(R0)
	 );
	 
    register_n reg1(
	 .data_in(bus), 
	 .r_in(c1), 
	 .clk(clk), 
	 .rst(rst), 
	 .Q(R1)
	 );
	 
	 register_n reg2(
	 .data_in(bus), 
	 .r_in(c2), 
	 .clk(clk), 
	 .rst(rst), 
	 .Q(R2)
	 );
	 
	 register_n reg3(
	 .data_in(bus), 
	 .r_in(c3), 
	 .clk(clk), 
	 .rst(rst), 
	 .Q(R3)
	 );
	 
	 register_n reg4(
	 .data_in(bus), 
	 .r_in(c4), 
	 .clk(clk), 
	 .rst(rst), 
	 .Q(R4)
	 );
	 
	 register_n reg5(
	 .data_in(bus), 
	 .r_in(c5), 
	 .clk(clk), 
	 .rst(rst), 
	 .Q(R5)
	 );
	 
	 register_n reg6(
	 .data_in(bus), 
	 .r_in(c6), 
	 .clk(clk), 
	 .rst(rst), 
	 .Q(R6)
	 );
    
	 register_n reg7(
	 .data_in(bus), 
	 .r_in(c7), 
	 .clk(clk), 
	 .rst(rst), 
	 .Q(R7)
	 );
	 
	 register_n regG(
	 .data_in(ALU_out), 
	 .r_in(cG), 
	 .clk(clk), 
	 .rst(rst), 
	 .Q(G)
	 );
	 
	 register_n regA(
	 .data_in(bus), 
	 .r_in(cA), 
	 .clk(clk), 
	 .rst(rst), 
	 .Q(A)
	 );
	 
	 register_n #(.N(9)) regIR(
	 .data_in(memory_sync[8:0]),  //Replace din with the instruction memory
	 .r_in(cIR), 
	 .clk(clk), 
	 .rst(rst), 
	 .Q(IR)
	 );
	 
	 register_n regDisplay(
	 .data_in(bus),
	 .r_in(cDisp),
	 .clk(clk),
	 .rst(rst),
	 .Q(display)
	 );
	 
	
	 
    // TODO: instantiate Multiplexer:
    multiplexer mux1(
	 .SignExtDin(sign_ext_din), 
	 .R0(R0), .R1(R1), .R2(R2), .R3(R3), .R4(R4), .R5(R5), .R6(R6), .R7(R7),
	 .G(G),
	 .sel(bus_control),
	 .Bus(bus)
	 );
    
    // TODO: instantiate ALU:
    alu alu1(
	 .input_a(A),
	 .input_b(bus),
	 .alu_op(ALU_op),
	 .result(ALU_out)
	 );
    
    // TODO: instantiate tick counter:
    tick_FSM_mod tick1(
	 .rst(rst),
	 .clk(clk),
	 .enable(tick_en),
	 .tick(tick_out)
	 );
    
	 // instantiate the sign extender
	 sign_extender sign1(
	 .in(memory_sync[8:0]), //Replace din with the instruction memory
	 .ext(sign_ext_din)
	 );
	 
	// Synchronisers
	always @(posedge clk) begin
		if (tick_en) begin
			memory_sync[17:9] <= din;
			memory_sync[8:0] <= memory_sync[17:9];
		end
	end
	
	
	//Make it's edge trigger
	always @(posedge clk) begin
		if (tick_en) begin
			if (rst)
				pc_reg <= 16'd0;
			else
				pc_reg <= pc_next;
		end
	end
	
	
		
	 
    // TODO: define control unit:
    always @(*/* List signals that can change the control unit's output */) begin
        // TODO: Turn off all control signals:
		  
			c0 = 0;
			c1 = 0;
			c2 = 0;
			c3 = 0;
			c4 = 0;
			c5 = 0;
			c6 = 0;
			c7 = 0;
			cIR = 0;
			cA = 0;
			cG = 0;
			cDisp = 0;
			pc_next = pc_reg;
			bus_control = 4'd15;   //so that the mux pick 0 to display onto the 
			ALU_op = 3'bxxx;
			instruction_type = 2'dx;
		  
			
        // TODO: Turn on specific control signals based on current tick:
        case (tick_out/* your counter value goes here */)
		  
				/*Tick 0*/4'b0000:
					begin
						if (tick_en) begin
							pc_next = pc_reg + 16'd1;
						end
					end
				/*Tick 1*/4'b0001:
					begin
						if (tick_en) begin
						//Leave Idling, waiting for the 
						end
					end
				
				
				/* Tick 2 */4'b0010:
                begin
						if (tick_en) begin
							//Write on the instruction register
							cIR = 1;
						
							//Find the type of the instruction
							case (memory_sync[8:6]) //Replace din with the instruction memory
								3'b000: instruction_type = 2'd2;
								3'b001: instruction_type = 2'd1;
								3'b010: instruction_type = 2'd2;
								3'b011: instruction_type = 2'd1;
								3'b100: instruction_type = 2'd1;
								3'b101: instruction_type = 2'd2;
								3'b110: instruction_type = 2'd2;
								3'b111: instruction_type = 2'd2;
								default: instruction_type = 2'dx;
							endcase
							
							//Instruction 0
							if (memory_sync[8:6] == 3'b000) begin //Replace din with the instruction memory
							
								bus_control = {1'b0 , memory_sync[5:3]}; //Replace din with the instruction memory
								cDisp = 1;
							end 
							
							//Modify the PC reg based on the instruction type
							if (instruction_type == 2'd1) begin
								pc_next = pc_reg + 16'd1;
							end
						end

					end
							
            
            /* Tick 3 */4'b0011:
                begin
						if (tick_en) begin
							case (IR[8:6]) //Replace din with the instruction memory
								3'b000: instruction_type = 2'd2;
								3'b001: instruction_type = 2'd1;
								3'b010: instruction_type = 2'd2;
								3'b011: instruction_type = 2'd1;
								3'b100: instruction_type = 2'd1;
								3'b101: instruction_type = 2'd2;
								3'b110: instruction_type = 2'd2;
								3'b111: instruction_type = 2'd2;
								default: instruction_type = 2'dx;
							endcase
							
							
							if (IR[8:6] == 3'b110) begin
								case(IR[5:3])
									3'b000: begin
										if (R0 == 16'd0) pc_next = pc_reg + branch_off;
									end
									3'b001: begin
										if (R1 == 16'd0) pc_next = pc_reg + branch_off;
									end
									3'b010: begin
										if (R2 == 16'd0) pc_next = pc_reg + branch_off;
									end
									3'b011: begin
										if (R3 == 16'd0) pc_next = pc_reg + branch_off;
									end
									3'b100: begin
										if (R4 == 16'd0) pc_next = pc_reg + branch_off;
									end
									3'b101: begin
										if (R5 == 16'd0) pc_next = pc_reg + branch_off;
									end
									3'b110: begin
										if (R6 == 16'd0) pc_next = pc_reg + branch_off;
									end
									3'b111: begin
										if (R7 == 16'd0) pc_next = pc_reg + branch_off;
									end
								endcase
							end
							
							if (~is_movi) begin
								cA = 1; //Open register A to write on
							end
	
							if (instruction_type == 2'd2) begin //For type 2 in tick 2 we just need to write the immediate value onto A reg
								bus_control = 4'd9;
								if (is_movi) begin //Last instruction, movi
										case(IR[5:3]) //Choosing the register to write the immediate value to
											3'b000: begin
												c0 = 1; //Activating the control signal for the corresponding reg
												end
											3'b001: c1 = 1;
											3'b010: c2 = 1;
											3'b011: c3 = 1;
											3'b100: c4 = 1;
											3'b101: c5 = 1;
											3'b110: c6 = 1;
											3'b111: c7 = 1;
										endcase
								end 
							end else begin
								bus_control = {1'b0, IR[5:3]}; //This is for the type 1, in the second tick we pick the Rx to be into A reg
								
							end
//							//If instruction type the +1 to move on to the next instruction
//							if (instruction_type == 2'd2) pc_next = pc_reg + 16'd1;
						 end  
					 end
					 
            
            /* Tick 4 */4'b0100:
                begin
						if (tick_en) begin
							case (IR[8:6]) //Replace din with the instruction memory
								3'b000: instruction_type = 2'd2;
								3'b001: instruction_type = 2'd1;
								3'b010: instruction_type = 2'd2;
								3'b011: instruction_type = 2'd1;
								3'b100: instruction_type = 2'd1;
								3'b101: instruction_type = 2'd2;
								3'b110: instruction_type = 2'd2;
								3'b111: instruction_type = 2'd2;
								default: instruction_type = 2'dx;
							endcase
							// TODO
							// Getting ALU_op
							case(IR[8:6])
									3'b001 : ALU_op = 3'b001;
									3'b010 : ALU_op = 3'b001;
									3'b011 : ALU_op = 3'b010;
									3'b100 : ALU_op = 3'b000;
									3'b101 : ALU_op = 3'b011;
									default : ALU_op = 3'b111;
							endcase
							
							if (~is_movi) begin
									cG = 1; //Open the G register
							end
							
							
							if (instruction_type == 2'd2) begin
									if (IR[8:6] == 3'b111) begin //Last instruction: idling
										bus_control = {1'b0 , IR[5:3]};
									end else begin
										bus_control = IR[5:3]; //If it's not the last instruction then we write the value of Rx to the bus									
									end
							
							end else begin
									bus_control = IR[2:0]; //In the third tick, we write the value Ry to the bus
									
							end
							
							//If instruction type the +1 to move on to the next instruction
							if (instruction_type == 2'd2) pc_next = pc_reg + 16'd1;
						end
					 end
            
				
            /* Tick 5 */4'b0101: //In the clock edge from tick 3 -> 4, the ALU_out gonna get updated onto the G reg output
                begin
                    // TODO
						 if (tick_en) begin 
						  
							if (IR[8:6] == 3'b111) begin //Last instruction: idling
									bus_control = {1'b0 , IR[5:3]};
							end else if (IR[8:6] == 3'd1 | IR[8:6] == 3'd2 | IR[8:6] == 3'd3 | IR[8:6] == 3'd4 | IR[8:6] == 3'd5) begin
									case(IR[5:3]) //Choosing the register to write the immediate value to
										3'd0: c0 = 1; //Activating the control signal for the corresponding reg to save the value onto the register
										3'd1: c1 = 1;
										3'd2: c2 = 1;
										3'd3: c3 = 1;
										3'd4: c4 = 1;
										3'd5: c5 = 1;
										3'd6: c6 = 1;
										3'd7: c7 = 1;
									endcase
									bus_control = 4'd8; //Select the output from G and place on the mux
	
							end
								pc_next = pc_reg + 16'd1;
						 end
					end 
            
            default:
                begin
                    // TODO
						  //DO NOTHING
//						  if (tick_en) begin
//								pc_next = pc_reg + 16'd1;
//						  end
                end

        endcase

    end
	 


endmodule


