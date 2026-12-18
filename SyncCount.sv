module SyncCount(
	input logic clock50Mhz,
	input logic reset_n,
	input logic enable_n,
	output logic Hsync,
   output logic Vsync,
	output logic Hdisplay,
	output logic Vdisplay,
	output logic [9:0] column,
	output logic [9:0] row
); 

logic halfClock;

ClockDivider half(
	.clock(clock50Mhz),
	.reset_n(reset_n),
	.halfClock(halfClock)
);

logic fullcycle;

Hsync sync1(
	.clock50Mhz(halfClock),
	.reset_n(reset_n),
	.enable_n(enable_n),
	.Hsync(Hsync),
	.fullcycle(fullcycle),
	.Hdisplay(Hdisplay),
	.column(column)
);

Vsync sync2(
	.clock50Mhz(halfClock),
	.reset_n(reset_n),
	.enable_n(enable_n || fullcycle),
	.Vsync(Vsync),
	.Vdisplay(Vdisplay),
	.row(row)
);


endmodule