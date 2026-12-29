# Train Station Digital Control and Locking System

A Verilog-based digital control system for managing train arrivals, departures, platform allocation, route control, and braking-time calculations at a railway station.

This project was developed for the **Digital Logic Laboratory – Fall 1405 (2026)**. It applies combinational and sequential digital design concepts, including structural gate-level implementation, adders, multiplexers, counters, registers, and finite state machines.

> **Development status:** The repository contains the main Verilog modules for the proposed system. The top-level integration, testbench, and final simulation verification are not included in this repository snapshot. Some source-level issues also remain to be resolved before compilation and hardware validation.

---

## Table of Contents

- [Project Overview](#project-overview)
- [System Requirements and Assumptions](#system-requirements-and-assumptions)
- [Architecture](#architecture)
- [Finite State Machine](#finite-state-machine)
- [Braking-Time Calculator](#braking-time-calculator)
- [Timer Design](#timer-design)
- [Display and LED Control](#display-and-led-control)
- [Repository Structure](#repository-structure)
- [Module Description](#module-description)
- [Implementation Notes](#implementation-notes)
- [Current Limitations and Next Steps](#current-limitations-and-next-steps)

---

## Project Overview

The system models a railway station with:

- Four passenger platforms with different priorities.
- Two station entrances: East and West.
- Six track switches used for route configuration.
- Train identifiers ranging from 1 to 9.
- Arrival and departure request handling.
- Route locking during train operations.
- Minimum train waiting-time management.
- Braking-time calculation when all platforms are occupied.
- A four-character seven-segment display.
- LEDs for representing switch configurations, movement permissions, and error conditions.

The controller processes one request at a time. While an operation is being processed, new requests are not accepted until the current operation finishes.

The main objective is to coordinate platform allocation, route configuration, train movement, and timing while preventing conflicting operations.

## System Requirements and Assumptions

### Train information

Each train is represented by the following information:

| Input | Width | Description |
|---|---:|---|
| `train_id` | 4 bits | Train identifier, from 1 to 9 |
| `direction` | 1 bit | Direction of movement |
| `speed_k` | 2 bits | Encoded train speed |
| `distance` | 3 bits | Distance to the station, in kilometres |
| `train_type` | 1 bit | Train classification used by the emergency-crossing logic |

The speed encoding is:

| `speed_k` | Speed |
|---|---:|
| `00` | 10 m/s |
| `01` | 20 m/s |
| `10` | 40 m/s |
| `11` | 80 m/s |

### Control commands

The FSM defines three command values:

| Command | Binary encoding | Purpose |
|---|---|---|
| Reset | `001` | Reset station state |
| Arrival | `010` | Request train entry |
| Departure | `100` | Request train departure |

Train information is stored in internal registers when a request is accepted, preventing subsequent changes to the external inputs from modifying the stored request data.

### Platform allocation

The station has four platforms, represented by a 16-bit register:

- `platform[3:0]`: Platform 1
- `platform[7:4]`: Platform 2
- `platform[11:8]`: Platform 3
- `platform[15:12]`: Platform 4

Each four-bit field stores the identifier of the train assigned to that platform. A value of zero represents an empty platform.

The allocation logic checks the platforms in priority order, beginning with Platform 1.

### Train waiting times

The current FSM implementation assigns individual minimum waiting times to the nine train identifiers:

| Train ID | Minimum waiting time |
|---:|---:|
| 1 | 10 seconds |
| 2 | 5 seconds |
| 3 | 7 seconds |
| 4 | 15 seconds |
| 5 | 3 seconds |
| 6 | 10 seconds |
| 7 | 8 seconds |
| 8 | 6 seconds |
| 9 | 4 seconds |

These values are implementation-specific choices in the current design.

---

## Architecture

The system is organized into several functional modules.

| Module | Responsibility |
|---|---|
| `fsm` | Main station controller and request management |
| `set_outputs` | Generates display and LED outputs based on the FSM state |
| `braking_time_calculator` | Calculates the remaining time until braking must begin |
| `freq_devider` | Generates a one-hertz clock from the FPGA clock |
| `timer` | Controls timed operations |
| `counter` | Implements the five-bit counter using JK flip-flops |
| `JK_Flip_Flop` | Stores individual counter bits |
| `half_adder` | Implements a one-bit half adder |
| `full_adder` | Implements a one-bit full adder |
| `binary_to_bcd` | Converts binary values into BCD digits |
| `error_display_toggle` | Alternates between two error-display patterns |

The `fsm` module instantiates the main functional modules and coordinates their operation.

### High-level architecture

```text
                    External Inputs
             (Train ID, Direction, Speed,
                Distance, Train Type)
                         |
                         v
                  +-------------+
                  |     FSM     |
                  |             |
                  |  Registers  |
                  |  State Logic|
                  +-------------+
                    |         |
          +---------+         +----------------+
          |                                  |
          v                                  v
+---------------------+             +------------------+
| Braking-Time        |             | Timer Instances  |
| Calculator          |             |                  |
|                     |             | Display Timer    |
| X Calculator        |             | Train Timers     |
| Q Calculator        |             +------------------+
| V Calculator        |                      ^
| T Calculator        |                      |
+---------------------+               +-------------+
          |                           | Frequency   |
          |                           | Divider     |
          v                           +-------------+
+---------------------+
| Binary-to-BCD       |
| Converter           |
+---------------------+

          FSM State and Stored Data
                    |
                    v
          +-------------------+
          |   Output Setter   |
          +-------------------+
               |         |
               v         v
          Seven-Segment   LEDs
            Display
```

*This diagram illustrates the intended functional organization of the modules, rather than a verified synthesis-level netlist.*

---

## Finite State Machine

The main controller is implemented in the `fsm` module.

The current state encoding is:

| State | Encoding | Description |
|---|---|---|
| `ACTIVE` | `000` | Idle and ready to process a request |
| `ARRIVAL` | `001` | Train arrival operation |
| `DEPARTURE` | `010` | Train departure operation |
| `BRAKE` | `011` | Display braking-time information |
| `EMER_ERROR` | `100` | Braking-related error condition |
| `EMER_CROSS` | `101` | Emergency train crossing condition |

### Arrival operation

When an arrival request is received while the FSM is in `ACTIVE`:

1. The train information is captured in internal registers.
2. The train classification is checked.
3. For an ordinary train, the controller searches for an available platform.
4. The first available platform is selected according to platform priority.
5. The corresponding platform entry is updated.
6. The FSM enters `ARRIVAL`.
7. The display and route-related outputs are updated.
8. The display timer runs for ten seconds.
9. After the operation completes, the train-specific waiting timer is activated.

The current implementation uses separate timers for individual train identifiers.

### Departure operation

When a departure request is received:

1. The train identifier and direction are stored.
2. The corresponding train timer is checked.
3. If its waiting period has completed, the FSM enters `DEPARTURE`.
4. The departure operation is displayed and timed.
5. After completion, the corresponding platform entry is cleared.

### Full-platform condition

When all four platforms are occupied and an ordinary train requests entry, the braking-time calculator determines whether the train can safely stop before reaching the station.

The controller distinguishes between:

- A non-negative braking-time result, which is handled through the `BRAKE` state.
- A negative result, which is handled through the `EMER_ERROR` state.

The emergency-crossing logic is represented separately by `EMER_CROSS`.

---

## Braking-Time Calculator

The braking-time calculator is a combinational circuit.

It determines the remaining time before braking must begin when all platforms are occupied.

### Mathematical model

The project assumes a constant braking deceleration magnitude of:

$$
a = 0.5\ \text{m/s}^2
$$

The stopping distance is:

$$
d_b = \frac{v^2}{2a}=v^2
$$

The remaining time is:

$$
T=\frac{1000D-d_b}{v}
$$

Therefore:

$$
T=\frac{1000D}{v}-v
$$

To avoid implementing a division circuit, the permitted speeds are restricted to powers of two multiplied by ten:

$$
v=10\times 2^k
$$

Define:

$$
X=100D
$$

Using shifts and additions:

$$
X=(D\ll6)+(D\ll5)+(D\ll2)
$$

The final equation becomes:

$$
T=(X\gg k)-v
$$

### Speed-dependent calculations

| Speed code | Speed | Braking-time equation |
|---|---:|---|
| `00` | 10 m/s | \(T=X-10\) |
| `01` | 20 m/s | \(T=(X\gg1)-20\) |
| `10` | 40 m/s | \(T=(X\gg2)-40\) |
| `11` | 80 m/s | \(T=(X\gg3)-80\) |

### Internal modules

The calculator is divided into four modules:

**1. `x_calculator`**

Calculates \(X=100D\) using shifted versions of the distance input and cascaded full adders.

**2. `q_calculator`**

Implements the right-shift operation using a four-way gate-level multiplexer:

$$
q=X\gg k
$$

**3. `v_calculator`**

Uses a decoder and gate-level output generation to produce the appropriate speed value.

**4. `t_calculator`**

Calculates:

$$
T=q-v
$$

The subtraction is implemented using two's-complement arithmetic and a ripple-carry chain of full adders. The `is_negative` output indicates a negative subtraction result.

The calculator does not require an independent clock, counter, or FSM.

---

## Timer Design

The timing system uses the FPGA clock to generate a one-hertz clock signal.

### Frequency divider

The `freq_devider` module divides the FPGA clock frequency.

Its default parameters are:

| Parameter | Default value |
|---|---:|
| FPGA clock frequency | 40 MHz |
| Output frequency | 1 Hz |

The output clock is used by the timer modules so that each counter transition corresponds to a one-second interval.

### Counter

The `counter` module is a five-bit up/down counter built from JK flip-flops.

The current timer implementation uses the down-counting configuration.

The counter is loaded with its deadline when a timer operation starts. Its internal `loaded` flags ensure that the initial deadline is loaded once per operation rather than repeatedly.

### Timer

The `timer` module combines the counter with completion detection.

Its interface is:

| Signal | Description |
|---|---|
| `clk` | Timer clock |
| `start` | Starts or enables the timer |
| `deadline` | Initial counter value |
| `is_done` | Indicates that the counter has reached zero |

The `timer_loaded` flag prevents the completion output from being asserted prematurely before the initial counter value has been loaded.

The FSM uses one timer for timed display and route operations and nine additional timer instances for train-specific waiting periods.

---

## Display and LED Control

The `set_outputs` module generates the outputs according to the current FSM state.

### Seven-segment display

The display interface is a 17-bit packed output:

```verilog
output reg [16:0] four_chars_for_seven_segment;
```

The current implementation uses four character fields:

- A five-bit field for the leftmost character.
- Three four-bit fields for the remaining characters.

The display is used to represent:

| FSM state | Display purpose |
|---|---|
| `ACTIVE` | Train identifiers assigned to the four platforms |
| `ARRIVAL` | Arrival indication, train ID, and platform |
| `DEPARTURE` | Departure indication, train ID, and platform |
| `BRAKE` | Braking-time information |
| `EMER_ERROR` | Error indication |
| `EMER_CROSS` | Emergency-crossing indication |

The `binary_to_bcd` module converts the braking-time result into decimal digits using the Double-Dabble algorithm.

The `error_display_toggle` module provides alternating display phases for the error condition.

### LEDs

The LED output is nine bits wide:

```verilog
output reg [8:0] led;
```

The output represents switch configurations, directional movement permissions, and the error indication according to the selected FSM state and platform.

The exact physical FPGA pin assignments are not included in this repository snapshot.

---

## Repository Structure

```text
Train_Station_Digital_Control_and_Locking_System/
│
├── adder/
│   └── adder.v
│
├── braking_time_calculator/
│   └── braking_time_calculator.v
│
├── frequence_diveder_one_hz_clk/
│   └── frequence_diveder.v
│
├── fsm/
│   ├── binary_to_bcd_for_segments.v
│   ├── emer_error_display_toggle.v
│   ├── fsm.v
│   └── output_setter.v
│
├── timer/
│   ├── counter.v
│   └── timer.v
│
└── Logic Lab final project Fall 2026-final.pdf
```

---

## Module Description

| File | Main module(s) | Purpose |
|---|---|---|
| `adder.v` | `half_adder`, `full_adder` | Hierarchical arithmetic building blocks |
| `braking_time_calculator.v` | `braking_time_calculator`, `x_calculator`, `q_calculator`, `v_calculator`, `t_calculator` | Braking-time calculation |
| `frequence_devider.v` | `freq_devider` | Clock frequency division |
| `binary_to_bcd_for_segments.v` | `binary_to_bcd` | Binary-to-BCD conversion |
| `emer_error_display_toggle.v` | `error_display_toggle` | Alternating error-display phase |
| `fsm.v` | `fsm` | Main station controller |
| `output_setter.v` | `set_outputs` | Display and LED generation |
| `counter.v` | `counter`, `JK_Flip_Flop` | Five-bit counter and JK flip-flops |
| `timer.v` | `timer` | Timer completion logic |

---

## Implementation Notes

The design follows the structural implementation approach encouraged by the project specification.

Structural Verilog is used in the arithmetic and combinational portions where practical, including:

- Hierarchical half-adder and full-adder construction.
- Ripple-carry addition and subtraction.
- Gate-level multiplexer implementation.
- Decoder-based speed selection.
- Gate-level inversion and carry/borrow logic.

Behavioral Verilog is used for sequential components where appropriate, including the FSM, counter storage elements, and display-control registers.

The project uses a parameterized frequency divider, allowing its timing parameters to be adjusted for simulation environments.

---

## Current Limitations and Next Steps

The following work is required before the repository can be considered a verified, complete implementation:

- Resolve the syntax issues in `output_setter.v`.
- Connect the one-hertz clock correctly to the error-display toggle.
- Review platform-code handling during departure.
- Validate train-ID indexing and invalid-ID handling.
- Review the timing and state-transition behavior of the FSM.
- Add a top-level module that connects the complete system.
- Implement the required automated testbench using `Input.txt` and `Output.txt`.
- Simulate the design and verify the expected scenarios.
- Complete FPGA pin assignments and hardware testing, if applicable.

No simulation results or FPGA hardware validation are claimed in this version.

---

## Project Information

**Project:** Train Station Digital Control and Locking System

**Course:** Digital Logic Laboratory

**Semester:** Fall 1405 (2026)

**Implementation Language:** Verilog HDL

**Target Clock Frequency:** 40 MHz

**Main Design Concepts:** Finite State Machines, Structural Combinational Logic, Adders, Multiplexers, Decoders, JK Flip-Flops, Counters, Timers, and Clock Division.
