# Cover Page
## University of  Technology
## SCIT
## Project: CMP1005-Group-Assignment Heart-Rate Medical Alert

**Lecturer:** Ms. Karlene Black 
**Group Members:** Anthony Granston (2602727) & Romecia Holness (2602869)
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
| **Seconds display** | Output (two 7-segment LED digits) | Shows how long, in seconds, the new heart rate has lasted (tens digit and units digit), from 00 up to 21, where it stops |
| **ALERT** | Output (LED) | Turns on at a count of 21 (more than 20 seconds) and stays on until T returns to 0 |

The circuit also has to **remember** two things:

1. **The elapsed time**, meaning how many seconds T has been at 1. The switch looks exactly the same at second 3 as it does at second 25, so the circuit cannot work this out from the input alone. It has to keep a running count.
2. **Whether the alert has already fired**, so that the alert stays on instead of flashing on for a single second.

## 1.3 Proposed design and rationale

The system is divided into six blocks. Each one is built as a separate Logisim subcircuit and tested on its own before the full system is assembled.

```
              +-----------------+
 T (switch) ->| CONTROL / RESET |------ clear (T') ------+-----------------+
  ALERT ----->| EN = ALERT'     |                        |                 |
 (from latch) +-----------------+                        |                 |
                      | enable                           v                 v
                      +------------------------->+----------------+  +-------------+
 CLK (1 Hz) ------------------------------------>| SECONDS        |  | ALERT LATCH |--> ALERT (LED,
                                                 | COUNTER (BCD,  |  |             |    and back to
                                                 | synchronous,   |  |             |    CONTROL)
                                                 | T flip-flops)  |  +-------------+
                                                 |                |         ^ set
                                                 | tens  | units  |         |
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
                         counter outputs --> LIMIT DETECTOR (count = 21) ---+
```
*Figure 1.1: Block-level sketch of the proposed system*

The main design decisions and the reasons for them are summarised below. Section 3 explains each decision in detail, including the alternatives we rejected.

**Why the circuit needs memory (flip-flops), not gates alone.** The output of a combinational circuit depends only on its present inputs. Our alert depends on how *long* T has been 1, which is information about the past. Only a sequential circuit built from flip-flops can store that information, so the design has to include flip-flops.

**Why a counter driven by a 1 Hz clock.** If the clock pulses once per second, the counter's value is the number of seconds that have passed, and it can be sent straight to the display. We considered an analogue delay, such as a resistor-capacitor timer, but rejected it. It could raise the alert after a delay, but it could not show how long the change had lasted, and the brief requires a display.

**Why the count is kept in BCD rather than plain binary.** If the counter counted in plain binary (0 to 20 and beyond), a binary-to-decimal conversion circuit would be needed before the display. In Binary-Coded Decimal (BCD), each decimal digit has its own 4-bit group that only holds the values 0 to 9, so each digit can drive its own display directly. The values 10 to 15 that a 4-bit group can never reach also become "don't-care" conditions, which make our K-map simplifications smaller.

**Why we built our own BCD-to-7-segment decoder.** Logisim has a ready-made Hex Digit Display that accepts 4 bits directly. However,  based on further research from sources it's suggested to build the combinational function as a group. We therefore drive the plain 7-segment display from a decoder designed from a truth table and K-maps.

**Why 7-segment LEDs rather than an LCD.** A 7-segment LED digit needs only seven on/off signals and no controller chip, which suits a small, low-power wearable. It is also a standard component in Logisim.

**Why a synchronous counter built from T flip-flops.** In a ripple (asynchronous) counter, each flip-flop is clocked by the one before it, so the delays add up and the counter briefly passes through wrong values, for example 1010 on its way from 9 back to 0. Those short glitches could flash on the display or falsely trigger the limit detector. In a synchronous counter, all the flip-flops share the 1 Hz clock and change at the same moment, so the count never passes through wrong values. It takes more design work (a state table, an excitation table and K-maps), but that work shows exactly how the counter was derived. We chose T flip-flops because, on each clock tick, a counter bit only ever does one of two things: it toggles or it stays the same. A T flip-flop does exactly that, so its excitation table is simple and the input equations stay small. JK flip-flops would need two inputs per flip-flop, and twice as many K-maps.

**Why the tens digit uses only two flip-flops.** Because the count stops at 21 (see below), the tens digit only ever shows 0, 1 or 2. Three states fit in two flip-flops (2² = 4 states, with the fourth unused and treated as a don't-care). We considered reusing the four-flip-flop mod-10 counter for the tens digit, which would let the display count all the way to 99, but rejected it: it costs two extra flip-flops and their input logic for values the device never needs to show. Fewer flip-flops also means a smaller, lower-power circuit for a wearable. The smaller tens digit also allows a much smaller tens decoder (Section 5).

**Why the alert fires at a count of 21.** The brief says the alert must be raised only if the change lasts *more than* 20 seconds. At a count of 20 the change has lasted 20 seconds, which is not more than 20, so the alert is raised at 21. This also holds up when timing is taken into account. The first clock pulse after T turns on can arrive at any point within the first second, so 20 pulses may span slightly less than 20 seconds, while 21 pulses always span more than 20 seconds. Raising the alert at 21 is therefore faithful to the brief and errs on the side of avoiding false alarms.

**Why the count freezes at 21.** Once the alert fires, its job is done: the limit has been exceeded and the alert is latched on. We therefore stop the count at 21, so the display shows the exact point at which the alert was raised. The counter's enable comes straight from the alert latch (EN = ALERT'), so the count stops the instant the latch sets, with no extra detector. The enable is built into the toggle logic of the flip-flops rather than stopping the clock with an AND gate, because gating a clock can produce partial pulses (glitches) that clock the counter at the wrong time. We considered letting the count continue to 99 and either wrapping to 00 or holding at 99. Wrapping would make the display misleading, and both options need a full 0–9 tens digit and extra logic. Freezing also simplifies the limit detector, because once the count can never pass 21, only two bits are needed to recognise it (Section 5).

**Why the alert uses a latch, cleared when T returns to 0.** The limit detector recognizes one specific count (21), so its output is 1 for only one second. A medical alert that switched itself off after one second would be easy to miss. A latch stores the fact that the limit was reached and keeps the alert LED on for as long as the changed heart rate continues. Its output also freezes the counter at 21. When T returns to 0, the latch is cleared together with the counter. We considered a separate acknowledge button to clear the alert, but rejected it: it adds an extra input and extra logic, and the brief links the reset directly to the heart rate returning to normal.

**Why the reset is driven by the trigger.** By design, whenever the heart rate returns to normal, whether before or after the 20-second limit, the system resets. T = 0 already means "back to normal", so the same signal is used to clear both the counter and the alert latch. This is done with an **asynchronous clear**: flip-flops in Logisim-evolution have a **Reset** pin that is active-high, so when it is 1 the flip-flop goes to 0 straight away, without waiting for the clock. The trigger therefore only needs to be inverted:

> `CLEAR = T'` (T through one NOT gate)

That one inverter connects to the Reset pin of every counter flip-flop and to the reset of the alert latch, so the whole reset function costs a **single gate**.

**Why the design is modular.** Dividing the system into blocks means each part can be tested on its own, for example the decoder against digits 0 to 9 before it is connected to the counter. It also makes faults easier to find and divides the work clearly between the two group members.

**Why logic is kept to a minimum.** The device is meant to be worn, so fewer gates and flip-flops mean a smaller, cheaper and lower-power circuit. Every block is therefore simplified with Boolean algebra and Karnaugh maps (Section 6).

## 1.4 Summary of operation

1. While T = 0, the counter is held at 00 and the alert is off.
2. When T becomes 1, the counter adds one on every clock pulse, so the display shows how many seconds the changed heart rate has lasted.
3. If T returns to 0 before the count reaches 21, the counter clears to 00 and no alert is given. This is the false-alarm guard.
4. When the count reaches 21, the limit detector sets the alert latch and the ALERT LED turns on.
5. The latch also disables the counter, so the display freezes at 21 while the alert stays on.
6. When T returns to 0, the counter and the alert latch are both cleared, and the system is ready for the next change.

---

# Assumptions

| #       | Decision                                        | Our assumption                                                                                                                                                                                               | Reason                                                                                                                                                                                                                                                                                  |
| ------- | ----------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **A1**  | What does "more than 20 s" mean exactly?        | The alert is raised when the count reaches **21**, not 20.                                                                                                                                                   | "More than 20" excludes 20 itself. Also, the first clock pulse can arrive at any point in the first second, so 20 pulses can take slightly under 20 s, while 21 pulses always take more than 20 s. This is the faithful reading of the brief and guards against false alarms.           |
| **A2**  | Clock rate                                      | The clock runs at **1 Hz**, so one clock cycle = one second. In Logisim-evolution the Clock component's default is 1 tick high and 1 tick low (2 ticks per cycle), so the tick frequency is set to **2 Hz**. | One count per second means the display reads directly in seconds with no conversion. The rate is proven by timing 20 counts against a stopwatch (test T8).                                                                                                                              |
| **A3**  | Once the alert fires, does it stay on?          | **Yes. The alert is latched** and stays on until **T returns to 0**, which clears it. There is no separate acknowledge button.                                                                               | A real medical alert must not switch itself off after one second, which is all the detector's output lasts. Clearing it with T matches the brief, which links the reset to the heart rate returning to normal, and costs no extra input.                                                |
| **A4**  | What happens to the count after the alert?      | The count **freezes at 21**. The counter's enable comes from the latch: EN = ALERT'.                                                                                                                         | The display then shows exactly where the limit was crossed. The tens digit only ever needs 0, 1 or 2, so it needs just two flip-flops, and the limit detector only needs two bits. Counting on to 99 would need a full 0–9 tens digit, and wrapping 99 → 00 would make the display lie. |
| **A5**  | What happens if T drops to 0 for a single tick? | **Full reset**: the count clears to 00, as the brief requires.                                                                                                                                               | The brief says the system resets when the heart rate returns to its earlier state. We accept that a one-second dropout restarts the 20-second wait. This is discussed as a limitation in Section 9.                                                                                     |
| **A6**  | Display type                                    | **Two 7-segment LED digits** (tens and units), each driven by our own decoder.                                                                                                                               | The brief allows LCD or LED. 7-segment LEDs need no controller, suit a small wearable, and are a standard Logisim component. Using our own decoder (not the Hex Digit Display) meets the brief's requirement to build combinational functions ourselves.                                |
| **A7**  | Extra inputs                                    | **None.** The only inputs are the trigger switch T and the clock. There is no master reset or acknowledge button.                                                                                            | T already acts as the reset (CLR = T'), so an extra button would add complexity without adding a needed function. Every input we have, we can explain.                                                                                                                                  |
| **A8**  | Starting state at power-on                      | The system starts with **T = 0**.                                                                                                                                                                            | With T = 0, CLR = 1 holds every flip-flop at 0 and resets the alert latch, so the system always starts at 00 with the alert off. No separate power-on reset circuit is needed.                                                                                                          |
| **A9**  | 7-segment display type                          | **Common-cathode, active-high** segments (1 = segment on). The digit 9 is drawn **with segment d** lit.                                                                                                      | This matches the Logisim 7-Segment Display. Textbooks differ on whether 9 uses segment d, so we state our choice; it changes the decoder truth table and K-map for d.                                                                                                                   |
| **A10** | Trigger signal quality                          | The switch gives a **clean 0 or 1** with no contact bounce.                                                                                                                                                  | In simulation, a switch is ideal. A physical switch or real sensor would need debouncing and signal conditioning (Section 9).                                                                                                                                                           |

---

# Design Rationale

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

A digital counter was selected because the system must keep track of elapsed time and remember its current count until the heart rate returns to normal or the alert is raised at a count of 21 (A1).

A sequential circuit is necessary because the system must retain information about previous clock pulses. A purely combinational circuit would not be suitable because it cannot store the elapsed time.

A counter was preferred over using multiple individual timing circuits because it provides a simpler, more organised and cost-effective way of tracking the 20-second period.

The counter is a synchronous BCD counter built from T flip-flops: four flip-flops for the units digit (0–9) and two for the tens digit (0–2). It freezes at 21 when the alert is raised (A4), so the tens digit never needs more than three states. The reasons for BCD, the synchronous style and the T flip-flop are given in Section 1.3.

**3. Output – Two-Digit Display**

**Proposed design:** Use two seven-segment LED digits (tens and units), each driven by our own BCD-to-7-segment decoder, to show the elapsed time in seconds (A6).

**Design rationale:**

A two-digit display was selected because the system only needs to display the elapsed time from 00 to 21 seconds, where the count freezes (A4). This provides sufficient information without requiring a larger display. Seven-segment LEDs were chosen over an LCD because each digit needs only seven on/off signals and no controller chip.

Using two digits makes the information easy for the wearer to read while keeping the overall device compact.

An alternative would be to use a larger display with additional information, but this would increase power consumption, physical size and implementation complexity without being necessary for the stated requirements.

**4. Output – Alert System (LED)**

**Proposed design:** Use an LED, driven by an SR latch, that turns on when the count reaches 21 (more than 20 seconds, A1) and stays on until T returns to 0 (A3).

**Design rationale:**

An LED or buzzer was selected to provide a clear warning when the heart rate fluctuation continues beyond the permitted 20-second period.

The alert is connected to the counter's output through the limit detector and the alert latch, so that it only activates when the required threshold is reached. This prevents the system from immediately generating an alert whenever a fluctuation occurs. The latch keeps the LED on after the detector's one-second pulse has ended.

Using an LED and a buzzer together would provide both visual and audible notification. We chose an LED only, because the device must minimise power consumption and component count, and a buzzer is not available in every version of Logisim. A buzzer or vibration motor is noted as an improvement in Section 9.

**5. Control – Automatic Reset**

**Proposed design:** Reset the counter and the alert latch whenever T returns to 0, whether before or after the alert (CLR = T'), and stop the counter once the alert is raised (EN = ALERT').

**Design rationale:**

An automatic reset mechanism was selected to ensure that temporary heart rate fluctuations do not accumulate over time and cause false alarms.

When T returns to 0, the counter clears and returns to its initial state (00), and the alert latch is cleared. If another fluctuation occurs, the system starts counting again from zero. The reset needs only one NOT gate, because the flip-flops' asynchronous clear is active-high and T' is 1 exactly when the system must reset.

Once the alert is raised, the latch output disables the counter so the display freezes at 21. The enable is built into the flip-flops' toggle inputs rather than gating the clock, which avoids clock glitches.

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
| Memory              | Synchronous BCD counter (6 T flip-flops) | Tracks elapsed time and stores the count. |
| Display             | Two 7-segment LED digits with our own decoders | Clearly displays elapsed seconds (00–21). |
| Alert               | LED driven by an SR latch | Turns on at a count of 21 (more than 20 seconds) and stays on until T = 0. |
| Control             | Automatic reset (CLR = T') and freeze (EN = ALERT') | Prevents separate fluctuations from accumulating; stops the count once the alert is raised. |
| Overall design      | Compact digital circuit   | Reduces size, cost and power consumption.         |

**Important design consideration:** Since the requirement states that the alert should only activate when the fluctuation lasts more than 20 seconds, the counter and alert logic must be designed accordingly. Since the counter starts at 00, the alert activates once the 20-second interval has been exceeded, at a count of 21, rather than when the count first reaches 20 (A1).

Also, this is a conceptual digital circuit. A practical medical device would require an actual heart-rate sensor, signal filtering and clinical validation rather than relying on a simple switch.


---

# Devices & Components

This section defines every device used in the design: what it is, how it behaves, how many are used and where. All devices are components in Logisim-evolution. The gates are used to build our own counter logic, decoders, detector and latch, as the brief requires (5a-vi); no library counters, decoders or Hex Digit Displays are used.

## 4.1 Component summary

| # | Component | Symbol | What it does | Qty | Where it is used |
|---|---|---|---|---|---|
| 1 | Input pin (toggle switch) | Square box with a 0/1 value | Supplies a steady logic 0 or 1 that the user switches | 1 | Trigger T (stands in for the heart-rate sensor) |
| 2 | Clock | Square box with a square-wave mark | Produces a regular 0/1 square wave | 1 | 1 Hz time base for all flip-flops |
| 3 | T flip-flop (with asynchronous clear) | Rectangle with inputs T, clock (triangle) and R; outputs Q and Q' | Holds its value when T = 0 and toggles when T = 1, on the clock edge; R forces Q = 0 | 6 | Seconds counter: 4 for the units digit, 2 for the tens digit |
| 4 | SR latch (built from 2 NOR gates) | Two cross-coupled NOR gates | Remembers one bit: S sets it to 1, R resets it to 0 | 1 | Alert latch (S = detector, R = T') |
| 5 | AND gate, 2-input | D-shaped body | Output is 1 only when all inputs are 1 | 12 | Counter and carry logic (4), units decoder terms (8) |
| 6 | AND gate, 3-input | D-shaped body | Output is 1 only when all inputs are 1 | 5 | Counter T-input logic (3), carry (1), units decoder term BC'D (1) |
| 7 | OR gate, 2 to 5 inputs | Curved, pointed body | Output is 1 when any input is 1 | 8 | T3 equation (1), one per units-decoder segment (7) |
| 8 | NOT gate (inverter) | Triangle with a bubble | Output is the opposite of the input | 7 | T' and Q3' (2), units decoder B', C', D' (3), tens decoder U1', U0' (2) |
| 9 | NOR gate, 2-input | OR body with a bubble | Output is 1 only when all inputs are 0 | 3 | SR latch (2), tens decoder segment f (1) |
| 10 | Constant 1 | Box labelled 1 | Permanent logic 1 | 1 | Tens decoder segment b |
| 11 | 7-segment display | Figure-8 of seven bars a–g | Lights the segments it is sent to form a digit | 2 | Tens and units digits of the seconds display |
| 12 | LED | Circle | Lights when its input is 1 | 1 | ALERT output |

%% Replace the text in the Symbol column with the actual Logisim symbol images (File → Export Image on each component) before submitting. %%

## 4.2 Device descriptions

### Input devices

#### 1. Trigger switch (T): Input pin, 1 unit

- **What it is:** a manual input that outputs logic 1 or 0 and keeps that value until it is clicked again (Burch, n.d.).
- **Role:** stands in for the heart-rate sensor. T = 1 means "heart rate has changed", T = 0 means "back to normal". The brief allows a switch in the first phase.
- **Why not a Button:** a Logisim Button is only 1 while it is held down. T must stay at 1 for more than 20 seconds, so a toggle input pin is used instead.

#### 2. Clock: Logisim Clock component, 1 unit

- **What it is:** a source that alternates between 0 and 1 at a fixed rate. One high phase plus one low phase is one full cycle (GeeksforGeeks, 2026).
- **Role:** the 1 Hz time base, so each rising edge counts one second.
- **Setting:** the Clock is left at its default of 1 tick high and 1 tick low, so one cycle takes 2 ticks. The simulation tick frequency is therefore set to 2 Hz, giving one cycle per second (A2). This is checked against a stopwatch over 20 counts.

### Memory devices (sequential)

#### 3. T flip-flop with asynchronous clear: T Flip-Flop, 6 units (4 for units, 2 for tens)

- **What it is:** a 1-bit memory that changes state only on a clock edge.
- **Behaviour:**

| T   | Q after clock edge |
| --- | ------------------ |
| 0   | holds its value    |
| 1   | toggles (flips)    |

- **Clear:** the clear input forces Q to 0 immediately, without waiting for the clock. Here it is driven by T' (the trigger returning to 0), so the display returns to 00.
- **Role:** stores the count. Four flip-flops hold the units digit (0-9) and two hold the tens digit (0-2). The T flip-flop was chosen because an enable is just one AND gate on its input (GeeksforGeeks, 2026).

#### 4. NOR SR latch: built from 2 NOR gates, 1 latch

- **What it is:** two cross-coupled NOR gates that remember a single bit (Urias, 2025).
- **Behaviour:**

| S   | R   | Q         |
| --- | --- | --------- |
| 0   | 0   | holds     |
| 0   | 1   | 0         |
| 1   | 0   | 1         |
| 1   | 1   | forbidden |

- **Role:** the alert memory. The detector output is only 1 for one second, but the alert must stay on, so the latch remembers it until T returns to 0. Its Q output drives the ALERT LED, and its second output (Q') provides EN = ALERT' to freeze the counter, so no extra NOT gate is needed for the enable.

### Logic gates (combinational)

#### 5. AND gate: 2-input (4 + 8 = 12) and 3-input (4 + 1 = 5)

- **Behaviour:** output is 1 only when all inputs are 1.
- **Role:** builds the product terms of the simplified equations: the counter's T inputs, the carry, the tens toggle, the detector, and the decoder terms.

#### 6. OR gate: 2 to 5 inputs, 8 units

- **Behaviour:** output is 1 when any input is 1.
- **Role:** combines product terms into sums, for the T3 equation and for each decoder segment.

#### 7. NOT gate (inverter): 7 units

- **Behaviour:** output is the opposite of the input.
- **Role:** produces the complemented signals such as Q3', T', and B', C', D' in the decoder, plus U1' and U0' in the tens decoder.

#### 8. NOR gate: 2-input, 3 units (2 in the latch, 1 in the tens decoder)

- **Behaviour:** output is 1 only when all inputs are 0. It is an OR followed by a NOT.
- **Role:** forms the SR latch and segment f of the tens digit.

#### 9. Constant 1: Constant, 1 unit

- **Role:** holds the tens digit's segment b permanently on, since digits 0, 1 and 2 all use it.

### Output devices

#### 10. 7-segment display: 7-Segment Display, 2 units

- **What it is:** seven LED segments (a–g) arranged so that lighting the right ones forms a decimal digit (Electronics Tutorials, n.d.). The Logisim display is common-cathode with active-high inputs, so a 1 lights a segment (A9).
- **Role:** one unit shows the tens digit and one shows the units digit. They are driven by our own decoder logic, not the Hex Digit Display, because the brief requires us to build combinational functions ourselves.

#### 11. Alert LED: LED, 1 unit

- **Role:** lights when the alert latch is set, and stays lit until T returns to 0. A buzzer was considered but not used (see Section 3).

## 4.3 Supporting and test items

| Item                                                            | Purpose                                                                       |
| --------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| Splitter                                                        | Groups or separates the counter bits on one wire                              |
| Tunnels (Wiring → Tunnel) and labels                            | A tunnel connects only to tunnels with exactly the same label, so a signal can reach a distant gate without a long wire crossing others. Used in `decoder_units` (`L_` literal and `T_` term tunnels) and in both counters. Labels count towards the logic diagram marks |
| Output pins and probes                                          | Let us read the counter bits during testing                                   |
| Logisim-evolution                                               | The simulator used for the build, tests and timing diagram                    |
| Stopwatch                                                       | Proves the display runs at 1 second per count over 20 counts                  |
| Computer with Logisim-evolution (same version on both machines) | Needed so both members can open the same `.circ` file                         |

## 4.4 Gate totals by block

| Block               | Gates                                        |
| ------------------- | -------------------------------------------- |
| Counter and control | 4 AND3, 4 AND2, 1 OR2, 2 NOR2 (latch), 2 NOT |
| Units decoder       | 8 AND2, 1 AND3, 7 OR, 3 NOT                  |
| Tens decoder        | 1 NOR2, 2 NOT, 1 constant                    |
| Flip-flops          | 6 T flip-flops                               |
| **Total**           | **12 AND2, 5 AND3, 8 OR, 7 NOT, 3 NOR2, 1 constant, 6 T flip-flops** |

Each count follows directly from the simplified equations in Sections 5 and 6 and matches the gates in the Logisim file. Shared product terms are built once and reused: B'D' and CD' are each shared by several decoder segments. In the units counter, the carry C = EN·Q3·Q0 is built as its own 3-input AND gate rather than reusing the Q3·Q0 term inside T3 (Section 6.2 explains why).

---

# Truth & State Tables

This section gives the truth table or state table for the whole system and for each block. Combinational blocks (detector, control, decoders) have truth tables; sequential blocks (counter, latch) have state tables, and the counter also has excitation tables, which are needed to design it from T flip-flops. The tables are simplified in Section 6.

## 5.1 Notation

| Symbol | Meaning |
|---|---|
| **T** | Trigger input (1 = heart rate changed, 0 = normal) |
| **CLK** | 1 Hz clock |
| **Q3 Q2 Q1 Q0** | Units digit flip-flops (Q3 = most significant bit) |
| **U1 U0** | Tens digit flip-flops (U1 = most significant bit) |
| **T0–T3, TU0, TU1** | Toggle inputs of the units and tens flip-flops (not to be confused with the trigger T) |
| **EN** | Count enable (1 = count, 0 = freeze) |
| **C** | Carry from the units digit to the tens digit |
| **CLR** | Asynchronous clear for all flip-flops |
| **DET** | Limit detector output (1 at a count of 21) |
| **S, R** | Set and reset inputs of the alert latch |
| **ALERT** | Alert latch output, drives the LED |
| **A B C D** | Inputs of the units decoder, where A = Q3, B = Q2, C = Q1, D = Q0 |
| **a–g** | 7-segment display segments |
| **X** | Don't-care (the input combination never occurs) |

## 5.2 Complete system

This table shows how the whole system responds to the trigger, the current count and the alert. It summarises the behaviour that the individual block tables below must produce.

| T | Present count | ALERT | Next count (after clock edge) | Next ALERT | Display | Meaning |
|---|---|---|---|---|---|---|
| 0 | any | any | 00 (immediately) | 0 | 00 | Heart rate normal: counter and alert cleared |
| 1 | 00–19 | 0 | present + 1 | 0 | 00–19 | Counting, no alert yet |
| 1 | 20 | 0 | 21 | 1 | 20 → 21 | Limit exceeded: alert set |
| 1 | 21 | 1 | 21 | 1 | 21 | Count frozen, alert held on |

Counts 22–99 can never occur, because the count freezes at 21 (A4).

## 5.3 T flip-flop characteristic and excitation tables

The **characteristic table** gives the next state for each input:

| T | Q | Q+ | Action |
|---|---|---|---|
| 0 | 0 | 0 | Hold |
| 0 | 1 | 1 | Hold |
| 1 | 0 | 1 | Toggle |
| 1 | 1 | 0 | Toggle |

The **excitation table** works the other way: it gives the T input needed to move from the present state Q to a required next state Q+. It is used to fill in the counter's excitation tables below.

| Q | Q+ | T |
|---|---|---|
| 0 | 0 | 0 |
| 0 | 1 | 1 |
| 1 | 0 | 1 |
| 1 | 1 | 0 |

In short, T = 1 exactly when the bit must change (T = Q ⊕ Q+).

## 5.4 Units counter (BCD, mod-10): state and excitation table

Each row gives the present state, the next state, and the T input each flip-flop needs (from Section 5.3). The table is for EN = 1. When EN = 0, every T input is 0 and the counter holds its state.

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

States 10–15 can never occur in BCD, so they are don't-cares.

## 5.5 Carry: detecting units = 9

The tens digit must advance only when the units digit rolls over from 9 to 0. Among the valid BCD values 0–9, Q3 = 1 only for 8 and 9, and of those only 9 has Q0 = 1:

| Units digit | Q3 | Q0 | Units = 9 |
|---|---|---|---|
| 0–7 | 0 | any | 0 |
| 8 | 1 | 0 | 0 |
| 9 | 1 | 1 | 1 |

So the carry only needs Q3 and Q0, combined with the enable: C = 1 when EN = 1 and the units digit is 9.

## 5.6 Tens counter (0–2): state and excitation table

| C | U1U0 | Next U1U0 | TU1 | TU0 | Note |
|---|---|---|---|---|---|
| 0 | any | same | 0 | 0 | No carry: hold |
| 1 | 00 | 01 | 0 | 1 | 09 → 10 |
| 1 | 01 | 10 | 1 | 1 | 19 → 20 |
| 1 | 10 | — | X | X | Would be 29 → 30, which never occurs |
| 1 | 11 | — | X | X | Unused state (tens digit never reaches 3) |

## 5.7 Limit detector (count = 21)

With the count frozen at 21, the only reachable counts with a tens digit of 2 are 20 and 21. They differ only in Q0, and the tens digit is 2 exactly when U1 = 1. So only U1 and Q0 need to be checked, not all eight bits:

| Count | U1  | Q0  | DET |
| ----- | --- | --- | --- |
| 0–19  | 0   | any | 0   |
| 20    | 1   | 0   | 0   |
| 21    | 1   | 1   | 1   |

## 5.8 Alert latch (NOR SR latch)

**Latch state table:**

| S | R | Q (ALERT) next | Q' | Action |
|---|---|---|---|---|
| 0 | 0 | Q (unchanged) | Q' (unchanged) | Hold |
| 0 | 1 | 0 | 1 | Reset |
| 1 | 0 | 1 | 0 | Set |
| 1 | 1 | — | — | Forbidden (both outputs 0) |

**How the latch is connected:** S = DET, R = T'.

| T | DET | S | R | ALERT | Meaning |
|---|---|---|---|---|---|
| 0 | 0 | 0 | 1 | 0 | Heart rate normal: alert cleared |
| 1 | 0 | 0 | 0 | unchanged | Counting (or frozen with the alert already on) |
| 1 | 1 | 1 | 0 | 1 | Count reached 21: alert set |
| 0 | 1 | — | — | — | Cannot occur |

The forbidden input S = R = 1 never occurs. R = 1 needs T = 0, and T = 0 clears the counter immediately, so DET (and therefore S) is already 0.

## 5.9 Control

| T   | ALERT | Action                  | CLR | EN  |
| --- | ----- | ----------------------- | --- | --- |
| 0   | X     | Clear counter and latch | 1   | X   |
| 1   | 0     | Count                   | 0   | 1   |
| 1   | 1     | Freeze at 21            | 0   | 0   |

EN is a don't-care when T = 0, because the asynchronous clear overrides the clock.

## 5.10 Units BCD-to-7-segment decoder

Inputs A B C D are Q3 Q2 Q1 Q0 (A = MSB). Outputs are active-high for a common-cathode display, and 9 is drawn with segment d lit (A9).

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

## 5.11 Tens BCD-to-7-segment decoder

The tens digit only shows 0, 1 or 2, so this decoder has just two inputs (U1 U0). State 11 never occurs and is a don't-care.

| Digit | U1U0 | a | b | c | d | e | f | g |
|---|---|---|---|---|---|---|---|---|
| 0 | 00 | 1 | 1 | 1 | 1 | 1 | 1 | 0 |
| 1 | 01 | 0 | 1 | 1 | 0 | 0 | 0 | 0 |
| 2 | 10 | 1 | 1 | 0 | 1 | 1 | 0 | 1 |
| — | 11 | X | X | X | X | X | X | X |

---

# Simplification

Each table from Section 5 is simplified here using Karnaugh maps (K-maps), with Boolean algebra where it helps. Every K-map uses Gray-code order (00, 01, 11, 10) so that neighbouring cells differ by one bit. Cells marked **X** are don't-cares: input combinations that can never occur, which may be treated as 1 or 0, whichever gives larger groups. The minterm number of a cell is shown as m*n*, where *n* is the binary value of the inputs.

%% For the final submission, add hand-drawn or Logisim (Project → Analyze Circuit) K-map images with the groups circled, next to each table below. %%

## 6.1 Units counter (T inputs)

All four maps have rows Q3Q2 and columns Q1Q0. They are taken from the T3–T0 columns of Section 5.4 (EN = 1). States 10–15 (m10–m15) never occur in BCD, so they are don't-cares.

**T0** (1 in every valid row):

| Q3Q2 \ Q1Q0 | 00 | 01 | 11 | 10 |
|---|---|---|---|---|
| 00 | 1 | 1 | 1 | 1 |
| 01 | 1 | 1 | 1 | 1 |
| 11 | X | X | X | X |
| 10 | 1 | 1 | X | X |

- One group covers the whole map, so **T0 = 1**. The units bit Q0 toggles on every clock pulse.

**T1** (1 at counts 1, 3, 5, 7):

| Q3Q2 \ Q1Q0 | 00 | 01 | 11 | 10 |
|---|---|---|---|---|
| 00 | 0 | 1 | 1 | 0 |
| 01 | 0 | 1 | 1 | 0 |
| 11 | X | X | X | X |
| 10 | 0 | 0 | X | X |

- Group of four: m1, m3, m5, m7 (top two rows, middle two columns) gives **Q3'Q0**.
- The larger group "Q0" (both middle columns, all rows) cannot be used, because it would include m9, which must be 0. Without this, the counter would go 9 → 11 instead of 9 → 0.
- **T1 = Q3'·Q0**

**T2** (1 at counts 3 and 7):

| Q3Q2 \ Q1Q0 | 00 | 01 | 11 | 10 |
|---|---|---|---|---|
| 00 | 0 | 0 | 1 | 0 |
| 01 | 0 | 0 | 1 | 0 |
| 11 | X | X | X | X |
| 10 | 0 | 0 | X | X |

- Group of four: the whole Q1Q0 = 11 column, m3, m7, m15, m11 (using the don't-cares m15 and m11), gives **Q1Q0**.
- **T2 = Q1·Q0**

**T3** (1 at counts 7 and 9):

| Q3Q2 \ Q1Q0 | 00 | 01 | 11 | 10 |
|---|---|---|---|---|
| 00 | 0 | 0 | 0 | 0 |
| 01 | 0 | 0 | 1 | 0 |
| 11 | X | X | X | X |
| 10 | 0 | 1 | X | X |

- Group 1: m7 + m15 (don't-care) gives **Q2Q1Q0**. m7 cannot join a group of four, because its other neighbours (m3, m5, m6) are all 0.
- Group 2: m9 + m11, m13, m15 (don't-cares) gives **Q3Q0**.
- **T3 = Q2·Q1·Q0 + Q3·Q0**

**Adding the enable.** When EN = 0, every T input must be 0 so that the counter holds (Section 5.4). Each equation is therefore ANDed with EN:

| Flip-flop | Final equation |
|---|---|
| T0 | **EN** |
| T1 | **EN · Q3' · Q0** |
| T2 | **EN · Q1 · Q0** |
| T3 | **EN · (Q2·Q1·Q0 + Q3·Q0)** |

The carry uses the same Q3·Q0 product, but in the circuit it has its own gate (Section 6.2). With D flip-flops, the enable would instead need each D input to choose between the next state and the present state (D = EN·Q+ + EN'·Q), which is a 2-to-1 multiplexer per bit. This is one reason T flip-flops were chosen. Without the don't-cares for states 10–15, T3 alone would need the full terms Q3'Q2Q1Q0 + Q3Q2'Q1'Q0.

## 6.2 Carry (units = 9)

Without simplification, "units = 9" is the full minterm Q3·Q2'·Q1'·Q0 (binary 1001). On a K-map (rows Q3Q2, columns Q1Q0), the only 1 is m9:

| Q3Q2 \ Q1Q0 | 00 | 01 | 11 | 10 |
|---|---|---|---|---|
| 00 | 0 | 0 | 0 | 0 |
| 01 | 0 | 0 | 0 | 0 |
| 11 | X | X | X | X |
| 10 | 0 | 1 | X | X |

- Group of four: m9 + m11, m13, m15 (don't-cares) gives **Q3Q0**. The four-literal term reduces to two literals.
- With the enable: **C = EN · Q3 · Q0**, built as one 3-input AND gate.

T3 also contains the product Q3·Q0, so the carry could have been built as EN AND (that Q3·Q0 term), using a 2-input gate instead of a 3-input one. The circuit keeps the carry on its own 3-input gate instead. The result is the same function and the same number of gates; only one gate has an extra input. Keeping it separate means the carry, which the tens counter depends on, can be read and tested on its own without tracing it back through the T3 logic. It also makes the equation C = EN·Q3·Q0 appear directly as one gate in Figure 7.3.

## 6.3 Tens counter (TU1, TU0)

When C = 0 both inputs are 0 (hold), so each input is C ANDed with a function of U1U0. The maps below are for C = 1 (from Section 5.6), with rows U1 and columns U0. State 10 is a don't-care because 29 → 30 never happens, and state 11 never occurs.

**TU0:**

| U1 \ U0 | 0 | 1 |
|---|---|---|
| 0 | 1 | 1 |
| 1 | X | X |

- The whole map is one group, so the function is 1: **TU0 = C**.

**TU1:**

| U1 \ U0 | 0 | 1 |
|---|---|---|
| 0 | 0 | 1 |
| 1 | X | X |

- Group: the U0 = 1 column (01 and the don't-care 11) gives **U0**, so **TU1 = C · U0**.

## 6.4 Limit detector

Without simplification, recognising 21 (tens 0010, units 0001) means checking all eight counter bits. With our tens digit (U1U0 = 10) that is still a six-literal term:

DET = U1·U0'·Q3'·Q2'·Q1'·Q0

Because the count freezes at 21 (A4), every count with U1 = 1 other than 20 and 21 can never occur, and U1U0 = 11 never occurs either. All those combinations are don't-cares. That leaves only the U1 and Q0 bits to tell 21 apart from the reachable counts. On a K-map of U1 (rows) and Q0 (columns), using the reachable counts from Section 5.7:

| U1 \ Q0 | 0 | 1 |
|---|---|---|
| 0 | 0 (counts 0–19) | 0 (counts 0–19) |
| 1 | 0 (count 20) | 1 (count 21) |

- The single 1 gives **DET = U1 · Q0**: one 2-input AND gate instead of a six-input comparison.

## 6.5 Control and alert latch

**CLR:** from Section 5.9, CLR is 1 exactly when T = 0, so **CLR = T'** (one NOT gate). No K-map is needed.

**EN:** K-map from Section 5.9 (rows T, columns ALERT):

| T \ ALERT | 0 | 1 |
|---|---|---|
| 0 | X | X |
| 1 | 1 | 0 |

- Group: the ALERT = 0 column (the 1 and the don't-care above it) gives **EN = ALERT'**. T is not needed, because when T = 0 the asynchronous clear overrides everything.
- ALERT' is taken from the latch's second output (Q'), so EN needs no extra gate.

**Alert latch:** the latch itself cannot be simplified further; it is the two cross-coupled NOR gates:

- ALERT = Q = (R + Q')'
- Q' = (S + Q)'

with S = **DET** and R = **T'**. R uses the same NOT gate as CLR, so the latch adds no extra gates apart from its two NORs.

## 6.6 Units BCD-to-7-segment decoder

All seven maps have rows AB and columns CD, with A = Q3, B = Q2, C = Q1, D = Q0. They are taken from the columns of Section 5.10. m10–m15 are don't-cares.

**Segment a** (1 at 0, 2, 3, 5, 6, 7, 8, 9):

| AB \ CD | 00 | 01 | 11 | 10 |
|---|---|---|---|---|
| 00 | 1 | 0 | 1 | 1 |
| 01 | 0 | 1 | 1 | 1 |
| 11 | X | X | X | X |
| 10 | 1 | 1 | X | X |

- **A**: bottom two rows (m8–m15), covers 8, 9
- **C**: two right-hand columns, covers 2, 3, 6, 7
- **BD**: m5, m7, m13, m15, covers 5, 7
- **B'D'**: the four corners m0, m2, m8, m10, covers 0, 2, 8
- **a = A + C + BD + B'D'**

**Segment b** (0 only at 5 and 6):

| AB \ CD | 00 | 01 | 11 | 10 |
|---|---|---|---|---|
| 00 | 1 | 1 | 1 | 1 |
| 01 | 1 | 0 | 1 | 0 |
| 11 | X | X | X | X |
| 10 | 1 | 1 | X | X |

- **B'**: top and bottom rows (m0–m3, m8–m11), covers 0, 1, 2, 3, 8, 9
- **C'D'**: the CD = 00 column, covers 4 (and 0, 8)
- **CD**: the CD = 11 column, covers 7 (and 3)
- **b = B' + C'D' + CD**

**Segment c** (0 only at 2):

| AB \ CD | 00 | 01 | 11 | 10 |
|---|---|---|---|---|
| 00 | 1 | 1 | 1 | 0 |
| 01 | 1 | 1 | 1 | 1 |
| 11 | X | X | X | X |
| 10 | 1 | 1 | X | X |

- **C'**: the two left-hand columns, covers 0, 1, 4, 5, 8, 9
- **D**: the two middle columns, covers 3, 7 (and 1, 5, 9)
- **B**: the middle two rows, covers 6 (and 4, 5, 7)
- **c = B + C' + D**. No AND gates are needed, since every term is a single literal.

**Segment d** (0 at 1, 4, 7):

| AB \ CD | 00 | 01 | 11 | 10 |
|---|---|---|---|---|
| 00 | 1 | 0 | 1 | 1 |
| 01 | 0 | 1 | 0 | 1 |
| 11 | X | X | X | X |
| 10 | 1 | 1 | X | X |

- **A**: bottom two rows, covers 8, 9
- **B'D'**: the four corners, covers 0, 2, 8
- **B'C**: m2, m3, m10, m11, covers 2, 3
- **CD'**: the CD = 10 column, covers 6 (and 2)
- **BC'D**: m5 + m13 (don't-care), covers 5. This is a group of only two, because m5's other neighbours (m1, m4, m7) are all 0.
- **d = A + B'C + B'D' + CD' + BC'D**

**Segment e** (1 only at 0, 2, 6, 8):

| AB \ CD | 00 | 01 | 11 | 10 |
|---|---|---|---|---|
| 00 | 1 | 0 | 0 | 1 |
| 01 | 0 | 0 | 0 | 1 |
| 11 | X | X | X | X |
| 10 | 1 | 0 | X | X |

- **B'D'**: the four corners, covers 0, 2, 8
- **CD'**: the CD = 10 column, covers 6 (and 2)
- **e = B'D' + CD'**

**Segment f** (0 at 1, 2, 3, 7):

| AB \ CD | 00 | 01 | 11 | 10 |
|---|---|---|---|---|
| 00 | 1 | 0 | 0 | 0 |
| 01 | 1 | 1 | 0 | 1 |
| 11 | X | X | X | X |
| 10 | 1 | 1 | X | X |

- **A**: bottom two rows, covers 8, 9
- **C'D'**: the CD = 00 column, covers 0 (and 4, 8)
- **BC'**: m4, m5, m12, m13, covers 4, 5
- **BD'**: m4, m6, m12, m14, covers 6 (and 4)
- **f = A + C'D' + BC' + BD'**

**Segment g** (0 at 0, 1, 7):

| AB \ CD | 00 | 01 | 11 | 10 |
|---|---|---|---|---|
| 00 | 0 | 0 | 1 | 1 |
| 01 | 1 | 1 | 0 | 1 |
| 11 | X | X | X | X |
| 10 | 1 | 1 | X | X |

- **A**: bottom two rows, covers 8, 9
- **B'C**: m2, m3, m10, m11, covers 2, 3
- **BC'**: m4, m5, m12, m13, covers 4, 5
- **CD'**: the CD = 10 column, covers 6 (and 2)
- **g = A + B'C + BC' + CD'**

**Summary and shared terms**

| Segment | Expression                  |
| ------- | --------------------------- |
| a       | A + C + BD + B'D'           |
| b       | B' + C'D' + CD              |
| c       | B + C' + D                  |
| d       | A + B'C + B'D' + CD' + BC'D |
| e       | B'D' + CD'                  |
| f       | A + C'D' + BC' + BD'        |
| g       | A + B'C + BC' + CD'         |

The seven equations use 16 product terms in total, but only **9 are different**: BD, B'D', C'D', CD, B'C, CD', BC', BD' (2-input ANDs) and BC'D (3-input AND). Each AND gate is built once and its output is shared by every segment that needs it. For example, B'D' feeds a, d and e, and CD' feeds d, e and g. Sharing saves **7 AND gates** (16 − 9). Single-literal terms such as A, B, B', C', D need no AND gate at all. The decoder therefore needs 8 AND2, 1 AND3, 7 OR gates (one per segment) and 3 NOT gates (B', C', D'), matching Section 4.4.

## 6.7 Tens BCD-to-7-segment decoder

Each segment from Section 5.11 is a 2-variable map (rows U1, columns U0), with state 11 as a don't-care.

| Segment | Map (U1U0 = 00, 01, 10, 11) | Group | Equation |
|---|---|---|---|
| a | 1, 0, 1, X | U0 = 0 column (00, 10) | **a = U0'** |
| b | 1, 1, 1, X | whole map | **b = 1** |
| c | 1, 1, 0, X | U1 = 0 row (00, 01) | **c = U1'** |
| d | 1, 0, 1, X | U0 = 0 column | **d = U0'** |
| e | 1, 0, 1, X | U0 = 0 column | **e = U0'** |
| f | 1, 0, 0, X | single cell 00 | **f = U1'·U0'** |
| g | 0, 0, 1, X | U1 = 1 row (10, 11) | **g = U1** |

**Boolean algebra step for f.** By De Morgan's theorem:

f = U1'·U0' = (U1 + U0)'

so segment f is a single 2-input **NOR** gate, instead of an AND gate fed by two inverters.

Segment b is permanently on because digits 0, 1 and 2 all use it, so it is tied to a constant 1. Segments a, d and e share one wire (U0'). The whole tens decoder therefore needs only 2 NOT gates, 1 NOR gate and a constant, compared with 19 gates for a full BCD decoder. This is why a separate, smaller tens decoder was designed rather than reusing the units decoder.

## 6.8 Final equations

| Block | Equations |
|---|---|
| Units counter | T0 = EN; T1 = EN·Q3'·Q0; T2 = EN·Q1·Q0; T3 = EN·(Q2·Q1·Q0 + Q3·Q0) |
| Carry | C = EN·Q3·Q0 |
| Tens counter | TU0 = C; TU1 = C·U0 |
| Limit detector | DET = U1·Q0 |
| Control | CLR = T'; EN = ALERT' |
| Alert latch | S = DET; R = T'; ALERT = (R + Q')'; Q' = (S + ALERT)' |
| Units decoder | a = A + C + BD + B'D'; b = B' + C'D' + CD; c = B + C' + D; d = A + B'C + B'D' + CD' + BC'D; e = B'D' + CD'; f = A + C'D' + BC' + BD'; g = A + B'C + BC' + CD' |
| Tens decoder | a = d = e = U0'; b = 1; c = U1'; f = (U1 + U0)'; g = U1 |

---

# Logic Diagrams

The circuit was built in Logisim-evolution as one project file with a separate subcircuit for each block. Each subcircuit was built directly from the final equations in Section 6.8 and tested on its own before being connected in the main circuit. Pin labels use the names from Section 5.1. The diagrams below were exported with **File → Export Image**.

%% Figures 7.1–7.8 exported 2026-12-08 from the saved .circ (File → Export Image, PNG, printer view, scale 200%). Re-export if a subcircuit changes. %%

| Figure | Subcircuit | Block | Equations from |
|---|---|---|---|
| 7.1 | `decoder_units` | Units BCD-to-7-segment decoder | 6.6 |
| 7.2 | `decoder_tens` | Tens BCD-to-7-segment decoder | 6.7 |
| 7.3 | `units_counter` | Units BCD counter and carry | 6.1, 6.2 |
| 7.4 | `tens_counter` | Tens counter (0–2) | 6.3 |
| 7.5 | `detector` | Limit detector | 6.4 |
| 7.6 | `alert_latch` | Alert latch | 6.5 |
| 7.7 | `control` | Control (clear and enable) | 6.5 |
| 7.8 | `main` | Complete system | All |

## 7.1 Units BCD-to-7-segment decoder

![Figure 7.1: Units BCD-to-7-segment decoder](images/fig7-1-decoder-units.png)
*Figure 7.1: `decoder_units` subcircuit*

**Inputs:** A, B, C, D (= Q3, Q2, Q1, Q0). **Outputs:** segments a–g, labelled `seg_a`–`seg_g` in Logisim, because Logisim labels are not case-sensitive and `a`–`d` would otherwise clash with the inputs `A`–`D`.

Three NOT gates produce B', C' and D', so seven vertical rails (A, B, C, D, B', C', D') feed the gates. The nine product terms (BD, B'D', C'D', CD, B'C, CD', BC', BD' and BC'D) are each built once from an AND gate. Each AND output ends in a named **tunnel** (`T_BD`, `T_BnDn`, … `T_BCnD`, where `n` means "not"), and the single literals the OR gates need are tapped from the rails into tunnels `L_A`, `L_B`, `L_C`, `L_D`, `L_Bn` and `L_Cn`. Each OR gate (one per segment) takes its inputs from tunnels with the same names, so a shared term such as B'D' reaches segments a, d and e without any wire crossing the diagram. In total the decoder uses 8 AND2, 1 AND3, 7 OR and 3 NOT gates.

Tunnels were used after a first version wired the AND outputs to the OR gates directly: where an AND output and an OR input lay on the same row, Logisim merged them into one wire and two outputs ended up driving it (Section 8.4). The `seg_` output pins face West, so that their connection point is on the side where the wires arrive.

## 7.2 Tens BCD-to-7-segment decoder

![Figure 7.2: Tens BCD-to-7-segment decoder](images/fig7-2-decoder-tens.png)
*Figure 7.2: `decoder_tens` subcircuit*

**Inputs:** U1, U0. **Outputs:** segments a–g, labelled `a`–`g` (no label clash here, because the inputs are named U1 and U0).

U0' (one NOT gate) drives segments a, d and e. U1' (one NOT gate) drives c. Segment f is a single NOR gate, (U1 + U0)'. Segment g is wired straight from U1, and segment b is tied to a constant 1.

## 7.3 Units BCD counter and carry

![Figure 7.3: Units BCD counter and carry](images/fig7-3-units-counter.png)
*Figure 7.3: `units_counter` subcircuit*

**Inputs:** CLK, EN, CLR. **Outputs:** Q3, Q2, Q1, Q0 and the carry C.

Four rising-edge T flip-flops share the same clock, which makes the counter synchronous. CLR drives every flip-flop's asynchronous reset (R). The toggle inputs follow Section 6.1: T0 = EN, T1 = EN·Q3'·Q0, T2 = EN·Q1·Q0 and T3 = EN·(Q2·Q1·Q0 + Q3·Q0). The carry C = EN·Q3·Q0 is a separate 3-input AND gate at the bottom of the diagram (Section 6.2). T1 uses a 3-input AND fed by Q3' (from the NOT gate), EN and Q0. T2 is a 3-input AND of EN, Q1 and Q0. T3 is built from a 3-input AND (Q2·Q1·Q0) and a 2-input AND (Q3·Q0) feeding a 2-input OR, followed by a 2-input AND with EN. This subcircuit uses 4 AND3, 2 AND2, 1 OR2 and 1 NOT gate. The flip-flops are labelled FF0–FF3, and tunnels (CLK, EN, CLR, Q0–Q3, T1–T3) carry the shared signals so the feedback wires from the flip-flop outputs to the gates do not cross the diagram.

## 7.4 Tens counter

![Figure 7.4: Tens counter](images/fig7-4-tens-counter.png)
*Figure 7.4: `tens_counter` subcircuit*

**Inputs:** CLK, C, CLR. **Outputs:** U1, U0.

Two T flip-flops (labelled FFU0 and FFU1) on the same clock as the units digit, with R driven by CLR. TU0 is wired straight from the carry C, and TU1 = C·U0 uses one AND2 gate. The tens digit therefore advances only on the clock edge where the units digit rolls over from 9 to 0.

## 7.5 Limit detector

![Figure 7.5: Limit detector](images/fig7-5-detector.png)
*Figure 7.5: `detector` subcircuit*

**Inputs:** U1, Q0. **Output:** DET.

A single AND2 gate: DET = U1·Q0. Only two bits are needed because the count freezes at 21, so 21 is the only reachable count with U1 = 1 and Q0 = 1 (Section 6.4).

## 7.6 Alert latch

![Figure 7.6: Alert latch](images/fig7-6-alert-latch.png)
*Figure 7.6: `alert_latch` subcircuit*

**Inputs:** S (= DET), R (= T'). **Outputs:** ALERT (Q) and ALERT_N (Q').

Two cross-coupled NOR gates. Each gate's output feeds back into one input of the other gate, which is what lets the circuit remember one bit. ALERT drives the LED, and ALERT_N provides the counter's enable.

## 7.7 Control

![Figure 7.7: Control](images/fig7-7-control.png)
*Figure 7.7: `control` subcircuit*

**Inputs:** T, ALERT_N. **Outputs (top to bottom):** EN, R, CLR.

One NOT gate forms T', which drives both CLR (the counters' asynchronous reset) and R (the latch reset). EN is wired straight from ALERT_N. The clock is never gated; the enable acts only through the flip-flops' T inputs.

## 7.8 Complete system

![Figure 7.8: Complete system](images/fig7-8-main.png)
*Figure 7.8: `main`, the complete Heart-Rate Medical Alert circuit*

The main circuit connects the subcircuits as shown in the block diagram (Figure 1.1). It is laid out in three rows, joined by named tunnels (CLK, EN, CLR, CARRY, Q0, U1, R, ALERT_N) instead of long wires. The top row is the units counter and its decoder and display, with the clock (CLOCKmain) below it on the left. The middle row is the tens counter, its decoder and display. The bottom row holds the trigger switch T and the control block, which drives the counters' clear and enable, then the detector, the alert latch and the ALERT LED. The units and tens counters feed their decoders, which drive the two 7-segment displays. The detector reads U1 and Q0 and sets the alert latch, whose output lights the ALERT LED and, through ALERT_N, freezes the count at 21.

**Totals for the complete system:** 6 T flip-flops, 12 AND2, 5 AND3, 8 OR, 7 NOT and 3 NOR2 gates, 1 constant, 2 7-segment displays, 1 LED, 1 input pin and 1 clock (Section 4.4).

---

# Simulation & Testing

## 8.1 Method

Each subcircuit is tested on its own before it is connected in `main`, and the complete system is then tested against the project guide's tests T1–T8.

- **Combinational blocks** (decoders, detector, control) are tested by setting every input combination with the Poke tool and checking the outputs against the truth tables in Section 5.
- **The units decoder** is tested with a temporary test set-up in `main`: four input pins (`ta`–`td`) drive the `decoder_units` block, whose outputs drive a real 7-segment display. Stepping the inputs from 0000 to 1001 must show the digits 0 to 9. A Logisim test vector with the same ten rows is also provided (`logisim/tests/decoder_units_test.txt`, run with **Simulate → Test Vector**).
- **Sequential blocks** (counters, latch) are tested by poking the clock and control inputs and checking each state against the state tables in Section 5.
- **The complete system** runs with the Clock component at 1 tick high and 1 tick low and the tick frequency at 2 Hz, giving a 1 Hz clock (A2).
- **Automated checks.** Besides the screenshots, every block was also checked with Logisim-evolution's command-line mode, which runs without the graphical interface. Test vectors (files listing inputs and expected outputs, one row per step) were written for `decoder_units`, `units_counter`, `tens_counter` and `alert_latch` in `logisim/tests/`. For the sequential blocks the rows are run in order without resetting, so the flip-flops keep their state between rows. The truth tables of `decoder_tens`, `detector` and `control` were printed by Logisim and compared with tables 5.7, 5.9 and 5.11. One script, `logisim/tests/run_all_tests.ps1`, runs all of these. To check that a passing result means something, one expected value was deliberately changed: the test then failed on exactly that row.

%% Status as of 2026-12-08: every subcircuit test in 8.2 has passed, and T1–T7 pass at signal level on the wired main (automated). Still to do: on-screen screenshots of T1–T7 (display and LED), T8 (stopwatch) and the timing diagram. %%

## 8.2 Subcircuit tests

| Test | Subcircuit | Input | Expected | Actual | Result | Evidence |
|---|---|---|---|---|---|---|
| D0 | `decoder_units` | ABCD = 0000 | Display shows 0 (a–f on, g off) | Display shows 0; seg_a–seg_f = 1, seg_g = 0 | **Pass** | Figure 8.1 |
| D2 | `decoder_units` | 0010 | Display shows 2 (a, b, d, e, g) | Display shows 2 | **Pass** | Figure 8.2 |
| D4 | `decoder_units` | 0100 | Display shows 4 (b, c, f, g) | Display shows 4 | **Pass** | Figure 8.3 |
| D5 | `decoder_units` | 0101 | Display shows 5 (segment d on, driven only by BC'D) | Display shows 5; segment d on, so AND gate 9 now works | **Pass** | Figure 8.5 |
| D7 | `decoder_units` | 0111 | Display shows 7 (a, b, c only; d off) | Display shows 7; segment d off, so AND gate 9 no longer fires when C = 1 | **Pass** | Figure 8.4 |
| D9 | `decoder_units` | 1001 | Display shows 9 (all segments except e) | Display shows 9 | **Pass** | Figure 8.6 |
| D1, D3, D6, D8 | `decoder_units` | 0001, 0011, 0110, 1000 | Segments for 1 (b, c), 3 (a, b, c, d, g), 6 (all but b), 8 (all) | Test vector `decoder_units_test.txt`: all 10 digits 0–9 pass (10 of 10 rows), including 1, 3, 6 and 8 | **Pass** | Test vector |
| DT0 | `decoder_tens` | U1U0 = 00 | Display shows 0 (a–f on, g off) | Display shows 0; a–f = 1, g = 0 | **Pass** | Figure 8.7 |
| DT1 | `decoder_tens` | U1U0 = 01 | Display shows 1 (b, c only) | Display shows 1; b = c = 1, others 0 | **Pass** | Figure 8.8 |
| DT2 | `decoder_tens` | U1U0 = 10 | Display shows 2 (a, b, d, e, g) | Display shows 2; c = f = 0 | **Pass** | Figure 8.9 |
| UC1 | `units_counter` | EN = 1, CLR = 0, clock 1 to 9 times | Counts 0001 … 1001; C = 1 only at 1001 | Display 1 after the first pulse; display 9 with Q3Q2Q1Q0 = 1001 and the carry LED on | **Pass** | Figures 8.10, 8.11 |
| UC2 | `units_counter` | one more pulse at 9 | Rolls over 1001 → 0000; C = 0 | Display 0, Q3Q2Q1Q0 = 0000 and the carry LED off, with EN = 1 and CLR = 0 (so the count can only have reached 0 by rolling over) | **Pass** | Figure 8.12 |
| UC3 | `units_counter` | at 5, set EN = 0, then clock | Count holds | Display stayed at 5 (Q3Q2Q1Q0 = 0101) after clock pulses with EN = 0 | **Pass** | Figures 8.14, 8.15 |
| UC4 | `units_counter` | CLR = 1 | Count clears to 0000 at once, without a clock edge | With EN = 0 (so the counter cannot count), CLR = 1 took the count from 5 to 0; it stayed at 0 after CLR returned to 0 | **Pass** | Figure 8.13 |
| TC1 | `tens_counter` | C = 1, CLR = 0, one clock pulse from 0 | 00 → 01; display 1 | U1U0 = 01, display 1 | **Pass** | Figure 8.16 |
| TC2 | `tens_counter` | C = 1, one more pulse | 01 → 10; display 2 | U1U0 = 10, display 2 | **Pass** | Figure 8.17 |
| TC3 | `tens_counter` | at 2, set C = 0, then clock | Count holds at 2 | Test vector `tens_counter_test.txt`: U1U0 stays 10 over two clock edges with C = 0 (10 of 10 rows pass, also repeating TC1, TC2 and TC4) | **Pass** | Test vector |
| TC4 | `tens_counter` | CLR = 1 | Clears to 00 at once, without a clock edge | With C = 0 and CLR = 1, U1U0 = 00 and the display shows 0 | **Pass** | Figure 8.18 |
| DET-00 | `detector` | U1 = 0, Q0 = 0 (counts 0–19) | DET = 0 | DET = 0 | **Pass** | Figure 8.19 |
| DET-01 | `detector` | U1 = 0, Q0 = 1 (counts 0–19) | DET = 0 | DET = 0 | **Pass** | Figure 8.20 |
| DET-10 | `detector` | U1 = 1, Q0 = 0 (count 20) | DET = 0 | DET = 0 | **Pass** | Figure 8.21 |
| DET-11 | `detector` | U1 = 1, Q0 = 1 (count 21) | DET = 1 | DET = 1 | **Pass** | Figure 8.22 |
| L1 | `alert_latch` | S = 0, R = 1 | Reset: ALERT = 0, ALERT_N = 1 | ALERT = 0, ALERT_N = 1 | **Pass** | Figure 8.23 |
| L2 | `alert_latch` | then R = 0 (S = R = 0) | Hold: ALERT = 0, ALERT_N = 1 | ALERT = 0, ALERT_N = 1 | **Pass** | Figure 8.24 |
| L3 | `alert_latch` | then S = 1 (R = 0) | Set: ALERT = 1, ALERT_N = 0 | ALERT = 1, ALERT_N = 0 | **Pass** | Figure 8.25 |
| L4 | `alert_latch` | then S = 0 (S = R = 0) | Hold: ALERT stays 1 | ALERT = 1, ALERT_N = 0 | **Pass** | Figure 8.26 |
| L6 | `alert_latch` | then R = 1 (S = 0) | Reset: ALERT = 0, ALERT_N = 1 | ALERT = 0, ALERT_N = 1 | **Pass** | Figure 8.27 |
| L8a | `alert_latch` | S = 1, R = 1 | Forbidden: both outputs 0 | ALERT = 0, ALERT_N = 0 | **As expected** | Figure 8.28 |
| L8b | `alert_latch` | then S = 0 (R = 1) | Latch settles reset: ALERT = 0, ALERT_N = 1 | ALERT = 0, ALERT_N = 1 | **Pass** | Figure 8.29 |
| CTL-00 | `control` | T = 0, ALERT_N = 0 | EN = 0, R = 1, CLR = 1 (clear) | EN = 0, R = 1, CLR = 1 | **Pass** | Figure 8.30 |
| CTL-01 | `control` | T = 0, ALERT_N = 1 | EN = 1, R = 1, CLR = 1 (clear) | EN = 1, R = 1, CLR = 1 | **Pass** | Figure 8.31 |
| CTL-10 | `control` | T = 1, ALERT_N = 0 | EN = 0, R = 0, CLR = 0 (alert on: count frozen) | EN = 0, R = 0, CLR = 0 | **Pass** | Figure 8.32 |
| CTL-11 | `control` | T = 1, ALERT_N = 1 | EN = 1, R = 0, CLR = 0 (counting) | EN = 1, R = 0, CLR = 0 | **Pass** | Figure 8.33 |

![Figure 8.1: decoder_units test, input 0000](images/test-decoder-units-digit0.png)
*Figure 8.1: `decoder_units` tested in `main` with inputs ta–td = 0000. The display shows 0: segments a–f lit, g off.*

![Figure 8.2: decoder_units test, input 0010](images/test-decoder-units-digit2.png)
*Figure 8.2: inputs ta–td = 0010. The display shows 2: segments a, b, d, e and g lit.*

![Figure 8.3: decoder_units test, input 0100](images/test-decoder-units-digit4.png)
*Figure 8.3: inputs ta–td = 0100. The display shows 4: segments b, c, f and g lit.*

![Figure 8.4: decoder_units test, input 0111](images/test-decoder-units-digit7.png)
*Figure 8.4: inputs ta–td = 0111. The display shows 7: only segments a, b and c lit. Segment d is off, confirming the fix to AND gate 9 (Section 8.4, item 7).*

![Figure 8.5: decoder_units test, input 0101](images/test-decoder-units-digit5.png)
*Figure 8.5: inputs ta–td = 0101. The display shows 5: segments a, c, d, f and g lit. Segment d is driven only by the term BC'D for this input, so this proves AND gate 9 works.*

![Figure 8.6: decoder_units test, input 1001](images/test-decoder-units-digit9.png)
*Figure 8.6: inputs ta–td = 1001. The display shows 9: all segments lit except e.*

The tens decoder was tested the same way, with two temporary input pins driving `decoder_tens` and a second 7-segment display. All three tens-digit values it can ever receive (0, 1, 2) were tested. U1U0 = 11 cannot occur, because the count freezes at 21 (A4).

![Figure 8.7: decoder_tens test, input 00](images/test-decoder-tens-0.png)
*Figure 8.7: `decoder_tens` with U1U0 = 00. The display shows 0: segments a–f lit, g off.*

![Figure 8.8: decoder_tens test, input 01](images/test-decoder-tens-1.png)
*Figure 8.8: `decoder_tens` with U1U0 = 01. The display shows 1: only segments b and c lit.*

![Figure 8.9: decoder_tens test, input 10](images/test-decoder-tens-2.png)
*Figure 8.9: `decoder_tens` with U1U0 = 10. The display shows 2: segments a, b, d, e and g lit. Segment b is lit in all three tests, confirming that tying it to a constant 1 (Section 6.7) is correct.*

The units counter was tested in `main` by driving its CLK, EN and CLR inputs from three test pins (`tclk`, `ten`, `tclr`) and connecting its outputs Q3–Q0 straight into the already-tested `decoder_units`, so the display shows the count. The carry output C drives an LED. Each count needs one full clock pulse (0 → 1 → 0), because the flip-flops change only on the rising edge.

![Figure 8.10: units_counter after one clock pulse](images/test-units-counter-count1.png)
*Figure 8.10: `units_counter` after the first clock pulse (EN = 1, CLR = 0). Q3Q2Q1Q0 = 0001 and the display shows 1; the carry LED is off.*

![Figure 8.11: units_counter at 9 with carry](images/test-units-counter-count9-carry.png)
*Figure 8.11: `units_counter` after nine clock pulses. Q3Q2Q1Q0 = 1001, the display shows 9 and the carry LED is on, because C = EN·Q3·Q0 = 1 only at 9.*

![Figure 8.12: units_counter rollover from 9 to 0](images/test-units-counter-rollover.png)
*Figure 8.12: one more clock pulse after 9. Q3Q2Q1Q0 = 0000, the display shows 0 and the carry LED is off. EN = 1 and CLR = 0, so the counter has rolled over 9 → 0 instead of going on to 10 (1010). This is the mod-10 behaviour from the state table (Section 5.4).*

![Figure 8.13: units_counter after a clear](images/test-units-counter-clear.png)
*Figure 8.13: the display showed 5 with EN = 0, so clock pulses could not change the count. CLR was set to 1 and the display went to 0 straight away, because CLR drives the flip-flops' asynchronous reset. The screenshot was taken after CLR was set back to 0; with EN = 0 the count stays at 0.*

![Figure 8.14: units_counter at 5 before the hold test](images/test-units-counter-hold-before.png)
*Figure 8.14: hold test, before. EN = 1, CLR = 0, and the counter has been clocked to 5 (Q3Q2Q1Q0 = 0101).*

![Figure 8.15: units_counter holding at 5 with EN = 0](images/test-units-counter-hold-after.png)
*Figure 8.15: hold test, after. EN = 0 (its wire is dark) and the clock has been pulsed, but the count is still 5. With EN = 0 every T input is 0 (T0 = EN, and T1–T3 each include EN), so no flip-flop toggles. This is the mechanism that freezes the count at 21 in the full system (A4).*

The tens counter was tested the same way: three test pins (`tclk2`, `tcar`, `tclr2`) drive its CLK, C and CLR inputs, and its outputs U1 and U0 feed the already-tested `decoder_tens`, so the tens display shows the count. In the full system, C comes from the units counter's carry, so the tens digit only advances on the pulse where the units digit rolls over from 9 to 0.

![Figure 8.16: tens_counter after one pulse with C = 1](images/test-tens-counter-count1.png)
*Figure 8.16: `tens_counter` after one clock pulse with C = 1 and CLR = 0. U1U0 = 01 and the tens display shows 1.*

![Figure 8.17: tens_counter after two pulses with C = 1](images/test-tens-counter-count2.png)
*Figure 8.17: after a second pulse with C = 1, U1U0 = 10 and the display shows 2. TU1 = C·U0 = 1 on this pulse, so U1 toggles while U0 toggles back to 0 (Section 6.3).*

![Figure 8.18: tens_counter clear](images/test-tens-counter-clear.png)
*Figure 8.18: CLR = 1 (its wire is bright) with C = 0. U1U0 = 00 and the display shows 0: the asynchronous clear has reset both flip-flops without a clock pulse.*

The limit detector was tested on its own by setting all four combinations of its inputs U1 and Q0 with the Poke tool and comparing DET with table 5.7. DET is 1 only for U1 = Q0 = 1, which is the count 21. In particular, the count 20 (U1 = 1, Q0 = 0) does not raise the alert, as required by A1.

![Figure 8.19: detector test, U1 = 0, Q0 = 0](images/test-detector-00.png)
*Figure 8.19: `detector` with U1 = 0 and Q0 = 0. DET = 0.*

![Figure 8.20: detector test, U1 = 0, Q0 = 1](images/test-detector-01.png)
*Figure 8.20: `detector` with U1 = 0 and Q0 = 1. DET = 0: an odd count below 20 does not trigger the detector.*

![Figure 8.21: detector test, U1 = 1, Q0 = 0](images/test-detector-10.png)
*Figure 8.21: `detector` with U1 = 1 and Q0 = 0 (count 20). DET = 0, so no alert is raised at exactly 20 seconds (A1).*

![Figure 8.22: detector test, U1 = 1, Q0 = 1](images/test-detector-11.png)
*Figure 8.22: `detector` with U1 = 1 and Q0 = 1 (count 21). DET = 1, which sets the alert latch.*

The alert latch was tested by changing one input at a time through the sequence reset → hold → set → hold → reset, and then the forbidden input S = R = 1. The key result is step L4: after S returns to 0, ALERT stays at 1, so the latch remembers the one-second DET pulse and keeps the alert on (A3). With S = R = 1 both outputs are 0, so ALERT_N is no longer the complement of ALERT; this is why the combination is called forbidden. The state the latch settles in afterwards depends on which input is released first: releasing S first (step L8b) leaves the latch reset, while releasing R first leaves it set. In the complete circuit, when T returns to 0, R rises before the cleared counter brings DET (and therefore S) back to 0, so S = R = 1 can last for a few gate delays; S is always released first, so the latch always ends in the reset state.

![Figure 8.23: alert_latch test, reset](images/test-alert-latch-reset.png)
*Figure 8.23: `alert_latch` with S = 0 and R = 1. Reset: ALERT = 0, ALERT_N = 1.*

![Figure 8.24: alert_latch test, hold after reset](images/test-alert-latch-hold-reset.png)
*Figure 8.24: S = R = 0 after the reset. The latch holds ALERT = 0.*

![Figure 8.25: alert_latch test, set](images/test-alert-latch-set.png)
*Figure 8.25: S = 1, R = 0 (count 21 reached). Set: ALERT = 1, ALERT_N = 0.*

![Figure 8.26: alert_latch test, hold after set](images/test-alert-latch-hold-set.png)
*Figure 8.26: S = R = 0 after the set. ALERT stays at 1: the alert remains on after the detector's pulse ends (A3).*

![Figure 8.27: alert_latch test, reset after set](images/test-alert-latch-reset-after-set.png)
*Figure 8.27: R = 1 (T returned to 0). Reset: ALERT = 0, ALERT_N = 1.*

![Figure 8.28: alert_latch test, forbidden input](images/test-alert-latch-forbidden.png)
*Figure 8.28: S = R = 1. Both outputs are 0, so ALERT_N is not the complement of ALERT.*

![Figure 8.29: alert_latch test, release S first](images/test-alert-latch-forbidden-release.png)
*Figure 8.29: S released to 0 while R stays 1. The latch settles in the reset state (ALERT = 0, ALERT_N = 1), as it does in the complete circuit when T returns to 0.*

The control block was tested with all four combinations of its inputs T and ALERT_N (table 5.9). In every case R and CLR are equal and are the opposite of T (one NOT gate drives both through a junction), and EN equals ALERT_N (a plain wire, so EN = ALERT').

![Figure 8.30: control test, T = 0, ALERT_N = 0](images/test-control-00.png)
*Figure 8.30: T = 0, ALERT_N = 0. EN = 0, R = 1, CLR = 1: the heart rate is normal, so the counters and the latch are held clear.*

![Figure 8.31: control test, T = 0, ALERT_N = 1](images/test-control-01.png)
*Figure 8.31: T = 0, ALERT_N = 1. EN = 1, R = 1, CLR = 1: still clearing. EN is 1, but the asynchronous clear overrides counting, which is why EN is a don't-care when T = 0.*

![Figure 8.32: control test, T = 1, ALERT_N = 0](images/test-control-10.png)
*Figure 8.32: T = 1, ALERT_N = 0 (alert on). EN = 0, R = 0, CLR = 0: the count is frozen at 21 and the alert is held.*

![Figure 8.33: control test, T = 1, ALERT_N = 1](images/test-control-11.png)
*Figure 8.33: T = 1, ALERT_N = 1 (no alert yet). EN = 1, R = 0, CLR = 0: the counter counts.*

## 8.3 System tests (complete circuit)

`main` was first tested automatically (117 steps, all passed). A test vector cannot drive a Clock component or read a 7-segment display, so `run_all_tests.ps1` makes a temporary copy of the circuit. In the copy, the Clock is replaced by an input pin and output pins are attached to the existing tunnels Q0, U1, ALERT_N, CARRY, EN, CLR and R. The real circuit file is not changed. This proves the wiring between the blocks. The display and LED still have to be watched on screen, and those screenshots are the evidence for the "Display" part of each test.

| Test                 | Action                          | Expected                                    | Actual (automated, signal level)                                        | Result                                        |
| -------------------- | ------------------------------- | ------------------------------------------- | ----------------------------------------------------------------------- | --------------------------------------------- |
| T1 Idle              | T = 0, clock running            | Display 00, alert off                       | A clock edge with T = 0 leaves Q0 = U1 = 0; CLR = R = 1; ALERT_N = 1    | **Pass** (signal level); screenshot to add    |
| T2 Short fluctuation | T = 1 for about 8 s, then T = 0 | Counts 01…08, then resets to 00, no alert   | Q0 alternates for 8 edges; ALERT_N stays 1; T = 0 clears Q0 and U1      | **Pass** (signal level); screenshot to add    |
| T3 Just under limit  | T = 1 until 20, then T = 0      | No alert, resets to 00                      | At 20, U1 = 1 and Q0 = 0 so DET = 0 and ALERT_N stays 1; T = 0 clears   | **Pass** (signal level); screenshot to add    |
| T4 Sustained change  | T = 1 past 20 s                 | Alert turns on at 21                        | On the 21st edge Q0 = 1, U1 = 1 and ALERT_N falls to 0 at once (EN = 0) | **Pass** (signal level); screenshot to add    |
| T5 After alert       | Keep T = 1                      | Display frozen at 21, alert stays on        | Three more edges: Q0 = 1, U1 = 1 and ALERT_N = 0 unchanged              | **Pass** (signal level); screenshot to add    |
| T6 Recovery          | T = 0 after the alert           | Display 00, alert off                       | T = 0 clears Q0 and U1 and resets the latch (ALERT_N = 1, EN = 1)       | **Pass** (signal level); screenshot to add    |
| T7 Rollovers         | Watch 09 → 10 and 19 → 20       | Tens digit advances once, units return to 0 | CARRY = 1 only at counts 9 and 19; U1 becomes 1 on the edge after 19    | **Pass** (signal level); display check to add |
| T8 Timing            | Stopwatch over 20 counts        | Within about 1 s                            | Needs the real Clock at 2 Hz; cannot be automated                       | Pending                                       |

## 8.4 Problems found during the build and how they were fixed

| # | Date | Symptom | Cause | Fix |
|---|---|---|---|---|
| 1 | 2026-11-30 | Logisim refused the output label `a`: "There exists already a component with this label" | Logisim labels are not case-sensitive, so `a` clashed with the input `A` | Decoder outputs renamed `seg_a`–`seg_g`; flip-flops labelled FF0–FF3 and FFU0/FFU1 |
| 2 | 2026-11-30 | Inputs A–D connected straight to outputs seg_a–seg_d | Input wires were drawn across to the output pins | Redrawn as vertical rails ending below the gates |
| 3 | 2026-12-01 | Red (conflict) and blue (floating) wires in the OR section of `decoder_units` | AND outputs and OR inputs on the same row merged into one wire, and gate 7's output landed on the wrong rail | OR section rebuilt with tunnels (`L_` and `T_` names) |
| 4 | 2026-12-08 | Project → Analyze Circuit showed "-" for every output; the test vector read `U` for every output; the decoder's outputs were blue in `main` | The `seg_` output pins faced East, so their connection point was on the side away from the wires and they never received a value | Output pins set to Facing = West |
| 5 | 2026-12-08 | seg_c, seg_d and seg_f stayed 0 at input 0000 | Those OR gates had fewer inputs than wires, so some wires ended on the gate body and connected to nothing | Number Of Inputs set to 3, 5 and 4 |
| 6 | 2026-12-08 | The display showed the wrong segments | The 7-segment display's pins are ordered g, f, a, b (top) and e, d, c, dp (bottom), not a–g | Display rewired pin by pin |
| 7 | 2026-12-08 | Found by inspecting the saved `.circ` file: AND gate 9 (BC'D) computed B·D, so digit 7 would light segment d | Number Of Inputs left at the default 2, and the C' wire had a gap before the gate | Gate 9 set to 3 inputs and the C' wire redrawn as one continuous wire to the middle input (checked in the saved file). Tests D5 and D7 pass (Figures 8.5 and 8.4) |
| 8 | 2026-12-08 | In `alert_latch`, S was first wired to the NOR gate whose output is ALERT | S and R had been placed on the wrong gates; with this wiring S = 1 would have cleared the alert instead of setting it | Wire removed; R connected to the ALERT gate and S to the ALERT_N gate, as in ALERT = (R + ALERT_N)', ALERT_N = (S + ALERT)' |
| 9 | 2026-12-08 | Every wire in `alert_latch` turned red (E) as soon as the feedback loop was complete | With S = R = 0 the latch had never been set or reset, so each NOR kept changing the other's input and the simulator reported an oscillation | Not a wiring fault: poking R = 1 once resets the latch and it is stable from then on. In `main` this cannot happen, because T = 0 at start-up gives R = 1 (A8) |
| 10 | 2026-12-08 | After the `control` commit (`a4a8dcc`), the `alert_latch` subcircuit in the shared file was empty | The file was saved from an older copy that did not yet contain Romecia's latch, so saving it overwrote her work | Romecia restored `alert_latch` from the earlier commit and kept the new `control` (`1bb07af`). Lesson: pull before opening the `.circ`, and check the other member's subcircuits are still there before committing |

---
# Limitations & Improvements

## 9.1 Limitations of the design

| # | Limitation | Effect | Possible improvement |
|---|---|---|---|
| 1 | The trigger T is a single switch, not a real sensor | The circuit cannot measure heart rate itself; it assumes an external sensor has already decided whether the rate is abnormal, and that the signal is clean (A10) | Add a comparator or threshold stage that produces T from a real sensor signal |
| 2 | The count is fixed at 21 by hard-wired gates (DET = U1·Q0) | Changing the alert time means redesigning the detector | Use a loadable limit (switches plus a magnitude comparator) so the threshold can be set without rewiring |
| 3 | Timing depends on a 1 Hz Logisim clock (A2) | Simulation speed varies with the computer, so "one count per second" is only approximate (test T8 allows about 1 s of error) | Drive the counter from a crystal-based divider in a hardware build |
| 4 | The counter clears as soon as T returns to 0 (A5) | A one-second dip in T restarts the 20 s window, so a brief sensor glitch can delay a real alert | Add debouncing (A10) or a short grace period before clearing |
| 5 | The alert is a single LED | No sound, and no record of when or how often alerts happened | Add a buzzer output and an event counter |
| 6 | The NOR latch has a forbidden state (S = R = 1) and oscillates if it starts with S = R = 0 | Safe in `main` only because T = 0 at start-up gives R = 1 (A8, problem 9 in 8.4) | Use a D flip-flop with a proper reset, or a power-on reset pulse |
| 7 | The count freezes at 21 and the tens digit only has two flip-flops (A4) | The display cannot show how long the abnormal rate lasted after the alert | Extend the tens counter to mod-10 and keep counting after the alert, if that information is wanted |
| 8 | The alert can only be cleared by T returning to 0; there is no acknowledge button (A3, A7) | A carer cannot silence the alert while the rate is still abnormal | Add an acknowledge input that resets the latch but leaves the count frozen |

## 9.2 Limitations of the project process

**Learning Logisim-evolution.** The biggest limitation was that neither of us had used Logisim before this project. A large share of the build time went into learning the tool rather than the logic. Most of the problems in table 8.4 are tool problems, not design errors:

- Labels are not case-sensitive, so the output `a` clashed with the input `A` (problem 1).
- Pin direction (Facing) decides where the connection point is. Output pins facing the wrong way never received a value, and every output read "-" or `U` (problem 4).
- Gates default to 2 inputs, and a wire that ends on the gate body connects to nothing. This silently dropped inputs to the OR gates and to AND gate 9 (problems 5 and 7).
- The 7-segment display's pins are not in a–g order (problem 6).
- Simple actions such as using the Poke tool to change an input, reading red (conflict) and blue (floating) wires, and recognising that a red latch was an oscillation, not a wiring fault (problem 9), all had to be learned along the way.

**Sharing one circuit file through Git.** The whole design lives in one `.circ` file, which is XML. When both of us edited it on the same day, Git could not merge the changes cleanly. We had to resolve merge conflicts (commits `30413fb` and `0a5ca21`, 7 Dec) and a "divergent branches" pull error (8 Dec). Logisim also writes an autosave file that was committed by mistake and had to be removed from tracking (`855aa64`). Once, saving from an out-of-date copy of the file wiped a subcircuit the other member had just built, and it had to be restored from Git (problem 10 in 8.4). Better practice would have been to agree who edits which subcircuit, pull before every session, and add the autosave file to `.gitignore` from the start.

**Time.** Most of the building and all of the testing happened between 30 November and 8 December. Because of this, the system tests on the fully wired `main` were only run automatically, at signal level. The on-screen screenshots of T1–T7, the stopwatch timing test T8 and the timing diagram are still to be added. Some later results (decoder digits 1, 3, 6, 8 and the tens_counter hold) also rely on test vectors rather than screenshots.

**Hand-drawn K-maps and the circuit drifting from the report.** The simplification in section 6 was done by hand. The built circuit sometimes drifted from the report. For example, the units counter was built with its own AND3 for the carry, while the report first said Q3·Q0 was shared with T3. This was only noticed when the figures were exported, and the gate counts in sections 4, 6 and 7 had to be corrected afterwards. Using Logisim's Combinational Analysis tool, or counting the gates in the saved file, after each block was built would have caught this earlier.

--- 

# Member Contributions

The dates below come from the project's Git commit history (42 commits from 29 November to 8 December 2026: 26 by Anthony Granston and 16 by Romecia Holness; merge commits are counted for the member who made them).

| Member | Report sections | Logisim work | Testing and evidence | Other |
|---|---|---|---|---|
| **Anthony Granston** | Introduction (29 Nov); Assumptions, Devices & Components, Truth & State Tables, Simplification (30 Nov); Simulation & Testing write-up and test status (8 Dec) | Started the Logisim file and layout (30 Nov); built `decoder_units` (30 Nov); fixed `decoder_units` wiring and AND gate 9 (8 Dec); added `decoder_tens` and `units_counter` to `main` for testing (8 Dec); built `control` (8 Dec); wired the complete system in `main` (8 Dec, work in progress) | Decoder tests (units digits 0, 2, 4, 5, 7, 9; tens 0, 1, 2); counter tests (UC1–UC4, TC1, TC2, TC4); control tests (CTL-00 to CTL-11), all with screenshot evidence (8 Dec) | Set up the repository, README and to-do tracker (29–30 Nov); wrote step-by-step build notes for the subcircuits (30 Nov); resolved merge conflicts and merged both members' work into `main` (7–8 Dec); removed the autosave file from tracking |
| **Romecia Holness** | Design Rationale and the first draft of the Devices & Components and Truth Tables sections (29 Nov); report revisions (29–30 Nov) | Built `decoder_tens` (1 Dec), `units_counter` (2 Dec) and `tens_counter` (5 Dec); built `detector` and `alert_latch` (8 Dec); restored `alert_latch` after it was overwritten by a stale save (8 Dec, problem 10 in 8.4) | Detector tests (DET-00, 01, 10, 11) and all 7 alert_latch steps with screenshot evidence (8 Dec) | Wrote step-by-step build and test notes for `detector`, `alert_latch` and `control` (8 Dec); fixed staging and file issues during the 30 Nov build session |

**Shared work.** Both members agreed the overall design (BCD counters, the count-21 limit and the NOR latch), checked each other's subcircuits when they were merged, and used the same Logisim-evolution version (v5.0.0) so the file opened the same way on both machines.

--- 

# Reference

Burch, C. (n.d.). _Logisim: Library reference_. [http://www.cburch.com/logisim/docs.html](http://www.cburch.com/logisim/docs.html)

Electronics Tutorials. (n.d.). _7-segment display_. AspenCore. [https://www.electronics-tutorials.ws/blog/7-segment-display-tutorial.html](https://www.electronics-tutorials.ws/blog/7-segment-display-tutorial.html)

GeeksforGeeks. (2026, January 14). _T flip flop_. GeeksforGeeks. https://www.geeksforgeeks.org/digital-logic/t-flip-flop/

GeeksforGeeks. (2026, May 1). _Alternating current_. GeeksforGeeks. https://www.geeksforgeeks.org/physics/alternating-current/

Urias, O. M. (2025, March 28). _The S-R Latch (Quickstart tutorial)_. Build Electronic Circuits. https://www.build-electronic-circuits.com/s-r-latch/






---
# Appendix

| Item | Detail |
|---|---|
| Simulation file | `logisim/Group11_HeartRateAlert.circ` |
| Simulator | Logisim-evolution v5.0.0 (both group members use the same version) |
| Subcircuits | `main`, `decoder_units`, `decoder_tens`, `units_counter`, `tens_counter`, `detector`, `alert_latch`, `control` |
| Test vectors | `logisim/tests/decoder_units_test.txt` (digits 0–9), `units_counter_test.txt` (count 0–9, carry, rollover, hold, clear), `tens_counter_test.txt` (0–2, hold, clear), `alert_latch_test.txt` (reset, hold, set, hold, reset) |
| Test runner | `logisim/tests/run_all_tests.ps1`: runs all test vectors, prints the truth tables of `decoder_tens`, `detector` and `control`, and runs the 117-step system test of `main` (T1–T7) without opening the GUI |

**How to run the simulation**

1. Open `logisim/Group11_HeartRateAlert.circ` in Logisim-evolution v5.0.0.
2. Double-click `main` in the circuit list.
3. Choose **Simulate → Auto-Tick Frequency → 2 Hz** (1 tick high + 1 tick low = a 1 Hz clock), then **Simulate → Auto-Tick Enabled** (Ctrl+K).
4. With the Poke tool (hand), click the trigger pin `T` to set it to 1 (heart rate changed) or 0 (normal), and watch the seconds display and the ALERT LED.


