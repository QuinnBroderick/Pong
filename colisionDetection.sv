module colisionDetection(
	input logic [9:0] p1leftImage,
	input logic [9:0] p1topImage,
	input logic [9:0] p2leftImage,
	input logic [9:0] p2topImage,
	input logic [9:0] ballX,
	input logic [9:0] ballY,
	input logic [9:0] ballR,
	input logic ballDirXPrev,
	input logic ballDirYPrev,
	
	output logic colisionX,
	output logic colisionY
);		

logic p1YinRange;
logic p2YinRange;
logic p1XinRange;
logic p2XinRange;

logic ballHitTop;
logic ballHitBottem;
logic ballHitRight;
logic ballHitLeft;


assign p1YinRange = (ballY + ballR >= p1topImage) &&
							(ballY <= p1topImage + 80 + ballR);
assign p2YinRange = (ballY + ballR >= p2topImage) &&
							(ballY <= p2topImage + 80 + ballR);
assign p1XinRange = ballX <= p1leftImage + ballR + 10;
assign p2XinRange = ballX + ballR >= p2leftImage;		

assign ballHitTop = ballY <= ballR;
assign ballHitBottem = ballY + ballR >= 480;
assign ballHitRight = ballX + ballR >= 640;
assign ballHitLeft = ballX <= ballR;


assign colisionX = (p2YinRange && p2XinRange && ballDirXPrev) || (p1YinRange && p1XinRange && !ballDirXPrev) || (ballHitRight && ballDirXPrev) || (ballHitLeft && !ballDirXPrev);
assign colisionY = (ballHitTop && !ballDirYPrev) || (ballHitBottem && ballDirYPrev);
	
						
						
endmodule