//module BCD_signed(
//	input [15:0] number,
//	output [7:0] num1,num2,num3,num4,num5);
//	
//	wire [15:0] digit1st,digit2nd,digit3rd,digit4th,digit5th;
//	
//	wire [15:0] numer2,numer3,numer4;
//	
//	wire [13:0] out1,out2,out3,out4;
//	
//	wire positive;
//	
//divider div1(
//	.denom(14'd10000),
//	.numer(number),
//	.quotient(digit1st),
//	.remain(out1));
//	
//assign numer2 = {{2{out1[13]}},out1};
//
//divider div2(
//	.denom(10'd1000),
//	.numer(numer2),
//	.quotient(digit2nd),
//	.remain(out2));
//
//assign numer3 = {{2{out2[13]}},out2};
//
//divider div3(
//	.denom(7'd100),
//	.numer(numer3),
//	.quotient(digit3rd),
//	.remain(out3));
//
//assign numer4 = {{2{out3[13]}},out3};
//
//divider div4(
//	.denom(4'd10),
//	.numer(numer4),
//	.quotient(digit4th),
//	.remain(out4));
//	
//assign digit5th = {{2{out4[13]}},out4};
//
//decoder instant1(
//	.data(digit1st),
//	.out(num1),
//	.sign(number[15]));
//	
//decoder instant2(
//	.data(digit2nd),
//	.out(num2),
//	.sign(number[15]));
//	
//decoder instant3(
//	.data(digit3rd),
//	.out(num3),
//	.sign(number[15]));
//	
//decoder instant4(
//	.data(digit4th),
//	.out(num4),
//	.sign(number[15]));
//
//decoder instant5(
//	.data(digit5th),
//	.out(num5),
//	.sign(number[15]));
//
//	endmodule
//	
//

module BCD_signed(
    input [15:0] number,
    output [7:0] num1,num2,num3,num4,num5);
    
    wire [15:0] abs_number;
    wire [15:0] digit1st,digit2nd,digit3rd,digit4th,digit5th;
    wire [15:0] numer2,numer3,numer4;
    wire [13:0] out1,out2,out3,out4;
	 wire [3:0] in1, in2,in3,in4,in5;
	 
	 
    // Proper 2's complement absolute value conversion
    wire [15:0] twos_complement_abs;
    assign twos_complement_abs = (~number) + 1'b1;
    assign abs_number = (number[15]) ? twos_complement_abs : number;
	 
	 
    
divider2  #(.DENOM(14'd10000)) div1(
    .numer(abs_number),  // Use absolute value
    .quotient(digit1st),
    .remain(out1));
    
assign numer2 = {2'b00, out1};  // No sign extension needed for absolute value

divider2   #(.DENOM(14'd1000)) div2(
    .numer(numer2),
    .quotient(digit2nd),
    .remain(out2));

assign numer3 = {2'b00, out2};

divider2  #(.DENOM(14'd100)) div3(
    .numer(numer3),
    .quotient(digit3rd),
    .remain(out3));

assign numer4 = {2'b00 , out3};

divider2  #(.DENOM(14'd10)) div4(
    .numer(numer4),
    .quotient(digit4th),
    .remain(out4));
    
assign digit5th = {2'b00, out4} ;

// Pass the original sign to decoders
decoder instant1(
    .data(digit1st[3:0]),
    .X(num1),
    .sign(number[15]));
    
decoder instant2(
    .data(digit2nd[3:0]),
    .X(num2),
    .sign(number[15]));
    
decoder instant3(
    .data(digit3rd[3:0]),
    .X(num3),
    .sign(number[15]));
    
decoder instant4(
    .data(digit4th[3:0]),
    .X(num4),
    .sign(number[15]));

decoder instant5(
    .data(digit5th[3:0]),
    .X(num5),
    .sign(number[15]));

endmodule



	