module Ball(
	 input logic [9:0] row,
	 input logic [9:0] column,
	 input logic [9:0] centerX,
	 input logic [9:0] centerY,
	 input logic [9:0] radius,
	 
	 output logic display_image
);

	logic signed  [10:0] distanceToX;
	logic signed  [10:0] distanceToY;
	logic [21:0] distanceSquared;
	
	assign distanceToX = $signed({1'b0, column}) - $signed({1'b0, centerX});
	assign distanceToY = $signed({1'b0, row}) - $signed({1'b0, centerY});
	
	assign distanceSquared = distanceToX * distanceToX + distanceToY * distanceToY;
	
	assign display_image = (distanceSquared <= radius*radius);

endmodule
