module Display (
    input logic clock50Mhz,
    input logic reset_n,
	 input logic enable_n,
	 input logic [1:0] player1,
	 input logic [1:0] player2,

    output logic Hsync,
    output logic Vsync,
    output logic [11:0] rgb_out
); 

logic [11:0] rgb;

logic Hdisplay;
logic Vdisplay;

logic [9:0] column;
logic [9:0] row;
logic display_image;


SyncCount place(
	.clock50Mhz(clock50Mhz),
	.reset_n(reset_n),
	.enable_n(enable_n),
	.Hsync(Hsync),
	.Vsync(Vsync),
	.Hdisplay(Hdisplay),
	.Vdisplay(Vdisplay),
	.column(column),
	.row(row)
);

imageSync image(
   .clock50Mhz(clock50Mhz),
	.player1Control(player1),
	.player2Control(player2),
	.reset_n(reset_n),
	.enable_n(enable_n),
	.column(column),
	.row(row),
	.rgb(rgb),
	.display_image(display_image)
);

assign rgb_out = Hdisplay && Vdisplay && (display_image) ? rgb :
							Hdisplay && Vdisplay ? 12'b000000000000:
							12'b000000000000;



endmodule

