module Counter #(parameter N = 4)(
    input logic clock,
    input logic clear_n,
	 input logic reset_n,
	 input logic [N-1:0] addby,
	 input logic enable_n,
	 output logic [N-1:0] count
);
logic [N-1:0] count_next;

assign count_next = !enable_n ? count + addby: count;

Register #(.N(N)) reg1(
    .clock(clock),
    .clear_n(clear_n),
	 .reset_n(reset_n),
    .d(count_next),
    .q(count)
);


endmodule