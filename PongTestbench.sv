/*
 * FPGA Pong - imageSync testbench
 * Tests rendering, reset, player controls, movement and vertical bounces.
 * Assumes the imageSync interface and internal position names shown so far.
 */
`timescale 1ps/1ps

module PongTestbench();
    localparam MOVE_TICKS = 32;
    localparam MAX_ERRORS = 20;
    localparam TEST_SIDE_BOUNCES = 1; // Set to 0 once side walls become goals.

    logic clock50Mhz = 0;
    logic reset_n;
    logic [1:0] player1Control, player2Control;
    logic [9:0] row, column;
    logic display_image;
    logic [11:0] rgb;
    int errors = 0;

    always #1 clock50Mhz = ~clock50Mhz;

    imageSync #(.MOVE_TICKS(MOVE_TICKS)) dut (
        .clock50Mhz(clock50Mhz),
        .reset_n(reset_n),
        .enable_n(1'b0),
        .row(row),
        .column(column),
        .player1Control(player1Control),
        .player2Control(player2Control),
        .display_image(display_image),
        .rgb(rgb)
    );

    task check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            errors++;
            $display("FAIL @ %0t: %s", $time, message);
            if (errors >= MAX_ERRORS)
                $fatal(1, "Maximum errors reached");
        end
    endtask

    task reset();
        reset_n = 0;
        player1Control = 2'b00;
        player2Control = 2'b00;
        row = 0;
        column = 0;
        repeat (8) @(negedge clock50Mhz);
        reset_n = 1;
    endtask

    // One movement period = MOVE_TICKS cycles of the 25 MHz clock.
    // Sample at a falling 50 MHz edge, after the register updates.
    task waitUpdates(input int updates);
        repeat (2 * MOVE_TICKS * updates) @(negedge clock50Mhz);
    endtask

    task validatePixel(input int y, input int x, input logic expected);
        row = y;
        column = x;
        #1;
        check(display_image === expected,
              $sformatf("Pixel (%0d,%0d): expected display=%b, got %b",
                        x, y, expected, display_image));
        if (expected)
            check(rgb === 12'hFFF,
                  $sformatf("Pixel (%0d,%0d): expected white, got %h",
                            x, y, rgb));
        // rgb may be white even outside objects: Display handles blanking.
    endtask

    task validateReset();
        reset();
        $display("Testing reset...");
        check(dut.p1topImage === 10'd200, "P1 should start at Y=200");
        check(dut.p2topImage === 10'd200, "P2 should start at Y=200");
        check(dut.p1leftImage === 10'd0, "P1 should start at X=0");
        check(dut.p2leftImage === 10'd630, "P2 should start at X=630");
        check(dut.ballX === 10'd320, "Ball should start at X=320");
        check(dut.ballY === 10'd240, "Ball should start at Y=240");
        check(dut.ballR === 10'd5, "Ball radius should be 5");
        check(!$isunknown(dut.ballDirX), "Ball X direction is unknown after reset");
        check(!$isunknown(dut.ballDirY), "Ball Y direction is unknown after reset");
        $display("Reset: P1=%0d P2=%0d Ball=(%0d,%0d) Dir=%b,%b",
                 dut.p1topImage, dut.p2topImage, dut.ballX, dut.ballY,
                 dut.ballDirX, dut.ballDirY);
    endtask

    task validateObjects();
        reset();
        $display("Testing object rendering...");
        // These tests finish before the first movement update.
        validatePixel(200,   0, 1); // P1 first pixel
        validatePixel(279,   9, 1); // P1 last pixel
        validatePixel(199,   0, 0); // above P1
        validatePixel(280,   0, 0); // below P1
        validatePixel(240,  10, 0); // beside P1
        validatePixel(200, 630, 1); // P2 first pixel
        validatePixel(279, 639, 1); // P2 last pixel
        validatePixel(199, 630, 0); // above P2
        validatePixel(280, 639, 0); // below P2
        validatePixel(240, 629, 0); // beside P2
        validatePixel(240, 320, 1); // ball center
        validatePixel(240, 315, 1); // radius left
        validatePixel(240, 325, 1); // radius right
        validatePixel(235, 320, 1); // radius top
        validatePixel(245, 320, 1); // radius bottom
        validatePixel(244, 323, 1); // 3^2 + 4^2 = 25
        validatePixel(244, 324, 0); // outside circle
        validatePixel(240, 326, 0); // outside circle
        validatePixel(100, 100, 0); // empty background
    endtask

    task validatePlayers();
        int p1, p2;
        reset();
        $display("Testing independent player controls...");
        p1 = dut.p1topImage;
        p2 = dut.p2topImage;
        waitUpdates(8);
        check(dut.p1topImage == p1, "P1 moved without input");
        check(dut.p2topImage == p2, "P2 moved without input");

        player1Control = 2'b11; // enabled, increment (down)
        waitUpdates(8);
        check(dut.p1topImage > p1, "P1 did not move down");
        check(dut.p2topImage == p2, "P2 moved when only P1 was enabled");
        p1 = dut.p1topImage;
        player1Control = 2'b01; // enabled, decrement (up)
        waitUpdates(8);
        check(dut.p1topImage < p1, "P1 did not move up");
        p1 = dut.p1topImage;

        player1Control = 2'b00;
        player2Control = 2'b11;
        waitUpdates(8);
        check(dut.p2topImage > p2, "P2 did not move down");
        check(dut.p1topImage == p1, "P1 moved when only P2 was enabled");
        p2 = dut.p2topImage;
        player2Control = 2'b01;
        waitUpdates(8);
        check(dut.p2topImage < p2, "P2 did not move up");
        player2Control = 2'b00;
    endtask

    task validatePlayerLimits();
        reset();
        $display("Testing paddle boundaries...");
        player1Control = 2'b01;
        player2Control = 2'b11;
        waitUpdates(450);
        check(dut.p1topImage == 0, "P1 failed to stop at top (0)");
        check(dut.p2topImage == 400, "P2 failed to stop at bottom (400)");
        player1Control = 2'b11;
        player2Control = 2'b01;
        waitUpdates(450);
        check(dut.p1topImage == 400, "P1 failed to stop at bottom (400)");
        check(dut.p2topImage == 0, "P2 failed to stop at top (0)");
        player1Control = 2'b00;
        player2Control = 2'b00;
    endtask

    task validateBall();
        int oldX, oldY;
        reset();
        $display("Testing ball movement...");
        oldX = dut.ballX;
        oldY = dut.ballY;
        waitUpdates(8);
        check(dut.ballX != oldX, "Ball X did not change");
        check(dut.ballY != oldY, "Ball Y did not change");
        check(!$isunknown(dut.ballDirX), "Ball X direction is unknown");
        check(!$isunknown(dut.ballDirY), "Ball Y direction is unknown");
        $display("Ball moved from (%0d,%0d) to (%0d,%0d)",
                 oldX, oldY, dut.ballX, dut.ballY);
    endtask

    task validateBounces();
        int oldY, newY, deltaY, previousDeltaY;
        bit topBounce, bottomBounce;
        reset();
        $display("Testing vertical wall bounces...");
        previousDeltaY = 0;
        topBounce = 0;
        bottomBounce = 0;
        oldY = dut.ballY;
        // Enough updates to reach both walls at one pixel per update.
        for (int i = 0; i < 1200; i++) begin
            waitUpdates(1);
            if ($isunknown(dut.ballY)) begin
                check(0, "Ball Y became unknown during movement");
                return;
            end
            newY = dut.ballY;
            if (newY < 0 || newY >= 480) begin
                check(0, $sformatf("Ball escaped screen: Y=%0d", newY));
                return;
            end
            deltaY = newY - oldY;
            // Ignore cycles where the ball does not move.
            if (deltaY != 0) begin
                if (previousDeltaY < 0 && deltaY > 0 && oldY <= 10) begin
                    if (!topBounce) $display("Top bounce: Y=%0d", oldY);
                    topBounce = 1;
                end
                if (previousDeltaY > 0 && deltaY < 0 && oldY >= 470) begin
                    if (!bottomBounce) $display("Bottom bounce: Y=%0d", oldY);
                    bottomBounce = 1;
                end
                previousDeltaY = deltaY;
            end
            oldY = newY;
            if (topBounce && bottomBounce) break;
        end
        check(topBounce, "No top-wall bounce detected");
        check(bottomBounce, "No bottom-wall bounce detected");
    endtask

    task validateHorizontalBounces();
        int oldX, newX, deltaX, previousDeltaX;
        bit leftBounce, rightBounce;
        reset();
        $display("Testing horizontal bounces (paddles or side walls)...");
        previousDeltaX = 0;
        leftBounce = 0;
        rightBounce = 0;
        oldX = dut.ballX;
        for (int i = 0; i < 1500; i++) begin
            waitUpdates(1);
            if ($isunknown(dut.ballX)) begin
                check(0, "Ball X became unknown during movement");
                return;
            end
            newX = dut.ballX;
            if (newX < 0 || newX >= 640) begin
                check(0, $sformatf("Ball escaped screen: X=%0d", newX));
                return;
            end
            deltaX = newX - oldX;
            if (deltaX != 0) begin
                if (previousDeltaX < 0 && deltaX > 0 && oldX <= 20) begin
                    if (!leftBounce) $display("Left bounce: X=%0d", oldX);
                    leftBounce = 1;
                end
                if (previousDeltaX > 0 && deltaX < 0 && oldX >= 619) begin
                    if (!rightBounce) $display("Right bounce: X=%0d", oldX);
                    rightBounce = 1;
                end
                previousDeltaX = deltaX;
            end
            oldX = newX;
            if (leftBounce && rightBounce) break;
        end
        check(leftBounce, "No left-side bounce detected");
        check(rightBounce, "No right-side bounce detected");
    endtask

    initial begin
        validateReset();
        validateObjects();
        validatePlayers();
        validateBall();
        validatePlayerLimits();
        validateBounces();
        if (TEST_SIDE_BOUNCES) validateHorizontalBounces();
        if (errors == 0)
            $display("PASS: All Pong tests passed!");
        else
            $fatal(1, "Pong testbench finished with %0d errors", errors);
        $finish;
    end
endmodule
