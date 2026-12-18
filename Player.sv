module Player(
	 input logic [9:0] row,
	 input logic [9:0] column,
	 input logic [9:0] topImage,
	 input logic [9:0] leftImage,
	 
	 output logic display_image
);
	 
	 assign display_image = (row >= topImage && row < topImage + 80 && column >= leftImage && column < leftImage + 10);
	 

endmodule
