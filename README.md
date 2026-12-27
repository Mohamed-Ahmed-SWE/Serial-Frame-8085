# Serial Frame Visualiser

A serial line sends its bits too fast to see. This 8085 assembly program sends one byte slowly, so you can follow every bit on the LEDs.

University team project for CET221 Computer Organization, December 2026.

![The frame for the letter A in the simulator](docs/images/frame-41h.png)

## What it does

- Sends a start bit, 8 data bits (lowest bit first), an even parity bit and a stop bit
- Shows the serial line on LED D0, and keeps LED D7 on while the frame is being sent
- Reads the bit time from memory, so you can change the speed without editing the program
- Saves the 11 values it sends in memory, so you can check the result

## The frame

| start | D0 to D7 | parity | stop |
|---|---|---|---|
| 0 | the byte, lowest bit first | makes the number of 1s even | 1 |

D7 stays on during the frame, so the port shows `80H` for a 0 and `81H` for a 1.

## Memory and port

| Address | Meaning |
|---|---|
| `8200H` | The byte to send |
| `8201H` | The bit time, in units of 0.1 s. `0AH` is about 1 second |
| `8210H` to `821AH` | The 11 values that were sent |
| Port `00H` | D0 is the serial line, D7 is on during the frame |

## How to run it

You need [GNUSim8085](https://gnusim8085.srid.ca/). The team used version 1.4.1.

1. Open `serial_frame.asm` and assemble it.
2. In the memory panel, put the byte in `8200H` and the bit time in `8201H`. The simulator uses decimal numbers: `8200H` is 33280, and `41H` is 65.
3. Run the program.
4. Read the result from `8210H` (33296).

## Test results

| Byte | Start | Data (D0 first) | Parity | Stop |
|---|---|---|---|---|
| `41H` (A) | 0 | 1000 0010 | 0 | 1 |
| `07H` | 0 | 1110 0000 | 1 | 1 |

Both bytes were run in GNUSim8085, and the saved values matched the table.

| Input and end of the program | Second test, `07H` |
|---|---|
| ![Input and final state](docs/images/input-and-stop.png) | ![The frame for 07H](docs/images/frame-07h.png) |

## How the delay works

The 8085 has no built-in timer, so the program waits in a loop. One pass takes 24 clock cycles and runs 12,500 times. That is 300,000 cycles, or 0.1 s at 3 MHz. In the simulator, the real time depends on the simulator's speed.

## Team

- Mohamed Ahmed
- Yousef Ahmed Maher
- Ahmed Mohamed Elsayed
- Ziad Ashraf Abdelfattah

## License

[MIT](LICENSE)
