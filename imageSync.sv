module imageSync #(parameter MOVE_TICKS = 2500000, 
							parameter [9:0] P1_START_Y = 200,
							 parameter [9:0] P2_START_Y = 200,
							 parameter [9:0] BALL_START_X = 320,
							 parameter [9:0] BALL_START_Y = 240,
							 parameter [9:0] p1leftImage = 20,
							 parameter [9:0] p2leftImage = 630,
							 parameter [9:0] ballR = 10,
							 parameter PLAYER_STEP = 3,
							 parameter PADDLE_HEIGHT = 80,
							 parameter SCREEN_HEIGHT = 480)(
	input logic reset_n,
	input logic enable_n,
	input logic [9:0] row,
	input logic [9:0] column,
	input logic clock50Mhz,
	input logic [1:0] player1Control,
	input logic [1:0] player2Control,
	
	output display_image,
	output [11:0] rgb
);

logic halfClock;


logic ballDirXCurr;
logic ballDirYCurr;
logic ballDirXPrev;
logic ballDirYPrev;

logic colisionX;
logic colisionY;

logic display_imageP1;
logic display_imageP2;
logic display_imageBall;

logic [9:0] p1topImage;
logic [9:0] p2topImage;
logic [9:0] ballX;
logic [9:0] ballY;

logic [23:0] tick;
logic updateSpeed;

assign rgb = 12'hFFF;
assign updateSpeed = (tick == MOVE_TICKS - 1);


assign display_image = display_imageP1 || display_imageP2 || display_imageBall;

Register #(1) BallDirX (
	.clock(halfClock),
	.reset_n(reset_n),
	.clear_n(1'b1),
	.d(ballDirXCurr),
	.q(ballDirXPrev)
);

Register #(1) BallDirY (
	.clock(halfClock),
	.reset_n(reset_n),
	.clear_n(1'b1),
	.d(ballDirYCurr),
	.q(ballDirYPrev)
);

assign ballDirYCurr = (colisionY && updateSpeed) ^ ballDirYPrev;
assign ballDirXCurr = (colisionX && updateSpeed) ^ ballDirXPrev;


colisionDetection col1(
	.p1leftImage(p1leftImage),
	.p2leftImage(p2leftImage),
	.p1topImage(p1topImage),
	.p2topImage(p2topImage),
	.ballX(ballX),
	.ballY(ballY),
	.ballR(ballR),
	.colisionX(colisionX),
	.colisionY(colisionY),
	.ballDirXPrev(ballDirXPrev),
	.ballDirYPrev(ballDirYPrev)
);	

Counter #(24) timer(
    .clock(halfClock),
    .clear_n(!updateSpeed),
    .reset_n(reset_n),
    .addby(1),
    .count(tick),
    .enable_n(1'b0)
);

updownadder #(10, P1_START_Y) vertialPosP1(
	 .clock(halfClock),
    .clear_n(1'b1),
	 .reset_n(reset_n),
    .addby(PLAYER_STEP),
	 .direction(player1Control[1]),
    .count(p1topImage),
	 .enable_n(!(player1Control[0] && ((player1Control[1] && p1topImage <= SCREEN_HEIGHT - PADDLE_HEIGHT - PLAYER_STEP) || (!player1Control[1] && p1topImage > PLAYER_STEP)) && updateSpeed))
);

updownadder #(10, P2_START_Y) vertialPosP2(
	 .clock(halfClock),
    .clear_n(1'b1),
	 .reset_n(reset_n),
    .addby(PLAYER_STEP),
	 .direction(player2Control[1]),
    .count(p2topImage),
	 .enable_n(!(player2Control[0] && ((player2Control[1] && p2topImage <= SCREEN_HEIGHT - PADDLE_HEIGHT - PLAYER_STEP) || (!player2Control[1] && p2topImage >= PLAYER_STEP)) && updateSpeed))
);

updownadder #(10, BALL_START_Y) vertialPosBall(
	 .clock(halfClock),
    .clear_n(1'b1),
	 .reset_n(reset_n),
    .addby(3),
	 .direction(ballDirYCurr),
    .count(ballY),
	 .enable_n(!updateSpeed)
);

updownadder #(10, BALL_START_X) HorzontalPosBall(
	 .clock(halfClock),
    .clear_n(1'b1),
	 .reset_n(reset_n),
    .addby(3),
	 .direction(ballDirXCurr),
    .count(ballX),
	 .enable_n(!updateSpeed)
);

ClockDivider half(
	.clock(clock50Mhz),
	.reset_n(reset_n),
	.halfClock(halfClock)
);

Player player1(
	.row(row),
	.column(column),
	.topImage(p1topImage),
	.leftImage(p1leftImage),
	.display_image(display_imageP1)
);

Player player2(
	.row(row),
	.column(column),
	.topImage(p2topImage),
	.leftImage(p2leftImage),
	.display_image(display_imageP2)
);

Ball ball1 (
	.row(row),
	.column(column),
	.centerX(ballX),
	.centerY(ballY),
	.radius(ballR),
	.display_image(display_imageBall)


);

endmodule