module ClockDivider( 
	input logic clock,
	input logic reset_n,
	output logic halfClock
	);
	
Register #(1) reg1(
	.clock(clock),
	.reset_n(reset_n),
	.clear_n(1'b1),
	.d(~halfClock),
	.q(halfClock)
	);
	
endmodule