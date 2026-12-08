# Logic Diagram Build Guide (Logisim-evolution v5.0.0)

How to build every logic diagram for the Heart-Rate Medical Alert in Logisim-evolution, click by click, so that the circuits match **exactly** what the report already says in Sections 4–6. Each block becomes one subcircuit, which becomes one figure in Section 7 of the report.

> **Golden rule:** wire every gate from the final equations in report **Section 6.8**, and label every pin with the names from report **Section 5.1**. If the circuit and the report disagree, the marker will notice in the interview.

> **Build status (from the saved `logisim/Group11_HeartRateAlert.circ`, 2026-12-08)**
>
> | Subcircuit | Status |
> |---|---|
> | `decoder_units` | Built with tunnels. AND gate 9 fixed (3 inputs, C' wire continuous). Digits 0, 2, 4, 5, 7, 9 verified on a display in `main`. **Next:** test digits 1, 3, 6, 8. |
> | `decoder_tens` | Built and **tested**: 0, 1, 2 all pass on a display in `main` (outputs labelled `a`–`g`). |
> | `units_counter` | Built with tunnels (FF0–FF3; inputs in the order CLK, EN, CLR) and **tested**: count, carry at 9, rollover, hold and clear all pass. |
> | `tens_counter` | Built with tunnels (FFU0, FFU1; inputs in the order CLK, C, CLR). Counting 0 → 1 → 2 and clear tested; hold (C = 0) still to test. |
> | `detector` | Built and **tested** (8 Dec): 1 AND2, inputs `Q0`, `U1`, output `DET` (Facing West). All four input combinations pass (DET = 1 only at U1 = Q0 = 1); evidence `images/test-detector-00/01/10/11.png`. |
> | `alert_latch` | Built and **tested** (8 Dec): 2 NOR2, inputs `S`, `R`, outputs `ALERT`, `ALERT_N` (Facing West); R feeds the top NOR (output ALERT), S the bottom NOR (output ALERT_N). Reset, hold, set, hold-after-set, reset-after-set and S = R = 1 all pass; evidence `images/test-alert-latch-*.png`. Wires show red (E) after opening until R = 1 is poked once. |
> | `control` | Built and **tested** (8 Dec): 1 NOT gate (T → T′, branched to `R` and `CLR`) and a plain wire `ALERT_N` → `EN`; outputs top to bottom `EN`, `R`, `CLR` (Facing West). All four input combinations pass (R = CLR = T′, EN = ALERT_N); evidence `images/test-control-00/01/10/11.png`. |
> | `main` | Counter test harness (the old decoder test pins `ta`–`td` are gone). Units: pins `tclk`, `ten`, `tclr` → `units_counter` → `decoder_units` → units display, with the carry C on an LED. Tens: pins `tclk2`, `tcar`, `tclr2` → `tens_counter` → `decoder_tens` → tens display. **Next:** replace the test pins with the real clock, `control`, `detector` and `alert_latch` for the full system. |
>
> The input order on the counter boxes follows where you placed the pins, so it differs slightly from the reference sketch of `main`. That's fine: wire `main` by the pin **names** shown when you hover.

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
| Input pin (T, and inputs inside subcircuits) | **Wiring → Pin** (or the input-pin icon in the top toolbar) | **Type** = Input; **Data Bits** = 1; **Label** = e.g. `T`  |
| Output pin (outputs inside subcircuits)      | **Wiring → Pin** (or the output-pin icon)                   | **Type** = Output; **Facing** = **West** (connection on its left, where the wire arrives); **Data Bits** = 1; **Label** = e.g. `DET` |
| Clock                                        | **Wiring → Clock**                                          | **High Duration** = 1; **Low Duration** = 1; **Label** = `CLK`     |
| Constant 1                                   | **Wiring → Constant**                                       | **Data Bits** = 1; **Value** = 0x1                                 |
| Tunnel (optional, to tidy long wires)        | **Wiring → Tunnel**                                         | **Label** = signal name; tunnels with the same label are connected |
| NOT gate                                     | **Gates → NOT Gate**                                        | **Data Bits** = 1; **Facing** = East                               |
| AND gate                                     | **Gates → AND Gate**                                        | **Number Of Inputs** = 2 or 3; **Data Bits** = 1                   |
| OR gate                                      | **Gates → OR Gate**                                         | **Number Of Inputs** = 2, 3, 4 or 5                                |
| NOR gate                                     | **Gates → NOR Gate**                                        | **Number Of Inputs** = 2                                           |
| T flip-flop                                  | **Memory → T Flip-Flop**                                    | **Trigger** = Rising Edge; **Label** = `FF_Q0` etc. (never the same as a pin) |
| 7-segment display                            | **Input/Output → 7-Segment Display**                        | **Active On High?** = Yes; **Label** = `UNITS` / `TENS`            |
| LED                                          | **Input/Output → LED**                                      | **Active On High?** = Yes; **Label** = `ALERT`                     |
| Text label                                   | Top toolbar **"A"**                                         | Type the text, e.g. `DET = U1·Q0`                                  |

**Rules that keep the report and circuit matching:**
- Keep **Data Bits = 1** everywhere. Every signal in this design is 1 bit.
- Do **not** use the gates' **Negate** attributes (the little input bubbles) instead of NOT gates. The report counts real NOT gates (Section 4.4).
- Hover over any component's pin to see its name (for example the flip-flop's **T**, **clock**, **R**, **S**, **Q**, **Q'**, or the display's **a–g** and **dp**).
- **Gate Size = Narrow** makes the diagrams more compact (optional).

**Label rules (Logisim-evolution enforces these):**
- **Every label in one circuit must be unique, and labels are not case-sensitive.** `a` and `A` count as the same label, so Logisim shows *"There exists already a component with this label!"*. This is why the decoder outputs are labelled `seg_a`…`seg_g` (inputs `A`–`D` would clash with `a`–`d`), and why the flip-flops are labelled `FF_Q0`, `FF_U0` and so on rather than the same name as their output pins.
- Use only letters, digits and underscores, starting with a letter (e.g. `ALERT_N`, `seg_a`). Avoid spaces and the `'` symbol in labels. Write complements in Text notes instead (e.g. a Text note `B'` next to the wire).
- Labels in **different** subcircuits never clash. `T` in `control` and `T` in `main` are fine.
- **Tunnels** are meant to share a label with each other. If Logisim refuses a tunnel label because a **pin** in the same circuit already uses it, add `_t` to every tunnel of that signal (e.g. tunnels `CLK_t` next to the input pin `CLK`).

---

## 3. Project set-up (do this once)

1. **File → Save As** → create a folder `logisim` inside the repo (`C:\CMP1005-Heart-Rate-Medical-Alert\logisim`) → name the file `Group11_HeartRateAlert.circ` → **Save**.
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

**Reference sketches:** Claude drew a Logisim-style sketch of every subcircuit and of `main` in the chat (Nov 30, 2026). The pin orders in this guide match those sketches. In the sketches, small named boxes are **tunnels** (Wiring → Tunnel): every tunnel with the same label is the same wire. Use tunnels the same way in `main` for `CLK`, `R`, `ALERT_N`, `Q0` and `U1`, so the long feedback wires don't cross the diagram.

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

**Target:** 3 NOT, 8 AND2, 1 AND3, 7 OR gates. Inputs A, B, C, D; outputs seg_a–seg_g.

1. Double-click `decoder_units` in the explorer.
2. **Input pins:** Wiring → Pin (**Type = Input**). Place 4 pins in a column on the left, top to bottom, labelled `A`, `B`, `C`, `D`.
3. **Output pins:** Wiring → Pin (**Type = Output**). Place 7 pins in a column on the far right, labelled `seg_a`, `seg_b`, `seg_c`, `seg_d`, `seg_e`, `seg_f`, `seg_g`. (Not `a`–`g`: Logisim labels are not case-sensitive, so `a` would clash with `A`. See the label rules in Section 2.)
4. **Input rails:** a rail is a **short** horizontal wire from the pin to its own column, then a **long vertical wire going down**. It must **not** run across to the output pins: a wire that touches an output pin connects to it, so `A` wired to `seg_a` would just copy A.
   - Give each input its own column, about 2–3 grid dots apart. Send **A** (the top pin) to the **farthest** column and **D** to the nearest, so that no pin wire crosses another rail.
   - Run all four rails down to below where the last gate will be.
   - Leave the output pins on the far right, unconnected for now. They get wired last, from the OR gates (step 9).
5. **NOT gates:** Gates → NOT Gate. Place 3 to the right of the rails. Feed each one with a short horizontal wire tapped off the B, C and D rails; a **junction dot** appears where the tap joins the rail. Run each NOT output a little to the right and then down as three more rails. Put a Text note `B'`, `C'`, `D'` at the top of each one.
   - **Dot = connected.** A wire that just crosses another wire **without** a dot is **not** connected, which is what you want when a tap crosses other rails on its way to a gate.
   - To tap a rail, start dragging from a point on the rail with the Wiring tool (or from the gate input towards the rail). Check that the dot appears.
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
   - Gates default to **2 inputs**. If you place this gate first and change it later, click it and check **Number Of Inputs = 3** in Properties: with only 2, the middle wire (C') lands on the gate body, connects to nothing, and the gate computes B·D, so digit 7 wrongly lights segment d.
   - **Fixing gate 9 in the current circuit (commit 55cd5bc):** the gate is at 2 inputs **and** the C' wire has a gap: the tap from the C' rail stops a few grid dots before the gate, and a separate short stub sits at the gate.
     1. Open `decoder_units`, zoom to ×2 or ×3 on gate 9 (the bottom AND gate, output to the `T_BCnD` tunnel).
     2. With the Select tool, click gate 9 → Properties → **Number Of Inputs = 3**. A middle input point appears; the top (B) and bottom (D) wires should still meet the top and bottom points.
     3. Click the short stub next to the gate and press **Delete**.
     4. With the Wiring tool, drag from the end of the C' wire (where it stops) to the gate's **middle** input point, so it's one continuous wire from the C' rail, with its dot on the C' rail only.
     5. **Test in `main`:** ta–td = **0101** must show **5**, with the bottom segment (d) **on**, because d is driven only by BC'D for digit 5. Then **0111** must show **7**, with segment d **off**. Save (Ctrl+S).
8. **OR gates (one per segment), using tunnels (recommended):** long rails crossing the OR rows easily merge or short (red wires). Tunnels avoid this, because a tunnel only connects to tunnels with exactly the same label. Names: `L_` = literal, `T_` = product term, `n` = "not" (labels can't contain `'`).
   - **Literal tunnels:** tap each of the **A, B, C, D, B', C'** rails once with a short wire (dot on the rail) ending in a tunnel: `L_A`, `L_B`, `L_C`, `L_D`, `L_Bn`, `L_Cn`.
   - **Term tunnels:** end each AND output wire in a tunnel: gate 1 `T_BD`, 2 `T_BnDn`, 3 `T_CnDn`, 4 `T_CD`, 5 `T_BnC`, 6 `T_CDn`, 7 `T_BCn`, 8 `T_BDn`, 9 `T_BCnD`.
   - **OR inputs:** put a tunnel on every OR input with the name from the table below (e.g. seg_a's OR: `L_A`, `L_C`, `T_BD`, `T_BnDn`).
   - A tunnel connects at its **pointed tip**. Use the **Facing** attribute so the tip touches the wire end.
   - *Alternative (rails):* run each AND output down as a vertical "term rail", bring A, B, B', C, C', D across as "literal rails", and tap them with one dot per OR input. This only works if **no AND output wire shares a row with an OR input wire**; otherwise they merge into one wire.

   - **Number Of Inputs must equal the number of wires** (a = 4, b = 3, c = 3, d = 5, e = 2, f = 4, g = 4). A gate shows one input point per input; a wire that ends on the gate's body between points is **not connected**, and that segment ignores the signal (this made seg_c, seg_d and seg_f stay 0 at input 0000).

   **OR inputs as tunnels:** seg_a `L_A, L_C, T_BD, T_BnDn` · seg_b `L_Bn, T_CnDn, T_CD` · seg_c `L_B, L_Cn, L_D` · seg_d `L_A, T_BnC, T_BnDn, T_CDn, T_BCnD` · seg_e `T_BnDn, T_CDn` · seg_f `L_A, T_CnDn, T_BCn, T_BDn` · seg_g `L_A, T_BnC, T_BCn, T_CDn`

   Gates → OR Gate. Set **Number Of Inputs** before placing each one:

| Segment | OR inputs | Number Of Inputs |
|---|---|---|
| a | A, C, BD, B'D' | 4 |
| b | B', C'D', CD | 3 |
| c | B, C', D | 3 |
| d | A, B'C, B'D', CD', BC'D | 5 |
| e | B'D', CD' | 2 |
| f | A, C'D', BC', BD' | 4 |
| g | A, B'C, BC', CD' | 4 |

9. Wire each OR output to its output pin (segment a → `seg_a`, … segment g → `seg_g`).
10. **Share the AND outputs:** one AND gate's output wire can branch to several OR gates. Click on the middle of an existing wire with the wiring tool and drag to start a branch. Each product term must exist **once** (this is the "sharing saves 7 AND gates" claim in report 6.6).
11. Top toolbar **"A"** → add a title: `decoder_units: BCD to 7-segment (units)`.
12. **Test:** select the Poke tool (hand). Click the input pins to set ABCD = 0000, 0001, … 1001 and check the output pins against report table 5.10.
13. **Test the decoder.** Two tools gave empty results at first: **Project → Analyze Circuit** showed `-` for every output (with the message "Computing truth table instead of expression due to Tunnel"), and **Simulate → Test Vector…** read `U` for every output. The real cause was that the `seg_` output pins faced **East**, so they were never connected (fixed: Facing = West). Now that the pins are fixed, try both again:
   - **Test Vector:** Simulate → Test Vector… → Load Vector → `logisim/tests/decoder_units_test.txt` → Run. All 10 rows should pass. Screenshot the result for report Section 8.
   - **Analyze Circuit:** if it still shows `-` because of the tunnels, use step 14 for the K-maps instead. Close the window, and **never click Build Circuit** there, because that generates a new circuit.
   - **Display test (always works, and is the clearest evidence):** in `main`, place the `decoder_units` box, 4 temporary input pins (labels `tA`–`tD`) wired to A–D, and a **7-Segment Display** (Active On High? = Yes) wired `seg_a`→a … `seg_g`→g. Poke 0000–1001 and check the display shows 0–9. Screenshot a few digits for report Section 8. Later, replace the temporary pins with the `units_counter` outputs.
14. **Circled K-maps for report Section 6:** open **Window → Combinational Analysis** (a blank analyser, not tied to the circuit). In **Inputs & Outputs**, add inputs `A B C D` and outputs `seg_a`…`seg_g`. In **Table**, click the output cells to enter report table 5.10, and set rows 1010–1111 to `-` (don't care). The **Minimized** tab then shows each segment's K-map with its groups circled and the minimal expression, which should match report 6.6. Screenshot each one. Do **not** click Build Circuit.
14. Ctrl+S.

### 5.2 `decoder_tens` (Fig 7.2)

**Target:** 2 NOT, 1 NOR2, 1 Constant. Inputs U1, U0; outputs seg_a–seg_g.

1. Double-click `decoder_tens`.
2. Input pins (left, top to bottom): `U1`, `U0`.
3. Output pins (right, top to bottom): `a`, `b`, `c`, `d`, `e`, `f`, `g` (no clash here because the inputs are `U1`/`U0`; `seg_a`…`seg_g` also works). **Facing = West.**
4. Gates → NOT Gate from `U0` → its output wire goes to **seg_a**, **seg_d** and **seg_e** (one wire, three branches).
5. Gates → NOT Gate from `U1` → output to **seg_c**.
6. Gates → NOR Gate (**Number Of Inputs = 2**), inputs `U1` and `U0` → output to **seg_f**.
7. Wiring → Constant (**Value = 0x1**) → wire to **seg_b**.
8. Wire `U1` straight to **seg_g**.
9. Add a Text title: `decoder_tens: tens digit 0–2 to 7-segment`.
10. **Test:** Poke U1U0 = 00, 01, 10 and compare with report table 5.11. Ctrl+S.

### 5.3 `units_counter` (Fig 7.3)

**Target:** 4 T flip-flops, 3 AND3, 3 AND2, 1 OR2, 1 NOT. Inputs EN, CLK, CLR; outputs Q3, Q2, Q1, Q0, C.

1. Double-click `units_counter`.
2. Input pins (left, top to bottom): `EN`, `CLK`, `CLR`. (This order lets the wires in `main` run without crossing.)
3. Output pins (right, top to bottom): `Q3`, `Q2`, `Q1`, `Q0`, `C`.
4. **Flip-flops:** Memory → **T Flip-Flop**. In Properties set **Trigger = Rising Edge**. Place 4 of them in a row, labelled `FF_Q0`, `FF_Q1`, `FF_Q2`, `FF_Q3` (not `Q0`…`Q3`, which are already the output pins' labels).
5. Hover over each flip-flop's pins to find **T**, the **clock** input (triangle), **R** (reset), **S** (set), **Q** and **Q'**.
6. **Clock:** wire `CLK` to the clock input of **all four** flip-flops. Never take a flip-flop's clock from another flip-flop's Q (that would make a ripple counter).
7. **Reset:** wire `CLR` to the **R** input of all four. Leave **S** unconnected.
8. **Outputs:** wire each flip-flop's **Q** to its output pin (`Q0`…`Q3`). Also run each Q back as a rail you can tap for the gates.
9. **Toggle logic** (Gates library):

| Place | Number Of Inputs | Inputs | Output goes to |
|---|---|---|---|
| (wire only) | – | EN | **T** of `FF_Q0` |
| NOT Gate | – | Q3 | rail **Q3'** |
| AND Gate | 3 | EN, Q3', Q0 | **T** of `FF_Q1` |
| AND Gate | 3 | EN, Q1, Q0 | **T** of `FF_Q2` |
| AND Gate | 3 | Q2, Q1, Q0 | OR input |
| AND Gate | 2 | Q3, Q0 | OR input **and** carry AND (shared) |
| OR Gate | 2 | Q2Q1Q0, Q3Q0 | final AND |
| AND Gate | 2 | EN, OR output | **T** of `FF_Q3` |
| AND Gate | 2 | EN, Q3Q0 | output pin **C** |

10. Add a Text title: `units_counter: synchronous BCD counter (T flip-flops)`.
11. **Test:** Poke `EN = 1`, `CLR = 0`. Then click `CLK` 0 → 1 → 0 with the Poke tool; each 0 → 1 is one count. Check Q3–Q0 go 0000 → 0001 → … → 1001 → 0000 (report table 5.4) and that **C = 1 only at 1001**. Then set `EN = 0`: the count must hold. Set `CLR = 1`: it must jump to 0000 immediately.
12. Ctrl+S.

> Option: the T flip-flop's own **Q'** output could replace the NOT gate for Q3'. The report counts a NOT gate (Sections 4.1, 4.4, 6.6), so use the NOT gate, or update those counts if you change it.

### 5.4 `tens_counter` (Fig 7.4)

**Target:** 2 T flip-flops, 1 AND2. Inputs C, CLK, CLR; outputs U1, U0.

1. Double-click `tens_counter`.
2. Input pins (top to bottom): `C`, `CLK`, `CLR`. Output pins (top to bottom): `U1`, `U0`.
3. Memory → T Flip-Flop (**Trigger = Rising Edge**) × 2, labelled `FF_U0` and `FF_U1` (not `U0`/`U1`, which are the output pins' labels).
4. `CLK` → clock input of both. `CLR` → **R** of both. **S** unconnected.
5. `C` → **T** of `FF_U0` (straight wire).
6. Gates → AND Gate (2 inputs): inputs `C` and `FF_U0`'s Q → **T** of `FF_U1`.
7. Each Q → its output pin.
8. Text title: `tens_counter: 0–2 (T flip-flops)`.
9. **Test:** Poke `C = 1`, `CLR = 0`, and clock: 00 → 01 → 10. With `C = 0` it must hold. Ctrl+S.

### 5.5 `detector` (Fig 7.5)

**Target:** 1 AND2. Inputs Q0, U1; output DET.

1. Double-click `detector`.
2. Input pins (top to bottom): `Q0`, `U1`. Output pin: `DET`.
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

**Target:** 1 NOT. Inputs T, ALERT_N; outputs EN, R, CLR.

1. Double-click `control`.
2. Input pins (top to bottom): `T`, `ALERT_N`. Output pins (top to bottom): `EN`, `R`, `CLR`.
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
| decoder_units **seg_a–seg_g** | `UNITS` display **a–g** (seg_a → a, seg_b → b, …). The display's pins are **not** in a–g order: top row left to right **g, f, a, b**; bottom row left to right **e, d, c, dp**. Hover over each pin to confirm. |
| decoder_tens **seg_a–seg_g** | `TENS` display **a–g** |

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

4. Save the K-map screenshots from **Window → Combinational Analysis → Minimized** (step 5.1.14) as `docs/images/kmap-<name>.png` for report Section 6.

---

## 8. Final check before exporting

- [ ] Every subcircuit name matches the table in step 3
- [ ] Every pin is labelled with the report's names (T, CLK, EN, CLR, C, DET, S, R, ALERT, ALERT_N, Q3–Q0, U1, U0, seg_a–seg_g)
- [ ] No two labels in the same circuit match, ignoring upper/lower case (flip-flops are FF_Q0… / FF_U0…)
- [ ] Every **output pin** has **Facing = West** and shows a 0/1 value inside it (a pin facing East connects on its right side, so a wire arriving from the left never reaches it, and the subcircuit's output shows blue in `main`)
- [ ] Gate counts match report Section 4.4: 13 AND2, 4 AND3, 8 OR, 7 NOT, 3 NOR2, 1 constant, 6 T flip-flops
- [ ] All six flip-flops have **Trigger = Rising Edge** and share the same `CLK`; no gate sits on the clock line
- [ ] CLR reaches the **R** pin of all six flip-flops
- [ ] Shared AND terms are built once and fanned out (decoder, and Q3Q0 in the counter)
- [ ] No Negate bubbles used in place of NOT gates
- [ ] No Hex Digit Display, library Counter, Register or Decoder anywhere
- [ ] Simulation runs at 2 Hz tick frequency (1 Hz clock) and passes T1–T8
- [ ] Logisim-evolution version (v5.0.0) written down for the Appendix
