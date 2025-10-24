
module decoder(
    input [3:0] data,
    output [7:0] X,
	 input sign
);

assign X[0] = ~data[1] & ~data[3] & (data[0]^data[2]);
assign X[1] = ~data[3] & data[2] & (data[0]^data[1]);
assign X[2] = ~data[0] & data[1] & ~data[2] & ~data[3];
assign X[3] = ~data[3] & ((~data[0] &~data[1] & data[2]) | (data[0] & ~(data[1]^data[2])));
assign X[4] = data[0] | (data[2] & (~data[1] | data[3]));
assign X[5] = ~data[3] & ((~data[2] & (data[0] | data[1])) | (data[0] & data[1]));
assign X[6] = ~data[3] & ((~data[1] & ~data[2])| (data[0] & data[1] & data[2]));

assign X[7] = ~sign;

endmodule

	
