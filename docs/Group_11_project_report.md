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
