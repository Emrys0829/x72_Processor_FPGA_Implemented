`timescale 1ns/1ps
/*
Monash University ECE2072: Assignment 
This file contains a Verilog test bench to test the correctness of the individual 
    components used in the processor.

Please enter your student ID:
1. Jing Yuen Ng (35657774)
2. Emrys Pham (35124180)


//This testing is done sequentially (ie, testing 1 then testing 2 then testing 3, etc)
//This is because this is a simulation and we are not limited by our resources and timing
//Sequential testing is chosen also due to the fact that testbenching's purpose is to debug our components
//Hence, testing each components in sequence ease our effort to detect any defects in the components

*/


module components_tb;
    // Global clock
    reg clk;
    
    // Testing 1: Sign Extender
    wire [15:0] ext_out;
    reg [8:0] inputs_extender; 
    sign_extender s_ext(.in(inputs_extender),.ext(ext_out));
    reg [15:0] expected_out;
    integer errors_extender, count_extender; 
    reg testing1_finished;
    
    // Testing 2: TICK_FSM
    reg rst_FSM;
    reg enable_FSM;
    wire [3:0] out_FSM;
    reg [3:0] expected_FSM;
    integer error_FSM, count_FSM;
    reg testing2_finished;
    
    // Testing 3: Multiplexer
    reg [3:0] sel;
    wire [15:0] out_mux, expected_mux;
    integer error_mux, count_mux;
    reg testing3_finished;
    reg [15:0] reg_array [0:9];
    
    // Testing 4: ALU
    reg [31:0] input_ALU;
    reg [2:0] alu_op;
    wire [15:0] out_ALU;
    reg [15:0] expected_ALU;
    integer error_ALU, count_ALU;
	 reg [31:0] temp_ALU;
    reg testing4_finished;
	 reg signed [15:0] signed_a;
	 reg signed [15:0] signed_b;
	 reg [15:0] abs_a;
	 
	alu alu1(.input_a(input_ALU[15:0]),.input_b(input_ALU[31:16]), .alu_op(alu_op), .result(out_ALU));
    
		
    
    // Testing 5: Register
    reg rst_reg;
    reg r_in;
    reg [15:0] input_reg;
    wire [15:0] out_reg;
    reg [15:0] expected_reg;
    integer error_reg, count_reg;
    reg testing5_finished;

    // Test status flags
    reg extender_success, FSM_success, mux_success, alu_success, reg_success;
    
    // Loop variables
    integer i, j;
    
    // Instantiate modules
    tick_FSM instant1 (.rst(rst_FSM), .clk(clk), .enable(enable_FSM), .tick(out_FSM));
    
    multiplexer uut (
        .SignExtDin(reg_array[9]),
        .R0(reg_array[0]), .R1(reg_array[1]), .R2(reg_array[2]), .R3(reg_array[3]),
        .R4(reg_array[4]), .R5(reg_array[5]), .R6(reg_array[6]), .R7(reg_array[7]),
        .G(reg_array[8]), .sel(sel), .Bus(out_mux)
    );
    
    multiplexer_checking checking_module (
        .SignExtDin(reg_array[9]),
        .R0(reg_array[0]), .R1(reg_array[1]), .R2(reg_array[2]), .R3(reg_array[3]),
        .R4(reg_array[4]), .R5(reg_array[5]), .R6(reg_array[6]), .R7(reg_array[7]),
        .G(reg_array[8]), .sel(sel), .Bus(expected_mux)
    );
    
    register_n reg1(.data_in(input_reg), .r_in(r_in), .rst(rst_reg), .clk(clk), .Q(out_reg));

    // Single clock generation
    initial begin
        clk = 0;
		  end
		always begin
		
         #10 
			clk = ~clk;
    end

    initial begin
        // Initialize all variables
		  //extender 
        inputs_extender = 9'd0;
        expected_out = 16'd0;
        errors_extender = 0;
        count_extender = 9'd0;
        testing1_finished = 0;
        extender_success = 0;
        
		  //tick FSM
        rst_FSM = 0;
        enable_FSM = 1;
        expected_FSM = 4'b0000;
        error_FSM = 0;
        count_FSM = 0;
        testing2_finished = 0;
        FSM_success = 0;
        
		  //mux
        sel = 4'b0000;
        error_mux = 0;
        count_mux = 0;
        testing3_finished = 0;
        mux_success = 0;
        
        // Initialize register array
        for (i = 0; i < 10; i = i + 1) begin
            reg_array[i] = 16'h0;
        end
        
		  //ALU
        input_ALU = 32'd0;
        alu_op = 3'd0;
        expected_ALU = 16'd0;
        error_ALU = 0;
        count_ALU = 0;
        testing4_finished = 0;
        alu_success = 0;
        
		  //register
        rst_reg = 0;
        r_in = 1;
        input_reg = 16'b0;
        expected_reg = 16'b0;
        error_reg = 0;
        count_reg = 0;
        testing5_finished = 0;
        reg_success = 0;
        
        // Reset signals
        
        rst_FSM = 1;
        rst_reg = 1;
        #2;
        rst_FSM = 0;
        rst_reg = 0;
        
        $display("Starting all tests...");
    end

    //Test 1 : Sign extender
    always @(posedge clk) begin
        if (!testing1_finished) begin
            if (count_extender == 0) begin
                $display("=== Testing Sign Extender ===");
            end
            
            inputs_extender = count_extender[8:0];
            expected_out = $signed(inputs_extender);
            
            #2; 
            
            if (ext_out !== expected_out) begin
                errors_extender = errors_extender + 1;
                $display("Sign Extender Error: inputs = %9b, Expected: %16b, Got: %16b", 
                         inputs_extender, expected_out, ext_out);
            end
            
            count_extender = count_extender + 1;
            
            if (count_extender == 512) begin
                if (errors_extender == 0) begin
                    $display("Sign Extender: SUCCESS - All 512 tests passed");
                    extender_success = 1;
                end else begin
                    $display("Sign Extender: FAIL - %0d errors out of 512 tests", errors_extender);
                end
                testing1_finished = 1;
            end
        end
    end

    //Test 2 : tick_FSM
    always @(posedge clk) begin
		if (testing1_finished && ~testing2_finished) begin
        if (rst_FSM) begin
            expected_FSM <= 4'b0000;
        end else if (enable_FSM) begin
            if (count_FSM == 0) begin
                $display("=== Testing Tick FSM ===");
            end
            
            // Calculate expected value
            if (expected_FSM == 4'b1000) begin 
                expected_FSM <= 4'b0001;
            end else if (expected_FSM == 4'b0000) begin
                expected_FSM <= 4'b0001;
            end else begin
                expected_FSM <= expected_FSM << 1;
            end
        	end    
            #2;  //allow time to calculate the expected values

            
			if (out_FSM !== expected_FSM) begin
				 error_FSM = error_FSM + 1;
				 $display("FSM Error: Expected: %4b, Got: %4b", expected_FSM, out_FSM);

			end
            
         count_FSM = count_FSM + 1;
            
			// Test enable/disable and reset functionality
			if (count_FSM == 100) begin
				enable_FSM = 0;
				end
				
			if (count_FSM == 105) begin
				enable_FSM = 1;
				end
				
			if (count_FSM == 200) begin
				rst_FSM = 1;
				end
				
			if (count_FSM == 202) begin
				rst_FSM = 0;
				end
            
			if (count_FSM == 500) begin
				 if (error_FSM == 0) begin
					  $display("Tick FSM: SUCCESS - All tests passed");
					  FSM_success = 1;
				 end else begin
					  $display("Tick FSM: FAIL - %0d errors", error_FSM);
				 end
				 testing2_finished = 1;

            end
        end
    end

    // Test 3 : Multiplexer
    task generate_random_array;
        input integer cycle;
        integer seed;
        begin
            seed = 16'hABCD;
            for (j = 0; j < 10; j = j + 1) begin
                seed = seed ^ (seed << 3);
                seed = seed ^ (seed >> 5);
                seed = seed + cycle * 1234 + j * 567;
                reg_array[j] = seed[15:0];
            end
        end
    endtask

    always @(posedge clk) begin
        if (testing2_finished && !testing3_finished) begin
            if (count_mux == 0) begin
                $display("=== Testing Multiplexer ===");
            end
            
            generate_random_array(count_mux);
            sel = count_mux[3:0]; //update the sel pin based on the current count_mux
            
            #2; // Allow for propagation
            
            if (out_mux !== expected_mux) begin
                error_mux = error_mux + 1;
                $display("Mux Error: sel=%4b, Expected: %16b, Got: %16b", 
                         sel, expected_mux, out_mux);
            end
            
            count_mux = count_mux + 1;
            
            if (count_mux == 160) begin    //cycle through all the select pins 10 times
                if (error_mux == 0) begin
                    $display("Multiplexer: SUCCESS - All 160 tests passed");
                    mux_success = 1;
                end else begin
                    $display("Multiplexer: FAIL - %0d errors", error_mux);
                end
                testing3_finished = 1;
            end
        end
    end

    //Test 4 : ALU
	 
	 //function to generate pseudorandom 32 bits number for each cycle of checking
    task automatic set_operands_for_cycle;
		input integer cycle;
		integer seed;
		begin
			seed = 32'h467FAB0D; // some random number
			if (cycle < 989) begin
				// random a,b pair
				seed = seed ^ (seed << 3);
				seed = seed ^ (seed >> 5);
				seed = seed + cycle * 1234;
		
				// Mirror into signed_a/b for THIS cycle
				input_ALU = seed;
				signed_a = input_ALU[15:0];
				signed_b = input_ALU[31:16];
			end else begin
				// boundary vectors for THIS cycle
				case (cycle[9:0])
					10'd989: begin signed_a = 16'b1000_0000_0000_0000; signed_b = 16'b0111_1111_1111_1111; end //Basically testing two input -32768 and 32767
					10'd990: begin signed_a = 16'b0111_1111_1111_1111; signed_b = 16'b0111_1111_1111_1111; end
					10'd991: begin signed_a = 16'b1000_0000_0000_0000; signed_b = 16'b1000_0000_0000_0000; end
					10'd992: begin signed_a = 16'b1000_0000_0000_0000; signed_b = 16'b0111_1111_1111_1111; end
					10'd993: begin signed_a = 16'b0111_1111_1111_1111; signed_b = 16'b0111_1111_1111_1111; end
					10'd994: begin signed_a = 16'b1000_0000_0000_0000; signed_b = 16'b1000_0000_0000_0000; end
					10'd995: begin signed_a = 16'b1000_0000_0000_0000; signed_b = 16'b0111_1111_1111_1111; end
					10'd996: begin signed_a = 16'b0111_1111_1111_1111; signed_b = 16'b1000_0000_0000_0000; end
					10'd997: begin signed_a = 16'b0111_1111_1111_1111; signed_b = 16'b0111_1111_1111_1111; end
					10'd998: begin signed_a = 16'b0111_1111_1111_1111; signed_b = 16'b1000_0000_0000_0000; end
					10'd999: begin signed_a = 16'b1000_0000_0000_0000; signed_b = 16'b1000_0000_0000_0000; end
					default: begin signed_a = input_ALU[15:0]; signed_b = input_ALU[31:16]; end
				endcase
		
				// Pack AFTER choosing signed_a/b so ALU sees THIS cycle
				input_ALU[15:0]  = signed_a;
				input_ALU[31:16] = signed_b;
			end
		end
	 endtask
	 
	 
    always @(posedge clk) begin
			temp_ALU = 32'd0;
		
        if (testing3_finished && !testing4_finished) begin
            if (count_ALU == 0) begin
                $display("=== Testing ALU ===");
            end
            
            set_operands_for_cycle(count_ALU); //generate inputs 
				
				
				if (count_ALU < 989) begin
					temp_ALU = count_ALU % 4; // Test all 4 operations
					alu_op = temp_ALU[2:0];
				end else if (count_ALU < 992) begin
					alu_op = 3'b000;
				end else if (count_ALU < 995) begin
					alu_op = 3'b001;
				end else if (count_ALU < 997) begin
					alu_op = 3'b010;
				end else if (count_ALU < 1000) begin
					alu_op = 3'b011;
				end
				
				//alu_op = count_ALU % 4;
            
            #1; // Allow for propagation
            
				abs_a = (signed_a < 0) ? -signed_a : signed_a;
				
				case(alu_op)
					3'b000: expected_ALU = signed_a * signed_b;
					3'b001: expected_ALU = signed_a + signed_b;
					3'b010: expected_ALU = signed_a - signed_b;
					3'b011: expected_ALU = (signed_a < 0) ? signed_b >> abs_a : signed_b << abs_a;
					default: expected_ALU = 16'bx;
				endcase
				
				#2;  //time for calculation
            
            if (out_ALU !== expected_ALU) begin
                error_ALU = error_ALU + 1;
                $display("ALU Error: op=%3b, a=%16b, b=%16b, Expected: %16b, Got: %16b",
                         alu_op, input_ALU[15:0], input_ALU[31:16], expected_ALU, out_ALU);
            end
            
            count_ALU = count_ALU + 1;
            
            if (count_ALU == 1000) begin // Test for 1000 times
                if (error_ALU == 0) begin
                    $display("ALU: SUCCESS - All 1000 tests passed");
                    alu_success = 1;
                end else begin
                    $display("ALU: FAIL - %0d errors", error_ALU);
                end
                testing4_finished = 1;

            end
        end
    end

    //Test 5 : Register
    task generate_random_16bits;
        input integer cycle;
        integer seed;
        begin
            seed = 16'h5FAD;  //some random number
            seed = seed ^ (seed << 3);
            seed = seed ^ (seed >> 5);
            seed = seed + cycle * 1234;
            input_reg = seed[15:0];
        end
    endtask

    always @(posedge clk) begin
		if (testing4_finished && !testing5_finished) begin
		

		  #1;
        if (rst_reg) begin
            expected_reg <= 16'h0;
        end else begin
            if (count_reg == 0) begin
                $display("=== Testing Register ===");
            end
            
            if (r_in) begin
                expected_reg <= input_reg;
            end
			end
            
			#2; // Allow for propagation
			
			if (out_reg !== expected_reg) begin
				 error_reg = error_reg + 1;
				 $display("Register Error: Expected: %16b, Got: %16b", expected_reg, out_reg);
			end
			
			count_reg = count_reg + 1;
			
			generate_random_16bits(count_reg);    //generate the random inputs for next cycle of testing
			
			// Test r_in and reset pin
			if (count_reg == 100) begin
				r_in = 0;
				end
				
			if (count_reg == 105) begin
				r_in = 1;
				end
				
			if (count_reg == 200) begin
				rst_reg = 1;
				end
				
			if (count_reg == 202) begin
				rst_reg = 0;
				end
            
			if (count_reg == 500) begin
				 if (error_reg == 0) begin
					  $display("Register: SUCCESS - All tests passed");
					  reg_success = 1;
				 end else begin
					  $display("Register: FAIL - %0d errors", error_reg);
				 end
				 testing5_finished = 1;
            end
				
        end
    end

    // ==================== FINAL SUMMARY ====================
    always @(posedge clk) begin
        if (testing1_finished && testing2_finished && testing3_finished && 
            testing4_finished && testing5_finished) begin
            
            #10; // Small delay for final outputs
            
            $display("=======================================");
            $display("            FINAL TEST SUMMARY          ");
            $display("=======================================");
            $display("Test 1 (Sign Extender) : %s", extender_success ? "SUCCESS" : "FAIL");
            $display("Test 2 (Tick FSM)      : %s", FSM_success ? "SUCCESS" : "FAIL");
            $display("Test 3 (Multiplexer)   : %s", mux_success ? "SUCCESS" : "FAIL");
            $display("Test 4 (ALU)           : %s", alu_success ? "SUCCESS" : "FAIL");
            $display("Test 5 (Register)      : %s", reg_success ? "SUCCESS" : "FAIL");
            $display("=======================================");
            
				$stop;
        end
    end
endmodule
