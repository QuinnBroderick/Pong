module imagePos(
    input logic [15:0] rom,
	 input logic [9:0] row,
	 input logic [9:0] column,
	 input logic [9:0] topImage,
	 input logic [9:0] leftImage,
	 
	 output logic display_image,
    output logic [11:0] y
);
    assign y = rom[15:4];
	 
	 assign display_image = (row >= topImage && row < topImage + 170 && column >= leftImage && column < leftImage + 256);

endmodule
