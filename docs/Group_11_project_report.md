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
| **Seconds display** | Output (two 7-segment LED digits) | Shows how long, in seconds, the new heart rate has lasted (tens digit and units digit), from 00 up to a maximum of 99 |
| **ALERT** | Output (LED) | Turns on at a count of 21 (more than 20 seconds) and stays on until T returns to 0 |

The circuit also has to **remember** two things:

1. **The elapsed time**, meaning how many seconds T has been at 1. The switch looks exactly the same at second 3 as it does at second 25, so the circuit cannot work this out from the input alone. It has to keep a running count.
2. **Whether the alert has already fired**, so that the alert stays on instead of flashing on for a single second.

## 1.3 Proposed design and rationale

The system is divided into six blocks. Each one is built as a separate Logisim subcircuit and tested on its own before the full system is assembled.

```
              +-----------------+
 T (switch) ->| CONTROL / RESET |------ clear (T') ------+-----------------+
              | (incl. hold at  |                        |                 |
              |  99 detector)   |                        |                 |
              +-----------------+                        |                 |
                      | enable                           v                 v
                      +------------------------->+----------------+  +-------------+
 CLK (1 Hz) ------------------------------------>| SECONDS        |  | ALERT LATCH |--> ALERT LED
                                                 | COUNTER (BCD,  |  +-------------+
                                                 | synchronous,   |         ^ set
                                                 | T flip-flops)  |         |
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

**Why the tens digit uses four flip-flops.** Because the count runs from 00 to 99 (see below), the tens digit must show every digit from 0 to 9. Ten states need four flip-flops, since three flip-flops only give 2³ = 8 states. This makes the tens digit the same mod-10 counter as the units digit, so it is designed once and reused; the tens digit is simply only allowed to advance when the units digit is at 9. We considered a two-flip-flop tens digit, which is enough to show 0, 1 and 2 and would suit a counter that stopped at the alert. We rejected it because the display could then not show how long the changed heart rate lasted beyond the alert.

**Why the alert fires at a count of 21.** The brief says the alert must be raised only if the change lasts *more than* 20 seconds. At a count of 20 the change has lasted 20 seconds, which is not more than 20, so the alert is raised at 21. This also holds up when timing is taken into account. The first clock pulse after T turns on can arrive at any point within the first second, so 20 pulses may span slightly less than 20 seconds, while 21 pulses always span more than 20 seconds. Raising the alert at 21 is therefore faithful to the brief and errs on the side of avoiding false alarms.

**Why the count holds at 99.** After the alert fires, the count keeps going so that the display continues to show how long the changed heart rate has lasted. Two digits can only show up to 99, so the counter needs a rule for what happens next. Letting it wrap around to 00 would need no extra logic, but the display would then claim the change had lasted 0 seconds when it had really lasted over 100, which is misleading on a medical device. We therefore hold the count at 99. A small detector recognizes the count 99 and switches off the counter's enable. The enable is built into the toggle logic of the flip-flops rather than stopping the clock with an AND gate, because gating a clock can produce partial pulses (glitches) that clock the counter at the wrong time.

**Why the alert uses a latch, cleared when T returns to 0.** The limit detector recognizes one specific count (21), so its output is 1 for only one second. A medical alert that switched itself off after one second would be easy to miss. A latch stores the fact that the limit was reached and keeps the alert LED on for as long as the changed heart rate continues, even as the count moves past 21. When T returns to 0, the latch is cleared together with the counter. We considered a separate acknowledge button to clear the alert, but rejected it: it adds an extra input and extra logic, and the brief links the reset directly to the heart rate returning to normal.

**Why the reset is driven by the trigger.** By design, whenever the heart rate returns to normal, whether before or after the 20-second limit, the system resets. T = 0 already means "back to normal", so the same signal is used to clear both the counter and the alert latch. This is done with an **asynchronous clear**: flip-flops in Logisim-evolution have a **Reset** pin that is active-high, so when it is 1 the flip-flop goes to 0 straight away, without waiting for the clock. The trigger therefore only needs to be inverted:

> `CLEAR = T'` (T through one NOT gate)

That one inverter connects to the Reset pin of every counter flip-flop and to the reset of the alert latch, so the whole reset function costs a **single gate**.

**Why the design is modular.** Dividing the system into blocks means each part can be tested on its own, for example the decoder against digits 0 to 9 before it is connected to the counter. It also makes faults easier to find and divides the work clearly between the two group members.

**Why logic is kept to a minimum.** The device is meant to be worn, so fewer gates and flip-flops mean a smaller, cheaper and lower-power circuit. Every block is therefore simplified with Boolean algebra and Karnaugh maps (Section 6).

## 1.4 Summary of operation

1. While T = 0, the counter is held at 00 and the alert is off.
2. When T becomes 1, the counter adds one on every clock pulse, so the display shows how many seconds the changed heart rate has lasted.
3. If T returns to 0 before the count reaches 21, the counter clears to 00 and no alert is given. This is the false-alarm guard.
4. When the count reaches 21, the limit detector sets the alert latch and the ALERT LED turns on. It stays on while the count continues upward.
5. If the changed heart rate continues long enough, the count stops and holds at 99.
6. When T returns to 0, the counter and the alert latch are both cleared, and the system is ready for the next change.

--- 
