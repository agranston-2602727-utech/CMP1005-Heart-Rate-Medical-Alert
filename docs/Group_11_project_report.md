# Cover Page
## University of  Technology
## SCIT
## Project: CMP1005-Group-Assignment Heart-Rate Medical Alert

**Lecturer:** Karlene Black 
**Group Members:** Anthony Granston #() & Romecia Holness #()
**Date:** November 28, 2026

--- 
# Table of Contents
1. [Introduction](#Introduction)
2. [Assumptions](#Assumptions)
3. [Design rationale](#Design rationale)
4. [Devices & Components](#Devices & Components)
5. [Truth & State Tables](#Truth & State Tables)
6. [Simplification](#Simplification)
7. [Logic diagrams](#Logic diagrams)
8. [Simulation & testing](#Simulation & testing)
9. [Limitations & improvements](#Limitations & improvements)
10. [Member contributions](#Member contributions)
11. [References](#References)
12. [Appendix](#Appendix)

--- 

# Introduction

## 1.1 The problem

A wearable heart-rate alert is a small device, such as a wristband, that monitors a person's resting heart rate and warns them, or the people caring for them, when something may be wrong. Short changes in heart rate are normal. A moment of stress, standing up quickly or a sudden fright can all cause one. A device that sounded an alarm at every change would produce constant false alarms, and the wearer would soon learn to ignore it. Our device therefore waits before raising an alarm. When the heart rate changes, it starts timing and shows on a display how many seconds the new heart rate has lasted. It raises an alert only if the change lasts for more than 20 seconds. If the heart rate returns to normal before then, the timer resets and no alert is given.

This project designs the digital logic for that device and simulates it in Logisim-evolution. As the brief allows, the heart-rate sensor is represented by a switch. Turning the switch on means "the heart rate has changed", and turning it off means "the heart rate is back to normal".

## 1.2 System inputs, outputs and memory

| Signal | Type | Description |
|---|---|---|
| **T** (trigger) | Input (switch) | 1 = the heart rate has changed, 0 = the heart rate is normal |
| **CLK** (clock) | Input (1 Hz clock) | One pulse per second; this is the system's time base |
| **Seconds display** | Output (two 7-segment LED digits) | Shows how long, in seconds, the new heart rate has lasted (tens digit and units digit) |
| **ALERT** | Output (LED) | Turns on when the change has lasted longer than the 20-second limit |

The circuit also has to **remember** two things:

1. **The elapsed time**, meaning how many seconds T has been at 1. The switch looks exactly the same at second 3 as it does at second 25, so the circuit cannot work this out from the input alone. It has to keep a running count.
2. **Whether the alert has already fired**, so that the alert stays on instead of flashing on for a single second.

## 1.3 Proposed design and rationale

The system is divided into six blocks. Each one is built as a separate Logisim subcircuit and tested on its own before the full system is assembled.

```
              +-----------------+
 T (switch) ->| CONTROL / RESET |-------- clear ---------+-----------------+
              +-----------------+                        |                 |
                      | enable                           v                 v
 CLK (1 Hz) --------->+------------------------->+----------------+  +-------------+
                                                 | SECONDS        |  | ALERT LATCH |--> ALERT LED
                                                 | COUNTER (BCD)  |  +-------------+
                                                 | tens  | units  |         ^
                                                 +-------+--------+         |
                                                    |        |              |
                                                    v        v              |
                                              +---------+ +---------+       |
                                              | BCD->7  | | BCD->7  |       |
                                              | SEG DEC | | SEG DEC |       |
                                              +---------+ +---------+       |
                                                    v        v              |
                                                 [7-seg]  [7-seg]           |
                                                  tens     units            |
                                                                            |
                                     counter outputs --> LIMIT DETECTOR ----+
```
*Figure 1.1: Block-level sketch of the proposed system*

The main design decisions and the reasons for them are summarised below. Section 3 explains each decision in detail, including the alternatives we rejected.

**Why the circuit needs memory (flip-flops), not gates alone.** The output of a combinational circuit depends only on its present inputs. Our alert depends on how *long* T has been 1, which is information about the past. Only a sequential circuit built from flip-flops can store that information, so the design has to include flip-flops.

**Why a counter driven by a 1 Hz clock.** If the clock pulses once per second, the counter's value is the number of seconds that have passed, and it can be sent straight to the display. We considered an analogue delay, such as a resistor-capacitor timer, but rejected it. It could raise the alert after a delay, but it could not show how long the change had lasted, and the brief requires a display.

**Why the count is kept in BCD rather than plain binary.** If the counter counted in plain binary (0 to 20 and beyond), a binary-to-decimal conversion circuit would be needed before the display. In Binary-Coded Decimal (BCD), each decimal digit has its own 4-bit group that only holds the values 0 to 9, so each digit can drive its own display directly. The values 10 to 15 that a 4-bit group can never reach also become "don't-care" conditions, which make our K-map simplifications smaller.

**Why we built our own BCD-to-7-segment decoder.** Logisim has a ready-made Hex Digit Display that accepts 4 bits directly. However, the brief requires us to build any combinational function ourselves, and the ready-made display would hide the logic we are being assessed on. We therefore drive the plain 7-segment display from a decoder designed from a truth table and K-maps.

**Why 7-segment LEDs rather than an LCD.** The brief allows either. A 7-segment LED digit needs only seven on/off signals and no controller chip, which suits a small, low-power wearable. It is also a standard component in Logisim.

**Why the alert uses a latch.** The limit detector recognises one specific count, so its output is 1 for only one second. A medical alert that switched itself off after one second would be easy to miss. A latch stores the fact that the limit was reached and keeps the alert LED on until the system is reset.

**Why the reset is driven by the trigger.** The brief states that if the heart rate returns to normal before 20 seconds, the system resets. T = 0 already means "back to normal", so the same signal is used to clear the counter. This needs very little extra logic.

**Why the design is modular.** Dividing the system into blocks means each part can be tested on its own, for example the decoder against digits 0 to 9 before it is connected to the counter. It also makes faults easier to find and divides the work clearly between the two group members.

**Why logic is kept to a minimum.** The device is meant to be worn, so fewer gates and flip-flops mean a smaller, cheaper and lower-power circuit. Every block is therefore simplified with Boolean algebra and Karnaugh maps (Section 6).

%% TODO before finalising the Introduction — these choices are still open and should be stated once decided (details go in §2 and §3):
- A1: does the alert fire at count 20 or 21 ("more than 20 s")?
- A3: what clears the alert latch: T returning to 0, or a separate acknowledge button?
- A4: after the alert, does the count keep going, freeze, or wrap at 99?
- Counter style: synchronous or ripple, and which flip-flop type (D / JK / T)?
- How many flip-flops the tens digit needs (depends on A1/A4)
%%
---
## Design Rationale 

The scenario that was chosen by our group was scenario one. The design rationale explains why a particular component or circuit arrangement was selected instead of another possible approach. Each design decision should consider the system's requirements, accuracy, efficiency, reliability, cost and physical size.

**1.**    **Input – Heart Rate Fluctuation (T)**

**Proposed design:** Use a single input switch (T) to represent a change in heart rate.

**Design rationale:**

A single digital input was selected to represent whether the heart rate has changed from its normal resting state. When T = 1, a fluctuation is detected, and when T = 0, the heart rate has returned to normal.

This approach was chosen because the circuit only needs to determine whether a change has occurred, rather than measure the actual heart rate. Using a single input reduces the number of components, simplifies the logic and makes the circuit more suitable for a compact wearable device.

An alternative would be to use multiple inputs or a more complex sensor arrangement, but this would increase circuit complexity and component requirements.

**2. Memory – 20-Second Timer**

**Proposed design:** Use a counter to track how long the heart rate remains changed while T = 1.

**Design rationale:**

A digital counter was selected because the system must keep track of elapsed time and remember its current count until the heart rate returns to normal or the 20-second threshold is reached.

A sequential circuit is necessary because the system must retain information about previous clock pulses. A purely combinational circuit would not be suitable because it cannot store the elapsed time.

A counter was preferred overusing multiple individual timing circuits because it provides a simpler, more organised and cost-effective way of tracking the 20-second period.

**3. Output – Two-Digit Display**

**Proposed design:** Use a two-digit seven-segment display or an equivalent LCD display to show the elapsed time in seconds.

**Design rationale:**

A two-digit display was selected because the system only needs to display the elapsed time from 00 to 20 seconds. This provides sufficient information without requiring a larger display.

Using two digits makes the information easy for the wearer to read while keeping the overall device compact.

An alternative would be to use a larger display with additional information, but this would increase power consumption, physical size and implementation complexity without being necessary for the stated requirements.

**4. Output – Alert System (LED/Buzzer)**

**Proposed design:** Use an LED and/or buzzer that activates when the counter reaches the 20-second threshold.

**Design rationale:**

An LED or buzzer was selected to provide a clear warning when the heart rate fluctuation continues beyond the permitted 20-second period.

The alert is connected to the counter's output so that it only activates when the required threshold is reached. This prevents the system from immediately generating an alert whenever a fluctuation occurs.

Using an LED and buzzer provides both visual and audible notification. However, if the device must minimise power consumption and component count, using only an LED could be a suitable alternative.

**5. Control – Automatic Reset**

**Proposed design:** Reset the counter whenever T returns to 0 before the 20-second threshold is reached.

**Design rationale:**

An automatic reset mechanism was selected to ensure that temporary heart rate fluctuations do not accumulate over time and cause false alarms.

When T returns to 0, the counter clears and returns to its initial state (00). If another fluctuation occurs, the system starts counting again from zero.

This approach ensures that the system only considers continuous fluctuations rather than separate fluctuations occurring at different times.

An alternative would be to allow the counter to continue accumulating time, but this could result in an incorrect alert because the system would count separate fluctuations as one continuous event.

**6. Overall Design – Compact Wearable Device**

**Proposed design:** Use a small digital circuit with minimal logic components and a simple display and alert mechanism.

**Design rationale:**

A compact design was selected because the circuit will be embedded into a wearable medical device. Therefore, minimising the number of components, physical size and power consumption is important.

Using a counter, a small display and simple control logic reduces unnecessary circuit complexity while satisfying the system's requirements.

A more complex design could provide additional features, but these would increase the device's size, cost and power requirements without necessarily improving its primary function.

| **Circuit section** | **Proposed design**       | **Main reason for selection**                     |
| ------------------- | ------------------------- | ------------------------------------------------- |
| Input               | Single digital input (T)  | Simplifies fluctuation detection.                 |
| Memory              | Digital counter           | Tracks elapsed time and stores the count.         |
| Display             | Two-digit LCD/LED display | Clearly displays elapsed seconds.                 |
| Alert               | LED and/or buzzer         | Provides notification after 20 seconds.           |
| Control             | Automatic reset           | Prevents separate fluctuations from accumulating. |
| Overall design      | Compact digital circuit   | Reduces size, cost and power consumption.         |

**Important design consideration:** Since the requirement states that the alert should only activate when the fluctuation lasts more than 20 seconds, the counter and alert logic must be designed accordingly. If the counter starts at 00, the alert should activate after the 20-second interval has been exceeded, rather than immediately when the count first reaches 20.

Also, this is a conceptual digital circuit. A practical medical device would require an actual heart-rate sensor, signal filtering and clinical validation rather than relying on a simple switch.


--- 
## Input devices

### 1. Trigger switch (T): Input pin or Button, 1 unit

- **What it is:** a manual input that outputs logic 1 or 0 (Burch, n.d.).
- **Role:** stands in for the heart-rate sensor. T = 1 means "heart rate has changed", T = 0 means "back to normal". The brief allows a switch in the first phase .

### 2. Clock: Logisim Clock component, 1 unit

- **What it is:** a source that alternates between 0 and 1 at a fixed rate. One high phase plus one low phase is one full cycle (GeeksforGeeks, 2026).
- **Role:** the 1 Hz time base, so each rising edge counts one second.
- **Setting:** run the simulation at the tick frequency that gives one full cycle per second, and check it against a stopwatch.

## Memory devices (sequential)

### 3. T flip-flop with asynchronous clear: T Flip-Flop, 6 units (4 for units, 2 for tens)

- **What it is:** a 1-bit memory that changes state only on a clock edge.
- **Behaviour:**

| T   | Q after clock edge |
| --- | ------------------ |
| 0   | holds its value    |
| 1   | toggles (flips)    |

- **Clear:** the clear input forces Q to 0 immediately, without waiting for the clock. Here it is driven by T' (the trigger returning to 0), so the display returns to 00.
- **Role:** stores the count. Four flip-flops hold the units digit (0-9) and two hold the tens digit (0-2). The T flip-flop was chosen because an enable is just one AND gate on its input (GeeksforGeeks, 2026).

### 4. NOR SR latch: built from 2 NOR gates, 1 latch

- **What it is:** two cross-coupled NOR gates that remember a single bit (Urias, 2025).
- **Behaviour:**

| S   | R   | Q         |
| --- | --- | --------- |
| 0   | 0   | holds     |
| 0   | 1   | 0         |
| 1   | 0   | 1         |
| 1   | 1   | forbidden |

- **Role:** the alert memory. The detector output is only 1 for one second, but the alert must stay on, so the latch remembers it until T returns to 0.

## Logic gates (combinational)

### 5. AND gate: 2-input (5 + 8 = 13) and 3-input (3 + 1 = 4)

- **Behaviour:** output is 1 only when all inputs are 1.
- **Role:** builds the product terms of the simplified equations: the counter's T inputs, the carry, the tens toggle, the detector, and the decoder terms.

### 6. OR gate: 2 to 5 inputs, 8 units

- **Behaviour:** output is 1 when any input is 1.
- **Role:** combines product terms into sums, for the T3 equation and for each decoder segment.

### 7. NOT gate (inverter): 7 units

- **Behaviour:** output is the opposite of the input.
- **Role:** produces the complemented signals such as Q3', T', and B', C', D' in the decoder, plus U1' and U0' in the tens decoder.

### 8. NOR gate: 2-input, 3 units (2 in the latch, 1 in the tens decoder)

- **Behaviour:** output is 1 only when all inputs are 0. It is an OR followed by a NOT.
- **Role:** forms the SR latch and segment f of the tens digit.

### 9. Constant 1: Constant, 1 unit

- **Role:** holds the tens digit's segment b permanently on, since digits 0, 1 and 2 all use it.

## Output devices

### 10. 7-segment display: 7-Segment Display, 2 units

- **What it is:** seven LED segments (a-g) arranged so that lighting the right ones forms a decimal digit (Electronics Tutorials, n.d.).
- **Role:** one unit shows the tens digit and one shows the units digit. These are driven by your own decoder logic, not the Hex Digit Display, since the brief requires you to build combinational functions yourself.

### 11. Alert LED: LED, 1 unit

- **Role:** lights when the alert latch is set. A buzzer is optional if your Logisim version has one.

## Supporting and test items

| Item                                                            | Purpose                                                                       |
| --------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| Splitter / bit extender                                         | Groups or separates the counter bits on one wire                              |
| Tunnels and labels                                              | Keep the main circuit readable (labels count towards the logic diagram marks) |
| Output pins and probes                                          | Let you read the counter bits during testing                                  |
| Logisim-evolution                                               | The simulator used for the build, tests and timing diagram                    |
| Stopwatch                                                       | Proves the display runs at 1 second per count over 20 counts                  |
| Computer with Logisim-evolution (same version on both machines) | Needed so both members can open the same `.circ` file                         |

## Gate totals by block

| Block               | Gates                                        |
| ------------------- | -------------------------------------------- |
| Counter and control | 3 AND3, 5 AND2, 1 OR2, 2 NOR2 (latch), 2 NOT |
| Units decoder       | 8 AND2, 1 AND3, 7 OR, 3 NOT                  |
| Tens decoder        | 1 NOR2, 2 NOT, 1 constant                    |
| Flip-flops          | 6 T flip-flops                               |

___
## Truth Tables 

**Units counter (BCD, mod-10)**

T flip-flops are used because adding an enable is then a single AND gate. D flip-flops would need a multiplexer per bit. This comparison is a good rationale paragraph.

**State and excitation table (T = Q xor Q+, which is 1 when the bit must change)**

| Count | Q3Q2Q1Q0  | Next        | T3  | T2  | T1  | T0  |
| ----- | --------- | ----------- | --- | --- | --- | --- |
| 0     | 0000      | 0001        | 0   | 0   | 0   | 1   |
| 1     | 0001      | 0010        | 0   | 0   | 1   | 1   |
| 2     | 0010      | 0011        | 0   | 0   | 0   | 1   |
| 3     | 0011      | 0100        | 0   | 1   | 1   | 1   |
| 4     | 0100      | 0101        | 0   | 0   | 0   | 1   |
| 5     | 0101      | 0110        | 0   | 0   | 1   | 1   |
| 6     | 0110      | 0111        | 0   | 0   | 0   | 1   |
| 7     | 0111      | 1000        | 1   | 1   | 1   | 1   |
| 8     | 1000      | 1001        | 0   | 0   | 0   | 1   |
| 9     | 1001      | 0000        | 1   | 0   | 0   | 1   |
| 10-15 | 1010-1111 | never occur | X   | X   | X   | X   |

**K-maps (rows Q3Q2, columns Q1Q0 in Gray order 00, 01, 11, 10)**

**T3** (ones at counts 7 and 9):

| Q3Q2 \ Q1Q0 | 00  | 01  | 11  | 10  |
| ----------- | --- | --- | --- | --- |
| 00          | 0   | 0   | 0   | 0   |
| 01          | 0   | 0   | 1   | 0   |
| 11          | X   | X   | X   | X   |
| 10          | 0   | 1   | X   | X   |

•       Group 1: m7 + m15 (don't-care) gives **Q2Q1Q0**.

•       Group 2: m9 + m11, m13, m15 (don't-cares) gives **Q3Q0**.

**T1** (ones at counts 1, 3, 5, 7): the group Q0 would also cover count 9, which must stay 0, so it is cut down with Q3'. This gives **Q3'Q0**.

**T2** (ones at counts 3 and 7): the group m3, m7, m11, m15 (using the don't-cares) gives **Q1Q0**.

**T0** = 1 (every row is 1).

**Final equations, with enable EN**

•       T0 = EN

•       T1 = EN · Q3' · Q0

•       T2 = EN · Q1 · Q0

•       T3 = EN · (Q2·Q1·Q0 + Q3·Q0)

The don't-cares for states 10-15 are what keep these equations so small.

**Part 2: Tens digit (3 states, 2 flip-flops)**

The tens digit only holds 0, 1, 2 (state 11 is unused), so 2 flip-flops are enough.

The units digit is 9 exactly when **Q3·Q0 = 1**. Among counts 0-9 no other count has both bits set, so those two bits are enough. The carry is **C = EN · Q3 · Q0**.

| Tens (U1U0) | Next when C = 1               | TU1 | TU0 |
| ----------- | ----------------------------- | --- | --- |
| 00          | 01                            | 0   | 1   |
| 01          | 10                            | 1   | 1   |
| 10          | unreachable (29 never occurs) | X   | X   |
| 11          | unused                        | X   | X   |

**Simplification:** TU0 = C (the don't-cares let it be 1 in every row). TU1 = C · U0 (U0 alone covers state 01 and the don't-care 11).

**Part 3: Limit detector (count = 21)**

Reachable states with the tens digit = 2 are only 20 and 21, because the count freezes at 21. So, the full 8-bit comparison collapses to:

**D = U1 · Q0**

| Count | U1  | Q0  | D   |
| ----- | --- | --- | --- |
| 0-19  | 0   | any | 0   |
| 20    | 1   | 0   | 0   |
| 21    | 1   | 1   | 1   |

**Part 4: Alert latch (NOR SR latch) and control**

**Latch:** S = D (detector), R = T'.

| S   | R   | Q+        |
| --- | --- | --------- |
| 0   | 0   | hold      |
| 0   | 1   | 0         |
| 1   | 0   | 1         |
| 1   | 1   | forbidden |

The forbidden case never occurs. S = 1 needs count 21, which needs T = 1. R = 1 needs T = 0, and T = 0 has already cleared the counter.

**Control table:**

| T   | ALERT | Action                  | CLR | EN  |
| --- | ----- | ----------------------- | --- | --- |
| 0   | X     | clear counter and latch | 1   | X   |
| 1   | 0     | count                   | 0   | 1   |
| 1   | 1     | freeze at 21            | 0   | 0   |

Equations: **CLR = T'** (drives the flip-flops' asynchronous clear) and **EN = ALERT'**. Because EN comes from the latch, the count stops the instant the latch sets. This is done instead of gating the clock, to avoid glitches.

**Part 5: BCD to 7-segment decoder (inputs A B C D, A = MSB)**

Assumptions: common-cathode, active-high outputs, and a 9 that includes segment d. State this in your assumptions, because some textbooks drop d from the 9.

| Digit | ABCD      | a   | b   | c   | d   | e   | f   | g   |
| ----- | --------- | --- | --- | --- | --- | --- | --- | --- |
| 0     | 0000      | 1   | 1   | 1   | 1   | 1   | 1   | 0   |
| 1     | 0001      | 0   | 1   | 1   | 0   | 0   | 0   | 0   |
| 2     | 0010      | 1   | 1   | 0   | 1   | 1   | 0   | 1   |
| 3     | 0011      | 1   | 1   | 1   | 1   | 0   | 0   | 1   |
| 4     | 0100      | 0   | 1   | 1   | 0   | 0   | 1   | 1   |
| 5     | 0101      | 1   | 0   | 1   | 1   | 0   | 1   | 1   |
| 6     | 0110      | 1   | 0   | 1   | 1   | 1   | 1   | 1   |
| 7     | 0111      | 1   | 1   | 1   | 0   | 0   | 0   | 0   |
| 8     | 1000      | 1   | 1   | 1   | 1   | 1   | 1   | 1   |
| 9     | 1001      | 1   | 1   | 1   | 1   | 0   | 1   | 1   |
| 10-15 | 1010-1111 | X   | X   | X   | X   | X   | X   | X   |

**Worked K-map: segment a (rows AB, columns CD in order 00, 01, 11, 10)**

| AB \ CD | 00  | 01  | 11  | 10  |
| ------- | --- | --- | --- | --- |
| 00      | 1   | 0   | 1   | 1   |
| 01      | 0   | 1   | 1   | 1   |
| 11      | X   | X   | X   | X   |
| 10      | 1   | 1   | X   | X   |

Groups: the bottom two rows (**A**), the two right-hand columns (**C**), the block m5, m7, m13, m15 (**BD**), and the four corners (**B'D'**).

**Simplified equations (all verified against the table)**

| Segment | Expression                  |
| ------- | --------------------------- |
| a       | A + C + BD + B'D'           |
| b       | B' + C'D' + CD              |
| c       | B + C' + D                  |
| d       | A + B'C + B'D' + CD' + BC'D |
| e       | B'D' + CD'                  |
| f       | A + C'D' + BC' + BD'        |
| g       | A + B'C + BC' + CD'         |

Shared terms save gates: B'D' appears in a, d and e; CD' appears in d, e and g; BC' and B'C appear in d, f and g. Use these to state how many gates sharing saves.

**Ten’s decoder (inputs U1 U0, state 11 is a don't-care)**

a = U0', b = 1, c = U1', d = U0', e = U0', f = U1'·U0', g = U1

Segment b is permanently on because digits 0, 1 and 2 all use it. This is why a separate small tens decoder is worth it, and it is the "optional saving" the project guide hints at.



---
**Reference

Burch, C. (n.d.). _Logisim: Library reference_. [http://www.cburch.com/logisim/docs.html](http://www.cburch.com/logisim/docs.html)

Electronics Tutorials. (n.d.). _7-segment display_. AspenCore. [https://www.electronics-tutorials.ws/blog/7-segment-display-tutorial.html](https://www.electronics-tutorials.ws/blog/7-segment-display-tutorial.html)

GeeksforGeeks. (2026, January 14). _T flip flop_. GeeksforGeeks. https://www.geeksforgeeks.org/digital-logic/t-flip-flop/

GeeksforGeeks. (2026, May 1). _Alternating current_. GeeksforGeeks. https://www.geeksforgeeks.org/physics/alternating-current/

Urias, O. M. (2025, March 28). _The S-R Latch (Quickstart tutorial)_. Build Electronic Circuits. https://www.build-electronic-circuits.com/s-r-latch/






---
**Appendix** 


