
// to be submitted or used, warning caused by this module is minimized so 
module proc_memory_top_level(
	input CLOCK_50,
	input [9:9] SW,
	input [0:0] KEY,
	output [9:0] LEDR,
	output [7:0] HEX4, HEX3, HEX2, HEX1, HEX0,
	output [6:0] HEX5
);

wire [15:0] bus_lines;
wire [3:0] tick;
wire [15:0]display;
wire [15:0] G, A;
wire [15:0] R0;
wire [8:0] IR;
wire [8:0] din_rom;
wire [15:0] PC;
wire rst_async = ~KEY[0];

reg [22:0] counter;
reg clk_10Hz = 0;
reg [1:0] rst_sync;
reg [31:0] address_sync; //An address is 16 bits

assign LEDR[9:0] = bus_lines [9:0];  
//assign LEDR[8:0] = din_rom [8:0];
//assign LEDR[9:0] = PC[9:0];
//assign LEDR[9:0] = address_sync[9:0];
//assign LEDR[8:0] = memory_sync_disp[8:0];


always @(posedge CLOCK_50) begin
		address_sync[31:16] <= PC;
		address_sync[15:0] <= address_sync[31:16];
	end

always @(posedge CLOCK_50 or posedge rst_async) begin
	if (rst_async) begin
		counter <= 0;
	end else begin
		if (counter == 2500000 - 1) begin
                counter  <= 0;
                clk_10Hz <= ~clk_10Hz; // toggle every 2.5M cycles
            end else begin
                counter <= counter + 23'd1;
            end
        end
    end

// async assert, sync deassert into the 10 Hz clock domain
	
	always @(posedge clk_10Hz or posedge rst_async) begin
		if (rst_async) begin
			rst_sync <= 2'b11;
		end else begin
			rst_sync[1] <= 0;
			rst_sync[0] <= rst_sync[1];
		end
	end
	wire rst = rst_sync[0];
	
	
proc_memory proc1(.clk(clk_10Hz), .rst(rst), .din(din_rom), .bus(bus_lines), .tick_en(SW[9]), .display(display), .PC(PC));
tick_FSM_mod tick1(.rst(rst), .clk(clk_10Hz), .enable(SW[9]), .tick(tick));
BCD tick_BCD(.data(tick), .X(HEX5));

BCD_signed instant1(
	.number(display),
	.num1(HEX4),
	.num2(HEX3),
	.num3(HEX2),
	.num4(HEX1),
	.num5(HEX0));

/////MONITORING OUTPUTS
//bcd bcd2(.in(PC[13:10]), .Hex(HEX0));
//bcd bcd3(.in(IR[5:3]), .Hex(HEX1));
//bcd bcd5(.in(IR[8:6]), .Hex(HEX2));
//bcd bcd4(.in(R0[3:0]), .Hex(HEX3));
//bcd bcd6(.in(bus_lines[3:0]), .Hex(HEX4));

rom rom1(
	.address(address_sync[15:0]),
	.clock(CLOCK_50),
	.q(din_rom)
	);

endmodule

