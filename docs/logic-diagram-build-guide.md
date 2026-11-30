# Logic Diagram Build Guide (Logisim-evolution v5.0.0)

How to build every logic diagram for the Heart-Rate Medical Alert in Logisim-evolution, click by click, so that the circuits match **exactly** what the report already says in Sections 4–6. Each block becomes one subcircuit, which becomes one figure in Section 7 of the report.

> **Golden rule:** wire every gate from the final equations in report **Section 6.8**, and label every pin with the names from report **Section 5.1**. If the circuit and the report disagree, the marker will notice in the interview.

> **If a menu or attribute name below looks slightly different in your window**, hover over things: Logisim shows a tooltip with the name of every tool, library item and component pin. The library folder names below are taken from your v5.0.0 window.

---

## 0. The design you are building (summary)

| Decision | Value | Report ref |
|---|---|---|
| Alert fires at | count **21** | A1 |
| Clock | **1 Hz** (Clock default 1 tick high / 1 tick low, tick frequency **2 Hz**) | A2 |
| Alert | latched (NOR SR latch), cleared when **T = 0** | A3 |
| After the alert | count **freezes at 21** (EN = ALERT') | A4 |
| Counter | synchronous BCD, **T flip-flops**: 4 for units, 2 for tens | 1.3, 4.1 |
| Display | two 7-segment LED digits, active-high, 9 drawn with segment d | A6, A9 |
| Inputs | T (toggle input pin) and the clock only | A7 |

**Final equations (report 6.8):**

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

> ⚠️ Inside the **units decoder**, `C` means the input Q1. Everywhere else, `C` means the **carry**. Keep them apart by labelling the decoder inputs `A B C D` only inside `decoder_units`, and the carry `C` only in the counter circuits.

---

## 1. Your Logisim window

| Area (in your screenshot) | What it is for |
|---|---|
| **Top toolbar, first icon (hand)** | **Poke tool**: click input pins to flip 0/1 while the circuit runs |
| **Top toolbar, arrow** | **Select tool**: select, move and edit components |
| **Top toolbar, wire icon** | **Wiring tool** (you can also wire with the Select tool by dragging from a pin's end) |
| **Top toolbar, "A"** | **Text tool**: add titles and notes to a diagram |
| **Top toolbar, gate/pin icons** | Shortcuts for Input pin, Output pin and common gates (hover to see each name) |
| **Left panel, Design tab** | The project explorer: your circuits at the top (`main`), then the libraries (**Wiring, Gates, Memory, Input/Output**, …) |
| **Left panel, small toolbar (green +)** | **Add circuit** (the green +). The arrows reorder circuits; the red × deletes one |
| **Left panel, Filter box** | Type a component name (e.g. `T Flip`) to find it fast |
| **Left panel, Properties tab** | The **attributes** of the selected component or tool. You set labels, number of inputs, trigger etc. here |
| **Left panel, Simulate tab** | Simulation controls and the list of running circuits |
| **Canvas (dotted grid)** | Where you build |

**How to place any component:** click it in the library list (left), change its attributes in **Properties** *before* placing if you want, then click on the canvas. To change it later, click it with the Select tool and edit Properties.

**How to wire:** drag from the small dot at the end of one pin to another pin. A wire is **green** (light = 1, dark = 0) when it is working, **blue** when it has no value yet, and **red** when there is a conflict or error.

---

## 2. Component cheat sheet: exactly what to select

These are the only components the design uses (report Section 4.1). Do **not** use anything else (no Counter, no Hex Digit Display, no Decoder, no Register).

| You need                                     | Library folder → item                                       | Attributes to set in **Properties**                                |
| -------------------------------------------- | ----------------------------------------------------------- | ------------------------------------------------------------------ |
| Input pin (T, and inputs inside subcircuits) | **Wiring → Pin** (or the input-pin icon in the top toolbar) | **Output?** = No (input); **Data Bits** = 1; **Label** = e.g. `T`  |
| Output pin (outputs inside subcircuits)      | **Wiring → Pin** (or the output-pin icon)                   | **Output?** = Yes; **Data Bits** = 1; **Label** = e.g. `DET`       |
| Clock                                        | **Wiring → Clock**                                          | **High Duration** = 1; **Low Duration** = 1; **Label** = `CLK`     |
| Constant 1                                   | **Wiring → Constant**                                       | **Data Bits** = 1; **Value** = 0x1                                 |
| Tunnel (optional, to tidy long wires)        | **Wiring → Tunnel**                                         | **Label** = signal name; tunnels with the same label are connected |
| NOT gate                                     | **Gates → NOT Gate**                                        | **Data Bits** = 1; **Facing** = East                               |
| AND gate                                     | **Gates → AND Gate**                                        | **Number Of Inputs** = 2 or 3; **Data Bits** = 1                   |
| OR gate                                      | **Gates → OR Gate**                                         | **Number Of Inputs** = 2, 3, 4 or 5                                |
| NOR gate                                     | **Gates → NOR Gate**                                        | **Number Of Inputs** = 2                                           |
| T flip-flop                                  | **Memory → T Flip-Flop**                                    | **Trigger** = Rising Edge; **Label** = e.g. `Q0`                   |
| 7-segment display                            | **Input/Output → 7-Segment Display**                        | **Active On High?** = Yes; **Label** = `UNITS` / `TENS`            |
| LED                                          | **Input/Output → LED**                                      | **Active On High?** = Yes; **Label** = `ALERT`                     |
| Text label                                   | Top toolbar **"A"**                                         | Type the text, e.g. `DET = U1·Q0`                                  |

**Rules that keep the report and circuit matching:**
- Keep **Data Bits = 1** everywhere. Every signal in this design is 1 bit.
- Do **not** use the gates' **Negate** attributes (the little input bubbles) instead of NOT gates. The report counts real NOT gates (Section 4.4).
- Hover over any component's pin to see its name (for example the flip-flop's **T**, **clock**, **R**, **S**, **Q**, **Q'**, or the display's **a–g** and **dp**).
- **Gate Size = Narrow** makes the diagrams more compact (optional).

---

## 3. Project set-up (do this once)

1. **File → Save As** → create a folder `logisim` inside the repo (`C:\CMP1005-Heart-Rate-Medical-Alert\logisim`) → name the file `Group1_HeartRateAlert.circ` → **Save**.
2. Note the version from the title bar (**v5.0.0**). It goes in the report Appendix. Your partner must use the same version.
3. Create the subcircuits. For each name below: click the **green +** in the left panel's small toolbar (or **Project → Add Circuit**), type the name, press **OK**:

| Subcircuit name | Block | Report figure |
|---|---|---|
| `decoder_units` | Units BCD → 7-segment decoder | Fig 7.1 |
| `decoder_tens` | Tens (0–2) → 7-segment decoder | Fig 7.2 |
| `units_counter` | Units BCD counter + carry | Fig 7.3 |
| `tens_counter` | Tens counter (0–2) | Fig 7.4 |
| `detector` | Limit detector (count = 21) | Fig 7.5 |
| `alert_latch` | NOR SR latch | Fig 7.6 |
| `control` | CLR and EN | Fig 7.7 |
| `main` | Complete system (already exists) | Fig 7.8 |

4. Make sure `main` is the main circuit: right-click `main` in the explorer → **Set As Main Circuit** (or **Project → Set As Main Circuit** while `main` is open).
5. **File → Save** (Ctrl+S). Save after every subcircuit.

**To open a subcircuit for editing:** double-click its name in the explorer.

**Pin order tip:** when a subcircuit is used inside `main`, it appears as a box. Input pins are placed on its left side and output pins on its right side, **in the same top-to-bottom order as you placed them** inside the subcircuit. So inside each subcircuit, put the input pins in a neat column on the left (in the order listed below) and the output pins in a column on the right.

---

## 4. Build order

1. `decoder_units` → test digits 0–9
2. `decoder_tens` → test digits 0–2
3. `units_counter` → test 0 → 9 → 0 and the carry
4. `tens_counter` → test 0 → 1 → 2
5. `detector` and `alert_latch`
6. `control`
7. `main` → run tests T1–T8 (report Section 8)

Combinational parts come first because they are easy to test on their own (project guide §6.1).

---

## 5. Building each subcircuit, step by step

### 5.1 `decoder_units` (Fig 7.1)

**Target:** 3 NOT, 8 AND2, 1 AND3, 7 OR gates. Inputs A, B, C, D; outputs a–g.

1. Double-click `decoder_units` in the explorer.
2. **Input pins:** Wiring → Pin (Output? = No). Place 4 pins in a column on the left, top to bottom, labelled `A`, `B`, `C`, `D`.
3. **Output pins:** Wiring → Pin (Output? = Yes). Place 7 pins in a column on the far right, labelled `a`, `b`, `c`, `d`, `e`, `f`, `g`.
4. **Input rails:** from each input pin draw a long horizontal wire to the right, then turn it down into a long vertical wire ("rail"). You will tap these rails for every gate.
5. **NOT gates:** Gates → NOT Gate. Place 3, fed from B, C and D. Run their outputs as three more rails labelled with Text: `B'`, `C'`, `D'`.
6. **AND gates (product terms):** Gates → AND Gate, **Number Of Inputs = 2**. Place 8 in a column, and wire each one from the rails:

| AND2 | Inputs from rails |
|---|---|
| 1 | B, D → **BD** |
| 2 | B', D' → **B'D'** |
| 3 | C', D' → **C'D'** |
| 4 | C, D → **CD** |
| 5 | B', C → **B'C** |
| 6 | C, D' → **CD'** |
| 7 | B, C' → **BC'** |
| 8 | B, D' → **BD'** |

7. Gates → AND Gate, **Number Of Inputs = 3**: place 1, inputs B, C', D → **BC'D**.
8. **OR gates (one per segment):** Gates → OR Gate. Set **Number Of Inputs** before placing each one:

| Segment | OR inputs | Number Of Inputs |
|---|---|---|
| a | A, C, BD, B'D' | 4 |
| b | B', C'D', CD | 3 |
| c | B, C', D | 3 |
| d | A, B'C, B'D', CD', BC'D | 5 |
| e | B'D', CD' | 2 |
| f | A, C'D', BC', BD' | 4 |
| g | A, B'C, BC', CD' | 4 |

9. Wire each OR output to its output pin (`a`…`g`).
10. **Share the AND outputs:** one AND gate's output wire can branch to several OR gates. Click on the middle of an existing wire with the wiring tool and drag to start a branch. Each product term must exist **once** (this is the "sharing saves 7 AND gates" claim in report 6.6).
11. Top toolbar **"A"** → add a title: `decoder_units: BCD to 7-segment (units)`.
12. **Test:** select the Poke tool (hand). Click the input pins to set ABCD = 0000, 0001, … 1001 and check the output pins against report table 5.10.
13. **Check the K-maps:** **Project → Analyze Circuit** → choose the output (e.g. `a`) → **K-Map** tab. The groups should match report 6.6. Take screenshots of these for the circled K-maps in Section 6.
14. Ctrl+S.

### 5.2 `decoder_tens` (Fig 7.2)

**Target:** 2 NOT, 1 NOR2, 1 Constant. Inputs U1, U0; outputs a–g.

1. Double-click `decoder_tens`.
2. Input pins (left, top to bottom): `U1`, `U0`.
3. Output pins (right, top to bottom): `a`, `b`, `c`, `d`, `e`, `f`, `g`.
4. Gates → NOT Gate from `U0` → its output wire goes to **a**, **d** and **e** (one wire, three branches).
5. Gates → NOT Gate from `U1` → output to **c**.
6. Gates → NOR Gate (**Number Of Inputs = 2**), inputs `U1` and `U0` → output to **f**.
7. Wiring → Constant (**Value = 0x1**) → wire to **b**.
8. Wire `U1` straight to **g**.
9. Add a Text title: `decoder_tens: tens digit 0–2 to 7-segment`.
10. **Test:** Poke U1U0 = 00, 01, 10 and compare with report table 5.11. Ctrl+S.

### 5.3 `units_counter` (Fig 7.3)

**Target:** 4 T flip-flops, 3 AND3, 3 AND2, 1 OR2, 1 NOT. Inputs CLK, EN, CLR; outputs Q3, Q2, Q1, Q0, C.

1. Double-click `units_counter`.
2. Input pins (left, top to bottom): `CLK`, `EN`, `CLR`.
3. Output pins (right, top to bottom): `Q3`, `Q2`, `Q1`, `Q0`, `C`.
4. **Flip-flops:** Memory → **T Flip-Flop**. In Properties set **Trigger = Rising Edge**. Place 4 of them in a row, labelled `Q0`, `Q1`, `Q2`, `Q3`.
5. Hover over each flip-flop's pins to find **T**, the **clock** input (triangle), **R** (reset), **S** (set), **Q** and **Q'**.
6. **Clock:** wire `CLK` to the clock input of **all four** flip-flops. Never take a flip-flop's clock from another flip-flop's Q (that would make a ripple counter).
7. **Reset:** wire `CLR` to the **R** input of all four. Leave **S** unconnected.
8. **Outputs:** wire each flip-flop's **Q** to its output pin (`Q0`…`Q3`). Also run each Q back as a rail you can tap for the gates.
9. **Toggle logic** (Gates library):

| Place | Number Of Inputs | Inputs | Output goes to |
|---|---|---|---|
| (wire only) | – | EN | **T** of `Q0` |
| NOT Gate | – | Q3 | rail **Q3'** |
| AND Gate | 3 | EN, Q3', Q0 | **T** of `Q1` |
| AND Gate | 3 | EN, Q1, Q0 | **T** of `Q2` |
| AND Gate | 3 | Q2, Q1, Q0 | OR input |
| AND Gate | 2 | Q3, Q0 | OR input **and** carry AND (shared) |
| OR Gate | 2 | Q2Q1Q0, Q3Q0 | final AND |
| AND Gate | 2 | EN, OR output | **T** of `Q3` |
| AND Gate | 2 | EN, Q3Q0 | output pin **C** |

10. Add a Text title: `units_counter: synchronous BCD counter (T flip-flops)`.
11. **Test:** Poke `EN = 1`, `CLR = 0`. Then click `CLK` 0 → 1 → 0 with the Poke tool; each 0 → 1 is one count. Check Q3–Q0 go 0000 → 0001 → … → 1001 → 0000 (report table 5.4) and that **C = 1 only at 1001**. Then set `EN = 0`: the count must hold. Set `CLR = 1`: it must jump to 0000 immediately.
12. Ctrl+S.

> Option: the T flip-flop's own **Q'** output could replace the NOT gate for Q3'. The report counts a NOT gate (Sections 4.1, 4.4, 6.6), so use the NOT gate, or update those counts if you change it.

### 5.4 `tens_counter` (Fig 7.4)

**Target:** 2 T flip-flops, 1 AND2. Inputs CLK, C, CLR; outputs U1, U0.

1. Double-click `tens_counter`.
2. Input pins: `CLK`, `C`, `CLR`. Output pins: `U1`, `U0`.
3. Memory → T Flip-Flop (**Trigger = Rising Edge**) × 2, labelled `U0` and `U1`.
4. `CLK` → clock input of both. `CLR` → **R** of both. **S** unconnected.
5. `C` → **T** of `U0` (straight wire).
6. Gates → AND Gate (2 inputs): inputs `C` and `U0`'s Q → **T** of `U1`.
7. Each Q → its output pin.
8. Text title: `tens_counter: 0–2 (T flip-flops)`.
9. **Test:** Poke `C = 1`, `CLR = 0`, and clock: 00 → 01 → 10. With `C = 0` it must hold. Ctrl+S.

### 5.5 `detector` (Fig 7.5)

**Target:** 1 AND2. Inputs U1, Q0; output DET.

1. Double-click `detector`.
2. Input pins: `U1`, `Q0`. Output pin: `DET`.
3. Gates → AND Gate (2 inputs): `U1`, `Q0` → `DET`.
4. Text: `DET = U1·Q0. Only U1 and Q0 are needed because the count freezes at 21 (A4).`
5. **Test:** only U1 = 1 and Q0 = 1 gives DET = 1. Ctrl+S.

### 5.6 `alert_latch` (Fig 7.6)

**Target:** 2 NOR2. Inputs S, R; outputs ALERT, ALERT_N.

1. Double-click `alert_latch`.
2. Input pins (top to bottom): `S`, `R`. Output pins (top to bottom): `ALERT`, `ALERT_N`.
3. Gates → NOR Gate (2 inputs) × 2, one above the other.
4. **Top NOR:** inputs `R` and the **bottom NOR's output** → its output is `ALERT`.
5. **Bottom NOR:** inputs `S` and the **top NOR's output** → its output is `ALERT_N`.
6. Draw the two feedback wires crossing diagonally, so it looks like the textbook SR latch.
7. Text: `NOR SR latch: S = DET (set), R = T' (reset)`.
8. **Test:** Poke R = 1 (ALERT → 0). R = 0, S = 1 → ALERT = 1. S = 0 → ALERT stays 1 (hold). R = 1 → ALERT = 0. If the wires are blue or red at first, poke R = 1 once, or use **Simulate → Reset Simulation**. In `main` this sorts itself out because T = 0 at start-up makes R = 1 (A8). Ctrl+S.

### 5.7 `control` (Fig 7.7)

**Target:** 1 NOT. Inputs T, ALERT_N; outputs CLR, R, EN.

1. Double-click `control`.
2. Input pins: `T`, `ALERT_N`. Output pins: `CLR`, `R`, `EN`.
3. Gates → NOT Gate from `T` → its output branches to **both** `CLR` and `R`.
4. Wire `ALERT_N` straight to `EN`.
5. Text: `CLR = R = T'; EN = ALERT'. The clock is never gated.`
6. Ctrl+S.

### 5.8 `main` (Fig 7.8)

1. Double-click `main`.
2. **Place the inputs (left side):**
   - Wiring → Pin (input), **Label = `T`**.
   - Wiring → Clock: **High Duration = 1**, **Low Duration = 1**, **Label = `CLK`**.
3. **Place the subcircuits:** single-click each name in the explorer (`control`, `units_counter`, `tens_counter`, `detector`, `alert_latch`, `decoder_units`, `decoder_tens`), then click on the canvas. Hover over each box's pins to see their names.
4. **Place the outputs (right side):**
   - Input/Output → **7-Segment Display** × 2: **Active On High? = Yes**. Label the left one `TENS` and the right one `UNITS`.
   - Input/Output → **LED**: **Label = `ALERT`**.
5. **Wire everything** using this table:

| From | To |
|---|---|
| `T` pin | control **T** |
| control **CLR** | units_counter **CLR** and tens_counter **CLR** |
| control **R** | alert_latch **R** |
| control **EN** | units_counter **EN** |
| alert_latch **ALERT_N** | control **ALERT_N** |
| `CLK` | units_counter **CLK** and tens_counter **CLK** |
| units_counter **C** | tens_counter **C** |
| units_counter **Q3, Q2, Q1, Q0** | decoder_units **A, B, C, D** |
| tens_counter **U1, U0** | decoder_tens **U1, U0** |
| units_counter **Q0** | detector **Q0** |
| tens_counter **U1** | detector **U1** |
| detector **DET** | alert_latch **S** |
| alert_latch **ALERT** | the LED |
| decoder_units **a–g** | `UNITS` display **a–g** (hover over the display's pins to match each letter) |
| decoder_tens **a–g** | `TENS` display **a–g** |

   Leave each display's **dp** (decimal point) pin unconnected.
6. **Tidy up:** if wires get long, use Wiring → Tunnel with labels `CLK`, `CLR`, `EN` instead of running wires across the page. Add a Text title: `Heart-Rate Medical Alert: complete system`.
7. Ctrl+S.

**Run it:**
1. Menu **Simulate → Auto-Tick Frequency → 2 Hz**. (1 tick high + 1 tick low = 1 second per clock cycle, A2.)
2. Menu **Simulate → Auto-Tick Enabled** (Ctrl+K). The clock starts.
3. Select the **Poke tool (hand)** and click `T` to switch it to 1.
4. **Quick check:** display counts 01, 02 … 09, 10 … 20, 21; at 21 the LED lights and the display stays at 21. Click `T` back to 0 → display 00 and LED off.

If something is wrong, open the subcircuit in question (double-click it in the explorer while the simulation runs) to see its live values.

---

## 6. Tests to record (report Section 8)

Run these in `main` and screenshot each result (Windows: **Win + Shift + S**).

| Test | Action | Expected |
|---|---|---|
| T1 Idle | T = 0, clock running | 00, alert off |
| T2 Short fluctuation | T = 1 for ~8 s, then T = 0 | 01…08, then 00, no alert |
| T3 Just under limit | T = 1 until 20, then T = 0 | No alert, resets to 00 |
| T4 Sustained change | T = 1 past 20 s | Alert on at 21 |
| T5 After alert | keep T = 1 | Display frozen at 21, alert stays on |
| T6 Recovery | T = 0 after alert | 00, alert off |
| T7 Rollovers | watch 09 → 10 and 19 → 20 | Tens advances once, units return to 0 |
| T8 Timing | stopwatch over 20 counts | within about 1 s |

**Timing diagram:** in the **Simulate** menu, open **Timing Diagram** (called *Chronogram* or found under *Logging* in some versions). Add `CLK`, `T`, the counter bits, `DET` and `ALERT`, then run T4–T6 and screenshot it. This is strong evidence for the 25 simulation marks.

---

## 7. Exporting the figures for Section 7

1. **File → Export Image**.
2. Select the circuits to export (you can select all eight), format **PNG**, scale 1.5–2×. Tick **printer view** if offered (cleaner, no grid).
3. Save them into `C:\CMP1005-Heart-Rate-Medical-Alert\docs\images\` and rename them exactly as below. The report already links to these names.

| File | Figure |
|---|---|
| `fig7-1-decoder-units.png` | Fig 7.1 Units BCD → 7-segment decoder |
| `fig7-2-decoder-tens.png` | Fig 7.2 Tens decoder |
| `fig7-3-units-counter.png` | Fig 7.3 Units BCD counter and carry |
| `fig7-4-tens-counter.png` | Fig 7.4 Tens counter |
| `fig7-5-detector.png` | Fig 7.5 Limit detector |
| `fig7-6-alert-latch.png` | Fig 7.6 Alert latch |
| `fig7-7-control.png` | Fig 7.7 Control |
| `fig7-8-main.png` | Fig 7.8 Complete system |

4. Save the K-map screenshots from **Project → Analyze Circuit** (step 5.1.13) as `docs/images/kmap-<name>.png` for report Section 6.

---

## 8. Final check before exporting

- [ ] Every subcircuit name matches the table in step 3
- [ ] Every pin is labelled with the report's names (T, CLK, EN, CLR, C, DET, S, R, ALERT, ALERT_N, Q3–Q0, U1, U0, a–g)
- [ ] Gate counts match report Section 4.4: 13 AND2, 4 AND3, 8 OR, 7 NOT, 3 NOR2, 1 constant, 6 T flip-flops
- [ ] All six flip-flops have **Trigger = Rising Edge** and share the same `CLK`; no gate sits on the clock line
- [ ] CLR reaches the **R** pin of all six flip-flops
- [ ] Shared AND terms are built once and fanned out (decoder, and Q3Q0 in the counter)
- [ ] No Negate bubbles used in place of NOT gates
- [ ] No Hex Digit Display, library Counter, Register or Decoder anywhere
- [ ] Simulation runs at 2 Hz tick frequency (1 Hz clock) and passes T1–T8
- [ ] Logisim-evolution version (v5.0.0) written down for the Appendix
