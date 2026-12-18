module updownadder #(parameter N = 4, parameter START_VALUE = 0)(
    input logic clock,
    input logic clear_n,
	 input logic reset_n,
	 input logic [N-1:0] addby,
	 input logic enable_n,
	 input logic direction,
	 output logic [N-1:0] count
);
logic [N-1:0] count_next;

assign count_next = !enable_n ? (direction ? count + addby : count - addby) : count;

Register #(.N(N), .START_VALUE(START_VALUE)) reg1(
    .clock(clock),
    .clear_n(clear_n),
	 .reset_n(reset_n),
    .d(count_next),
    .q(count)
);


endmodule