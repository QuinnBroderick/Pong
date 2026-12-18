module Hsync  #(parameter TICKS_PER_SECOND = 800)( 
	input logic clock50Mhz,
	input logic reset_n,
	input logic enable_n,
	output logic Hsync,
	output logic fullcycle,
	output logic Hdisplay,
	output logic [9:0] column
	);

logic [9:0] tick;
logic tick_clear;

assign tick_clear = !(tick == TICKS_PER_SECOND - 1);
Counter #(10) tick1(
	 .clock(clock50Mhz),
    .clear_n(tick_clear),
	 .reset_n(reset_n),
    .addby(1),
    .count(tick),
	 .enable_n(enable_n)
);
assign column = (tick < 144) || (tick >= 784) ? 1'b0 : tick - 144;

assign Hdisplay = (tick < 144) || (tick >= 784) ? 1'b0 : 1'b1;

assign fullcycle = tick == 799 ? 1'b0 : 1'b1;
assign Hsync  = (tick < 96) ? 1'b0 : 1'b1;



endmodule
