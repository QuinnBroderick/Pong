module Vsync  #(parameter TICKS_PER_SECOND = 525)( 
	input logic clock50Mhz,
	input logic reset_n,
	input logic enable_n,
	output logic Vsync,
	output logic Vdisplay,
	output logic [9:0] row
	);

logic [9:0] tick;
logic tick_clear;


assign tick_clear = !((tick == TICKS_PER_SECOND - 1) && !enable_n);
Counter #(10) tick1(
	 .clock(clock50Mhz),
    .clear_n(tick_clear),
	 .reset_n(reset_n),
    .addby(1),
    .count(tick),
	 .enable_n(enable_n)
);
assign row = tick < 35 || tick >= 515 ? 1'b0 : tick - 35;
assign Vdisplay = tick < 35 || tick >= 515 ? 1'b0 : 1'b1;

assign Vsync  = (tick < 2) ? 1'b0 : 1'b1;



endmodule
