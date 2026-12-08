# Build Guide: `detector`, `alert_latch` and `control` (Logisim-evolution v5.0.0)

Click-by-click guide for building, testing and documenting the last three subcircuits of the Heart-Rate Medical Alert. Everything here comes from the existing repo: build guide sections 2, 5.5–5.8 and 7 (`docs/logic-diagram-build-guide.md`), and report sections 5.1, 5.7–5.9, 6.4–6.5, 6.8, 7.5–7.7 and 8.2 (`docs/Group_11_project_report.md`). **The design is not changed.**

Build in this order: **`detector` → `alert_latch` → `control`**. All three subcircuits already exist in `logisim/Group11_HeartRateAlert.circ` as empty circuits, so you do **not** need to create them.

---

## Check with the group

Places where the report and the build guide do not say exactly the same thing. This guide does **not** pick a side on any of them; it follows the build guide's pin order because that is what the `main` wiring table (5.8) and the reference sketches use. Agree with Anthony, then update whichever document is wrong.

| # | Where | Build guide says | Report says | Effect |
|---|---|---|---|---|
| 1 | `detector` input order | 5.5: inputs top to bottom `Q0`, `U1` | 7.5: "Inputs: U1, Q0"; 8.2 row DET lists "U1, Q0" | Cosmetic only (the AND gate is commutative and `main` is wired by pin name). The report may just be listing them, not giving an order. |
| 2 | `control` output order | 5.7: outputs top to bottom `EN`, `R`, `CLR` | 7.7: "Outputs: CLR, R, EN" | Cosmetic only. Decide which order the Figure 7.7 text should list. |
| 3 | Latch feedback wires | 5.6 step 6: "Draw the two feedback wires crossing **diagonally**" | 7.6: "Two cross-coupled NOR gates" | Logisim only draws horizontal/vertical wires, so a diagonal wire is impossible. This guide draws the cross with right-angle wires (step 5.6 below). Suggest rewording the build guide to "crossing". |
| 4 | Forbidden input S = R = 1 | 5.6: not mentioned | 5.8: "The forbidden input S = R = 1 never occurs … DET (and therefore S) is already 0" | While the count is frozen at 21, S = DET = 1. When T drops to 0, R rises to 1 *before* the cleared counter pulls DET back to 0, so S = R = 1 for a few gate delays. It is harmless, because S falls while R is still 1 and the latch ends in the reset state (tested in step L8 below). The report's "never occurs" may be worth softening to "never lasts longer than a few gate delays, and always ends in the reset state". |
| 5 | Latch equation notation | 6.8 / summary: Q' = (S + **ALERT**)' | 6.5: Q' = (S + **Q**)' | Same thing (ALERT = Q). No action needed, mentioned only so nobody thinks they differ. |
| 6 | Tunnels in `main` | Section 3: use tunnels for `CLK`, `R`, `ALERT_N`, `Q0`, `U1`; 5.8 step 6: tunnels `CLK`, `CLR`, `EN` | — | Both are optional tidying suggestions. Agree on one set before wiring `main`. |

**Noticed outside these three blocks (for Anthony, not part of this task):**
- Flip-flop labels: build guide 5.3/5.4 say `FF_Q0…FF_Q3`, `FF_U0`, `FF_U1`; the report 7.3/7.4 and the build-status table say `FF0–FF3`, `FFU0`, `FFU1` (what the circuit uses). Input order of `units_counter`: guide 5.3 says `EN, CLK, CLR`; report 7.3 and the status table say `CLK, EN, CLR`.
- The build-status table says `main` holds only the decoder test, but commit 483e4a5 added `decoder_tens` and `units_counter` to `main`.
- `docs/Truth Table-Design.md` is empty.
- The comment at the top of report Section 7 points to `local-docs/Logic Diagram Build Guide.md`; the guide is now `docs/logic-diagram-build-guide.md`.

---

## Before you open Logisim (every time)

1. **Message Anthony** that you are about to edit `Group11_HeartRateAlert.circ`. Wait until he confirms he has pushed and closed the file.
2. In the project folder run:
   ```powershell
   git pull
   ```
3. Open `logisim/Group11_HeartRateAlert.circ` in **Logisim-evolution v5.0.0**.
4. After each subcircuit: **Ctrl+S**, close Logisim (or at least stop editing), let Claude check the XML, commit, `git push`, then message Anthony.
5. Never commit `logisim/.Group11_HeartRateAlert.circ.autosave`.

---

## Shared basics (from build guide Section 2)

| You need | Library folder → item | Properties to set |
|---|---|---|
| Input pin | **Wiring → Pin** (or the input-pin icon in the toolbar) | **Type** = Input, **Data Bits** = 1, **Label** = name |
| Output pin | **Wiring → Pin** (or the output-pin icon) | **Type** = Output, **Facing** = **West**, **Data Bits** = 1, **Label** = name |
| AND gate | **Gates → AND Gate** | **Number Of Inputs** = 2, **Data Bits** = 1 |
| NOR gate | **Gates → NOR Gate** | **Number Of Inputs** = 2, **Data Bits** = 1 |
| NOT gate | **Gates → NOT Gate** | **Data Bits** = 1, **Facing** = East |
| Text | Toolbar **"A"** (Text tool) | Click on the canvas and type |

- **Place a component:** click it in the left panel, set its Properties, then click on the canvas. To change it later: Select tool (arrow) → click it → edit Properties.
- **Wire:** drag from the end dot of one pin to another. **Dot = connected**; two wires that cross *without* a dot are **not** connected.
- **Wire colours:** light green = 1, dark green = 0, **blue** = no value yet, **red** = conflict/error.
- **Labels:** must be unique in a circuit and are not case-sensitive; letters, digits and `_` only (so `ALERT_N`, never `ALERT'`).
- **Never** use a gate's **Negate** attributes (input bubbles) instead of a real NOT/NOR gate; the report counts real gates (Section 4.4).
- **Pin order matters for the box in `main`:** inputs appear on the box's left and outputs on its right, in the same top-to-bottom order you place them.
- **Poke tool** = the hand (first toolbar icon). Use it to click input pins between 0 and 1.
- **Screenshot** = **Win + Shift + S**, then save the PNG into `docs/images/` with the exact name given below.

---

## 1. `detector`: limit detector (Figure 7.5)

### 1.1 Purpose
Recognises the count **21** and sends a 1 to the alert latch. It implements **A1** (alert at 21, i.e. more than 20 s) and relies on **A4** (count freezes at 21): because the count can never pass 21, the only reachable count with U1 = 1 and Q0 = 1 is 21, so two bits are enough instead of all eight (report 5.7, 6.4).

### 1.2 Equation
**DET = U1 · Q0** (one 2-input AND gate)

### 1.3 Pins (top to bottom)

| Side | Order | Label | Meaning |
|---|---|---|---|
| Input (left) | 1 | `Q0` | Units digit LSB (from `units_counter` Q0) |
| Input (left) | 2 | `U1` | Tens digit MSB (from `tens_counter` U1) |
| Output (right) | 1 | `DET` | 1 only at count 21 |

### 1.4 Components

| Item | Qty | Properties |
|---|---|---|
| Wiring → Pin (Input) | 2 | Labels `Q0`, `U1` |
| Wiring → Pin (Output) | 1 | Label `DET`, **Facing = West** |
| Gates → AND Gate | 1 | **Number Of Inputs = 2** |
| Text | 2 | Title + equation note |

### 1.5 Step-by-step build
1. In the left **Design** panel, **double-click `detector`**. The canvas is empty.
2. Click **Wiring → Pin**. In Properties set **Type = Input**, **Label = `Q0`**. Click on the left of the canvas (e.g. about 4 grid squares from the left edge, near the top).
3. Click **Wiring → Pin** again, **Type = Input**, **Label = `U1`**. Place it directly **below** `Q0`, about 4 grid dots lower, in the same column.
4. Click **Gates → AND Gate**. Check **Number Of Inputs = 2** in Properties *before* placing. Place it to the right of the pins, roughly level with the gap between them.
5. Click **Wiring → Pin**, **Type = Output**, **Facing = West**, **Label = `DET`**. Place it to the right of the AND gate, level with the gate's output.
6. Wire `Q0`'s end dot to the AND gate's **top** input point.
7. Wire `U1`'s end dot to the AND gate's **bottom** input point.
8. Wire the AND gate's output (the dot at its tip) to the `DET` pin's connection dot (on its **left** side, because it faces West).
9. Toolbar **"A"** → click above the circuit → type the title: `detector: limit detector (count = 21)`.
10. Toolbar **"A"** → click below the circuit → type: `DET = U1·Q0. Only U1 and Q0 are needed because the count freezes at 21 (A4).`
11. **Ctrl+S.**

### 1.6 Common mistakes and how to spot them
| Mistake | How to spot it | Fix |
|---|---|---|
| Wire ends on the gate body, not on an input point | The wire stays blue, or DET never changes | Hover over the gate's inputs to find the two points; redraw the wire to the point |
| `DET` pin faces East | `DET` shows no 0/1 value; in `main` the box output is blue | Select `DET` → **Facing = West** → re-wire to its left side |
| Gate placed with 3 inputs | Gate has three input points; with one unconnected the output stays 0/blue | Select the gate → **Number Of Inputs = 2** |
| Pins in the wrong order (`U1` above `Q0`) | The `detector` box in `main` lists U1 first | Move the pins so `Q0` is on top (see Check with the group #1) |
| Label typo (e.g. `QO` with the letter O, or `det`) | Hover in `main` shows the wrong name | Fix the **Label** in Properties |

### 1.7 Test procedure (test **DET** in report 8.2)
Select the **Poke tool** and click the input pins inside `detector`. Full truth table (report 5.7 / 6.4):

| Case | Q0 (top pin) | U1 (bottom pin) | Count it stands for | Expected DET | Actual DET | Pass? |
|---|---|---|---|---|---|---|
| DET-00 | 0 | 0 | 0–19 (even units) | 0 | | |
| DET-01 | 1 | 0 | 0–19 (odd units) | 0 | | |
| DET-10 | 0 | 1 | 20 | 0 | | |
| DET-11 | 1 | 1 | 21 | **1** | | |

(Case names give **U1 Q0** in that order, matching report table 5.7.)

### 1.8 Evidence
| Save as (in `docs/images/`) | What it shows |
|---|---|
| `test-detector-00.png` | U1 = 0, Q0 = 0 → DET = 0 |
| `test-detector-01.png` | U1 = 0, Q0 = 1 → DET = 0 |
| `test-detector-10.png` | U1 = 1, Q0 = 0 → DET = 0 (count 20: no alert yet) |
| `test-detector-11.png` | U1 = 1, Q0 = 1 → DET = 1 (count 21) |
| `fig7-5-detector.png` | Report Figure 7.5, exported later with **File → Export Image** (build guide Section 7) |

### 1.9 How it connects in `main` (build guide 5.8)
| From | To |
|---|---|
| units_counter **Q0** | detector **Q0** |
| tens_counter **U1** | detector **U1** |
| detector **DET** | alert_latch **S** |

---

## 2. `alert_latch`: NOR SR latch (Figure 7.6)

### 2.1 Purpose
Remembers that the count reached 21. DET is 1 for only one clock period on its own, so the latch keeps ALERT on (**A3**: latched alert, cleared when T = 0). Its second output ALERT_N = ALERT' becomes the counter's enable, which freezes the count at 21 (**A4**). At power-on T = 0 makes R = 1, so the latch always starts reset (**A8**).

### 2.2 Equations
- **S = DET** (set)
- **R = T'** (reset)
- **ALERT = (R + Q')'**, where Q' is `ALERT_N` (top NOR)
- **Q' = ALERT_N = (S + ALERT)'** (bottom NOR)

### 2.3 Pins (top to bottom)

| Side | Order | Label | Meaning |
|---|---|---|---|
| Input (left) | 1 | `S` | Set, from detector DET |
| Input (left) | 2 | `R` | Reset, from control R (= T') |
| Output (right) | 1 | `ALERT` | Latch output Q, drives the LED |
| Output (right) | 2 | `ALERT_N` | Latch output Q', goes to control → EN |

### 2.4 Components

| Item | Qty | Properties |
|---|---|---|
| Wiring → Pin (Input) | 2 | Labels `S`, `R` |
| Wiring → Pin (Output) | 2 | Labels `ALERT`, `ALERT_N`, **Facing = West** |
| Gates → NOR Gate | 2 | **Number Of Inputs = 2** |
| Text | 2 | Title + latch note |

No NOT gate here: ALERT_N comes from the bottom NOR's output for free (report 4.2, 6.5).

### 2.5 Layout (what you are aiming for)

| Gate | Top input | Bottom input | Output goes to |
|---|---|---|---|
| **NOR1** (top) | `R` | feedback from `ALERT_N` (NOR2's output) | `ALERT` pin, and feedback down to NOR2 |
| **NOR2** (bottom) | feedback from `ALERT` (NOR1's output) | `S` | `ALERT_N` pin, and feedback up to NOR1 |

The two feedback wires form an "X" between the gates and cross once **without** a dot. `R` goes to the **top** gate and `S` to the **bottom** gate, even though the `S` pin is above the `R` pin (see step 4).

### 2.6 Step-by-step build
1. **Double-click `alert_latch`** in the Design panel.
2. **Input pins:** Wiring → Pin, **Type = Input**. Place `S` on the left near the top, then `R` directly below it.
3. **Output pins:** Wiring → Pin, **Type = Output**, **Facing = West**. Place `ALERT` on the far right near the top, then `ALERT_N` directly below it.
4. **NOR gates:** Gates → NOR Gate, **Number Of Inputs = 2**. Place **NOR1 (top)** in the middle of the canvas, level with `ALERT`. Place **NOR2 (bottom)** directly below it, level with `ALERT_N`, leaving at least 4–6 grid dots of space between them for the feedback wires.
   - *Pin-order note:* the pins must stay `S` above `R` (that is the box order in `main`), but in the latch `R` feeds the **top** NOR and `S` the **bottom** NOR. Their two wires therefore cross once on the left. That crossing must have **no dot**. (If you prefer, route `S` around the bottom of NOR2 and `R` around the top of NOR1 so they never cross.)
5. **Outputs first:**
   - Wire NOR1's output → `ALERT`.
   - Wire NOR2's output → `ALERT_N`.
6. **Feedback wire 1 (ALERT → NOR2's top input),** drawn as one wire in several drags (release, then start the next drag from the end you just made):
   1. Press on the **middle** of the NOR1 → ALERT wire, about 2 dots right of NOR1, and drag **down** to a row about one third of the way down the gap between the gates (call it row 1).
   2. From there drag **left** along row 1 until you are about 2 dots **left** of the NOR gates' input points.
   3. Drag **down** to the level of NOR2's **top input**, then **right** into NOR2's **top input point**.
   4. A **dot** must appear where you started on the ALERT wire.
7. **Feedback wire 2 (ALERT_N → NOR1's bottom input),** the mirror image:
   1. Press on the middle of the NOR2 → ALERT_N wire, **2 dots further right** than wire 1 started, and drag **up** to a row about two thirds of the way down the gap (row 2, below row 1).
   2. Drag **left** along row 2 to about **4** dots left of the input points (further out than wire 1).
   3. Drag **up** to the level of NOR1's **bottom input**, then **right** into NOR1's **bottom input point**.
   4. A **dot** must appear where you started on the ALERT_N wire.
   - Each wire uses its **own** columns and its **own** row, so they only **cross** (once, where row 2 passes wire 1's left column) and never share a segment. There must be **no dot** at any crossing.
   - Logisim cannot draw diagonal wires; this right-angle cross is the Logisim version of the textbook "X" (see Check with the group #3).
8. **Inputs:**
   - Wire `R` → NOR1's **top** input point.
   - Wire `S` → NOR2's **bottom** input point.
9. Toolbar **"A"** → title above the circuit: `alert_latch: NOR SR latch (ALERT stays on until T = 0)`.
10. Toolbar **"A"** → note below: `NOR SR latch: S = DET (set), R = T' (reset). ALERT = (R + ALERT_N)', ALERT_N = (S + ALERT)'`.
11. **Ctrl+S.**

### 2.7 Common mistakes and how to spot them
| Mistake | How to spot it | Fix |
|---|---|---|
| **Wires blue or red when you first open it** | Both outputs and the feedback wires are blue (unknown) or red, with S = R = 0 | Normal for a latch that has never been set or reset. **Poke R = 1** once, or **Simulate → Reset Simulation**. In `main` it fixes itself because T = 0 at start-up gives R = 1 (A8). |
| Missing junction dot where a feedback wire leaves an output wire | ALERT changes but NOR2's input stays blue; the latch does not hold | Redraw the feedback wire starting **on** the output wire until the dot appears |
| Extra dot where the two feedback wires cross | Red wire (two outputs driving one wire); ALERT and ALERT_N are equal | Delete the crossing segment and redraw so the wires only cross |
| Both feedback verticals in the same column | They merge into one wire → red | Move one of them 2 dots sideways |
| `S` and `R` swapped onto the wrong gates | S = 1 *clears* ALERT and R = 1 *sets* it | `R` must feed the **top** NOR (whose output is ALERT); `S` the **bottom** NOR |
| `ALERT` and `ALERT_N` swapped | After "set" (S = 1), ALERT = 0 and ALERT_N = 1 | `ALERT` must be the output of the gate that has **R** as an input |
| NOR gate left at 3 inputs, or an AND/OR picked by mistake | Output stays blue or wrong | Check the gate type and **Number Of Inputs = 2** |
| "Oscillation apparent" message | Latch flickers / Logisim stops | Happens if both S and R go 1 → 0 at the same moment; **Simulate → Reset Simulation**, then poke one input at a time |

### 2.8 Test procedure (test **SR** in report 8.2)
Open `alert_latch`, **Simulate → Reset Simulation**, select the **Poke tool**, and do these steps **in order**, changing one input at a time (report table 5.8):

| Step | Action | S | R | Expected ALERT | Expected ALERT_N | Meaning | Actual ALERT / ALERT_N | Pass? |
|---|---|---|---|---|---|---|---|---|
| L1 | Poke R → 1 | 0 | 1 | 0 | 1 | Reset (as at power-on, A8) | | |
| L2 | Poke R → 0 | 0 | 0 | 0 | 1 | **Hold** (stays reset) | | |
| L3 | Poke S → 1 | 1 | 0 | **1** | 0 | **Set** (count reached 21) | | |
| L4 | Poke S → 0 | 0 | 0 | **1** | 0 | **Hold**: alert stays on after DET drops (A3) | | |
| L5 | Poke S → 1 | 1 | 0 | 1 | 0 | Set while already set (count frozen at 21, DET stays 1) | | |
| L6 | Poke S → 0, then R → 1 | 0 | 1 | **0** | 1 | **Reset** (T returned to 0) | | |
| L7 | Poke R → 0 | 0 | 0 | 0 | 1 | **Hold** (stays reset) | | |
| L8a | Poke S → 1, then R → 1 | 1 | 1 | 0 | **0** | **Forbidden** input: both outputs 0, so ALERT_N is no longer ALERT' | | |
| L8b | Poke S → 0 (keep R = 1) | 0 | 1 | 0 | 1 | Release S first: the latch ends **reset** | | |

**About the forbidden case (S = R = 1):** the report (5.8) assumes it never occurs, because R = 1 needs T = 0, and T = 0 clears the counter so DET (= S) becomes 0. Step L8 shows what happens if it does for a moment: both outputs are 0, and when S drops while R is still 1 the latch settles in the reset state, which is exactly the order that happens in `main` when T returns to 0 (see Check with the group #4). Never release S and R at the same time; that is the case that can oscillate.

### 2.9 Evidence
| Save as (in `docs/images/`) | Step |
|---|---|
| `test-alert-latch-reset.png` | L1 |
| `test-alert-latch-hold-reset.png` | L2 |
| `test-alert-latch-set.png` | L3 |
| `test-alert-latch-hold-set.png` | L4 (the key "memory" screenshot) |
| `test-alert-latch-reset-after-set.png` | L6 |
| `test-alert-latch-forbidden.png` | L8a |
| `test-alert-latch-forbidden-release.png` | L8b |
| `fig7-6-alert-latch.png` | Report Figure 7.6, exported later with **File → Export Image** |

### 2.10 How it connects in `main` (build guide 5.8)
| From | To |
|---|---|
| detector **DET** | alert_latch **S** |
| control **R** | alert_latch **R** |
| alert_latch **ALERT_N** | control **ALERT_N** |
| alert_latch **ALERT** | the LED (label `ALERT`) |

---

## 3. `control`: clear and enable (Figure 7.7)

### 3.1 Purpose
Turns the trigger and the alert into the three control signals. **CLR = T'** clears both counters when the heart rate returns to normal (A5, A8); **R = T'** clears the alert latch at the same time (A3); **EN = ALERT'** freezes the count at 21 once the alert is set (A4). The clock is never gated: EN acts only through the flip-flops' T inputs (report 1.3, 7.7).

### 3.2 Equations
- **CLR = T'**
- **R = T'** (the same NOT gate as CLR; report 6.5)
- **EN = ALERT'** = `ALERT_N` (a straight wire; ALERT' already comes from the latch)

### 3.3 Pins (top to bottom)

| Side | Order | Label | Meaning |
|---|---|---|---|
| Input (left) | 1 | `T` | Trigger switch |
| Input (left) | 2 | `ALERT_N` | ALERT' from the latch |
| Output (right) | 1 | `EN` | Count enable → units_counter EN |
| Output (right) | 2 | `R` | Latch reset → alert_latch R |
| Output (right) | 3 | `CLR` | Asynchronous clear → both counters' CLR |

### 3.4 Components

| Item | Qty | Properties |
|---|---|---|
| Wiring → Pin (Input) | 2 | Labels `T`, `ALERT_N` |
| Wiring → Pin (Output) | 3 | Labels `EN`, `R`, `CLR`, **Facing = West** |
| Gates → NOT Gate | 1 | **Facing = East**, Data Bits = 1 |
| Text | 2 | Title + equation note |

### 3.5 Step-by-step build
1. **Double-click `control`** in the Design panel.
2. **Input pins:** Wiring → Pin, **Type = Input**. Place `T` on the left near the top, then `ALERT_N` below it.
3. **Output pins:** Wiring → Pin, **Type = Output**, **Facing = West**. Place `EN` on the right near the top, then `R` below it, then `CLR` below `R` (keep 2–3 dots between them).
4. **NOT gate:** Gates → NOT Gate, **Facing = East**. Place it in the middle, roughly level with `R`.
5. **T → NOT:** wire `T` right, then down, into the NOT gate's input.
6. **One wire, two outputs (T' to `R` and `CLR`):**
   1. Wire the NOT gate's output → `R`.
   2. With the Wiring tool, press on the **middle** of that NOT → `R` wire (between the gate and `R`) and drag **down**, then **right** into `CLR`'s connection dot.
   3. A **junction dot** must appear where the branch leaves the wire. No dot = `CLR` not connected.
7. **ALERT_N → EN:** wire `ALERT_N` right, then **up**, then right into `EN`. This wire has to cross the T wire once (T goes down to the lower outputs, ALERT_N goes up to the top output). That crossing must have **no dot**.
8. Toolbar **"A"** → title: `control: clear and enable`.
9. Toolbar **"A"** → note: `CLR = R = T'; EN = ALERT'. The clock is never gated.`
10. **Ctrl+S.**

### 3.6 Common mistakes and how to spot them
| Mistake | How to spot it | Fix |
|---|---|---|
| Missing dot on the T' branch | `R` follows T' but `CLR` stays blue (or the reverse) | Redraw the branch starting **on** the NOT → R wire |
| Dot where ALERT_N crosses the T wire | Red wire; EN, R, CLR all wrong | Delete that crossing segment and redraw so it only crosses |
| Two NOT gates (one for R, one for CLR) | Gate count no longer matches report 4.4 (7 NOT total) | Delete the extra NOT; use one gate with a branch |
| A NOT gate put on ALERT_N | EN = ALERT instead of ALERT' → the counter would only count *after* the alert | EN is a **plain wire** from ALERT_N |
| Output pins facing East | Pin shows no value; in `main` the outputs are blue | **Facing = West** |
| Outputs in the wrong order | The `control` box in `main` lists them differently | Top to bottom `EN`, `R`, `CLR` (see Check with the group #2) |

### 3.7 Test procedure (test **CTL** in report 8.2)
Poke tool, every input combination (report 5.9, 6.5):

| Case | T | ALERT_N | Expected EN | Expected R | Expected CLR | Meaning | Actual EN / R / CLR | Pass? |
|---|---|---|---|---|---|---|---|---|
| CTL-00 | 0 | 0 | 0 | 1 | 1 | Normal heart rate: clear (EN irrelevant, clear overrides) | | |
| CTL-01 | 0 | 1 | 1 | 1 | 1 | Normal heart rate: clear | | |
| CTL-10 | 1 | 0 | **0** | 0 | 0 | Alert on: count **frozen** at 21 | | |
| CTL-11 | 1 | 1 | **1** | 0 | 0 | Counting, no alert yet | | |

Check: **R and CLR always equal each other and are the opposite of T; EN always equals ALERT_N.** The report's table 5.9 is written with ALERT; here the input is ALERT_N = ALERT', so EN = 1 when ALERT_N = 1 (ALERT = 0).

### 3.8 Evidence
| Save as (in `docs/images/`) | Case |
|---|---|
| `test-control-00.png` | T = 0, ALERT_N = 0 |
| `test-control-01.png` | T = 0, ALERT_N = 1 |
| `test-control-10.png` | T = 1, ALERT_N = 0 |
| `test-control-11.png` | T = 1, ALERT_N = 1 |
| `fig7-7-control.png` | Report Figure 7.7, exported later with **File → Export Image** |

### 3.9 How it connects in `main` (build guide 5.8)
| From | To |
|---|---|
| `T` pin | control **T** |
| control **CLR** | units_counter **CLR** and tens_counter **CLR** |
| control **R** | alert_latch **R** |
| control **EN** | units_counter **EN** |
| alert_latch **ALERT_N** | control **ALERT_N** |

---

## After building, verify (Claude reads the saved `.circ` XML)

After each **Ctrl+S**, Claude checks the matching `<circuit name="…">` block in `logisim/Group11_HeartRateAlert.circ`:

**`detector`**
- [ ] Exactly one `AND Gate` and no `inputs` attribute other than 2 (no `inputs` attribute = default 2)
- [ ] Two input `Pin`s labelled `Q0` (upper) and `U1` (lower); one output `Pin` labelled `DET` with `facing = west`
- [ ] Wires: `Q0` and `U1` each reach one AND input point; the AND output point reaches `DET`
- [ ] No other gates; no `negate` attributes; a `Text` title present

**`alert_latch`**
- [ ] Exactly two `NOR Gate`s, both 2-input; no NOT/OR/AND gates
- [ ] Input `Pin`s `S` (upper), `R` (lower); output `Pin`s `ALERT` (upper), `ALERT_N` (lower), both `facing = west`
- [ ] Gate whose output reaches `ALERT` has inputs **R** and **ALERT_N's net** (ALERT = (R + ALERT_N)')
- [ ] Gate whose output reaches `ALERT_N` has inputs **S** and **ALERT's net** (ALERT_N = (S + ALERT)')
- [ ] The two feedback nets are separate (no shared wire point where they cross)

**`control`**
- [ ] Exactly one `NOT Gate`, no other gates
- [ ] Input `Pin`s `T` (upper), `ALERT_N` (lower); output `Pin`s `EN`, `R`, `CLR` top to bottom, all `facing = west`
- [ ] `T` → NOT input; NOT output net reaches **both** `R` and `CLR`
- [ ] `ALERT_N` net reaches `EN` only, and does not touch the T or T' nets

**All three**
- [ ] Labels exactly as in report 5.1 (case and spelling), unique in each circuit
- [ ] Data Bits = 1 everywhere
- [ ] The rest of the file (other subcircuits) is unchanged, and the `.autosave` file is not staged

---

## Docs to update (in the same commit as each subcircuit)

1. **`docs/Project To-do.md`:** tick `detector`, `alert_latch`, `control` in turn, noting which cases passed (e.g. "built and tested; DET-00/01/10/11 pass").
2. **`docs/logic-diagram-build-guide.md`:** update the **Build status** table row `detector`, `alert_latch`, `control` (split it into three rows), with the date and test result.
3. **`docs/Group_11_project_report.md`, Section 8.2:** fill the **Actual**, **Result** and **Evidence** columns of rows **DET**, **SR** and **CTL** (add one row per case if needed, as was done for the decoders), and add the screenshots as figures below the table with captions in the same style as Figures 8.1–8.9. Use the next free Figure 8.x numbers and check with Anthony first, because he is adding decoder and counter figures at the same time.
4. **Report Section 8.4:** add a row for any problem found while building (date, symptom, cause, fix).
5. **Later (with the figure export task):** `fig7-5-detector.png`, `fig7-6-alert-latch.png`, `fig7-7-control.png` into `docs/images/` (build guide Section 7).
