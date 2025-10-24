module signed_shift(input_a, input_b, result);
    input  [15:0] input_a;
    input  [15:0] input_b;
    output reg [15:0] result;

    wire signed [15:0] signed_a = input_a;
    wire [15:0] abs_a = (signed_a < 0) ? -signed_a : signed_a; 
    integer i, j;

    reg [15:0] tmp, nxt;  // temporaries for shifts

    always @(*) begin
		result = 16'd0;
		tmp = 16'd0;
		i = 32'd0;
		j = 32'd0;
		nxt = 16'd0;

        if (signed_a > 0) begin
            // logical left by abs_a
            tmp = input_b;
            for (i = 0; i < 16; i = i + 1) begin
                if (i < abs_a) begin
                    // one 1-bit left shift step
                    for (j = 15; j >= 0; j = j - 1) begin
                        if (j == 0) nxt[j] = 1'b0;
                        else nxt[j] = tmp[j - 1];
                    end
                    tmp = nxt; // prepare for next step
                end
            end
            result = tmp;

        end else if (signed_a < 0) begin
            // logical right by abs_a
            tmp = input_b;
            for (i = 0; i < 16; i = i + 1) begin
                if (i < abs_a) begin
                    // one 1-bit right shift step
                    for (j = 0; j <= 15; j = j + 1) begin
                        if (j == 15) nxt[j] = 1'b0;
                        else nxt[j] = tmp[j + 1];
                    end
                    tmp = nxt;
                end
            end
            result = tmp;
        end
    end
endmodule
