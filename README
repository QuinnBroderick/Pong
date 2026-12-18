# FPGA Pong

**Project Status: In Development — Working Prototype**

## Project Overview

I started this project toward the end of my Digital Logic Design course (ECE 272) at Oregon State University. I wanted to build on what I had learned throughout the term and apply it to a larger independent project.

The goal is to recreate the classic Pong game entirely in hardware using SystemVerilog and a DE10-Lite FPGA, rather than running the game as software on a processor.

I was able to get the basic functionality working within the first day of development. The project is still in its early stages, with several features and design improvements planned.

## Hardware and Tools

- **DE10-Lite FPGA development board**
- VGA monitor
- SystemVerilog
- Intel Quartus Prime
- ModelSim

## Current Functionality

- 640×480 VGA output at approximately 60 Hz.
- Two independently controlled paddles.
- Real-time ball movement.
- Basic paddle and wall collision detection.
- Paddle movement restricted by screen boundaries.
- Adjustable movement speed through parameterized timing logic.
- Hardware-generated graphics without a framebuffer.

The current version has been tested on physical FPGA hardware.

## How It Works

### VGA Controller

The VGA controller generates horizontal and vertical synchronization signals and tracks the current pixel coordinates. A clock divider converts the board's 50 MHz clock into a 25 MHz clock for VGA timing.

The paddles and ball are rendered by comparing the current pixel coordinates with the stored positions of each object. The ball is generated mathematically using the equation of a circle rather than storing an image in memory.

### Movement and Player Controls

The positions of the paddles and ball are stored using counters and registers. Each player has independent direction and movement-enable inputs.

A separate counter generates a movement-enable signal so that objects move at a reasonable speed rather than updating on every clock cycle.

### Collision Detection

Collision detection is divided into horizontal and vertical components. This allows the ball to reverse direction along one axis without unnecessarily changing its direction along the other.

Registers store the ball's horizontal and vertical directions between movement updates. Combinational logic determines whether a collision is occurring and calculates the next direction.

## Development Challenges

### Movement Timing

One of the first problems I encountered was that the ball moved too quickly and appeared to flicker on the display. I addressed this by adjusting the movement counter and restricting position updates to specific clock cycles.

I would like to improve this further by synchronizing position updates with the VGA frame timing.

### Screen Boundaries

Initially, the paddles could move outside the visible area of the screen. I added boundary checks to the movement logic to prevent this.

### Combinational vs. Sequential Logic

One of the more interesting challenges I encountered was implementing collision detection. My initial implementation had issues with the ball repeatedly reversing direction and bouncing along the wrong axis. 

Initially, I was only checking whether the ball was past the edge of the screen. This meant that the ball would reverse direction but still be past the edge, causing it to reverse again and become stuck.

I addressed this by separating horizontal and vertical collision detection, introducing registers to store the ball's previous direction, and checking whether the ball was traveling toward the boundary before reversing its direction. I also restricted direction changes to movement updates.

This allowed me to directly apply concepts from my Digital Logic Design course, particularly the relationship between combinational logic, sequential logic, and synchronous state updates.

Going forward, I want to improve the separation between combinational collision detection and sequential game-state updates. This project has helped me better understand when combinational logic is appropriate and when information needs to be stored and updated synchronously.

## Code Structure

| File | Purpose |
|---|---|
| `Display.sv` | Top-level display integration |
| `imageSync.sv` | Game logic, movement and object integration |
| `Ball.sv` | Mathematical rendering of the ball |
| `Player.sv` | Paddle rendering |
| `colisionDetection.sv` | Horizontal and vertical collision detection |
| `SyncCount.sv`, `Hsync.sv`, `Vsync.sv` | VGA synchronization and pixel tracking |
| `ClockDivider.sv` | Clock frequency division |
| `Register.sv`, `counter.sv`, `updownadder.sv` | Reusable digital logic components |
| `PongTestbench.sv` | Simulation and functional verification |
| `Pong.qpf`, `Pong.qsf` | Quartus project configuration and pin assignments |

## Future Development

- [ ] Refine sequential collision response.
- [ ] Improve movement synchronization with VGA frame timing.
- [ ] Implement player scoring.
- [ ] Reset the ball after a missed paddle.
- [ ] Implement a finite state machine for game management.
- [ ] Expand testbench coverage and verify edge cases.
- [ ] Add timing constraints and verify timing requirements.
- [ ] Improve code organization and documentation.

## What I Learned

This project has given me a better understanding of how individual digital logic components can be combined into a larger hardware system. It has also helped me develop experience with RTL design, hardware debugging, clock timing, and the relationship between SystemVerilog code and the physical circuitry synthesized onto an FPGA.

I intend to continue developing this project as I learn more about digital systems and FPGA design.
