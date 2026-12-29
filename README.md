# 2x2 Systolic MAC Array in Verilog

A 2x2 output-stationary systolic array that multiplies two 2x2 signed 8-bit matrices. I built it as a learning project to understand AI accelerator architecture: how data moves between processing elements, why the inputs are skewed, and what stays in place.

**Status:** simulated and checked by hand in Vivado. Not a finished accelerator, see [Limitations](#limitations).

## Result

Test data: A = [1 2; 3 4], B = [5 6; 7 8].

```
Result Matrix C:
[19, 22]
[43, 50]
```

This matches A x B. The last result is ready after 4 rising clock edges (3N-2 for an NxN array).

## How it works

```
                 b_col0          b_col1
                   |               |
                   v               v
  a_row0 --->  [ cell_00 ] ---> [ cell_01 ]
                   |               |
                   v               v
  a_row1 --->  [ cell_10 ] ---> [ cell_11 ]
```

- **A moves right, B moves down, C stays in place.** Each cell keeps one output element in `acc_out`. This is called output stationary. Google's TPU uses weight stationary instead, where B stays in the cells.
- **Each cell** (`mac_cell`) multiplies `a_in * b_in`, adds it to `acc_out`, and passes `a_in` and `b_in` on to its neighbours through registers. The registers are the one-clock delay between cells.
- **Skew:** row 1 of A and column 1 of B start one cycle after row 0 and column 0, so both values of each pair reach cell (i,j) on the same clock edge.

`mac_cell` on a rising clock edge:

| Condition | What happens |
|---|---|
| `reset = 1` | `a_out`, `b_out` and `acc_out` become 0 |
| `reset = 0`, `clear_acc = 1` | `acc_out = a_in * b_in` (old total discarded) |
| `reset = 0`, `clear_acc = 0` | `acc_out = acc_out + a_in * b_in` |

## Cycle trace

Inputs are applied on the falling edge and sampled on the next rising edge.

| Rising edge | Inputs (a_row0, a_row1, b_col0, b_col1) | c_00 | c_01 | c_10 | c_11 |
|---|---|---|---|---|---|
| 25 ns | 1, 0, 5, 0 | 5 | 0 | 0 | 0 |
| 35 ns | 2, 3, 7, 6 | 19 | 6 | 15 | 0 |
| 45 ns | 0, 4, 0, 8 | 19 | 22 | 43 | 18 |
| 55 ns | 0, 0, 0, 0 | 19 | 22 | 43 | 50 |

The full walkthrough, theory and self-check questions are in [`docs/2x2_systolic_MAC_array_notes.pdf`](docs/2x2_systolic_MAC_array_notes.pdf).

## Files

```
src/mac_cell.v          one multiply-accumulate cell
src/mac_array_2x2.v     2x2 array of mac_cell
tb/mac_array_2x2_tb.v   testbench (prints the result matrix)
sim/*.wcfg              Vivado waveform configuration
docs/                   study notes (PDF)
```

## Run it in Vivado

1. Create a new RTL project (any Artix-7 part is fine for simulation).
2. Add `src/mac_cell.v` and `src/mac_array_2x2.v` as design sources and `tb/mac_array_2x2_tb.v` as a simulation source.
3. Set `mac_array_2x2_tb` as the simulation top and run Behavioral Simulation. The result matrix prints in the Tcl console.

Built with Vivado 2024.2 and the Vivado simulator (xsim).

## Synthesis

Only a single `mac_cell` has been synthesized (target `xc7a35tcpg236-1`): 76 LUTs, 32 flip-flops and 0 DSPs, so Vivado built the 8x8 multiplier from LUTs. The full array has not been synthesized or implemented, so there are no timing or utilization results for it.

## Limitations

- The testbench prints the result but does not check it. It has no PASS or FAIL.
- `clear_acc` is never exercised, so running a second matrix back to back is untested.
- `acc_out` is 16 bits. Full-range int8 inputs can overflow it, and an NxN array needs about 16 + log2(N) bits.
- Ports are connected by position, not by name, so the order must match the port list.
- Fixed at 2x2, and the input skew is done by hand in the testbench.

## Next steps

- Self-checking testbench with random signed matrices compared against a reference.
- Named port connections and a parameterised NxN version using `generate`.
- A weight-stationary variant, to compare the two dataflows.

## Starting point and credits

I started from a provided starter design. In it the four cells were independent with `c_in` tied to 0, so it did not compute a matrix product. I changed it so that data passes between neighbouring cells, each cell accumulates its own result, and only 4 edge inputs are needed. The notes PDF lists the changes in section 6.
