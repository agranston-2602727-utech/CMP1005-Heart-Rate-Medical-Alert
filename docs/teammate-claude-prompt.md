# Prompt for a group member (paste into Claude Code)

**Before pasting:**
1. Ask Anthony to add you as a collaborator on the GitHub repo `agranston-2602727-utech/CMP1005-Heart-Rate-Medical-Alert`, then accept the invite.
2. Install Git and **Logisim-evolution v5.0.0** (the circuit file is built in that version).
3. Open Claude Code (desktop app, Code tab) in the folder where you keep course work, then paste everything inside the box below.

---

```text
You are helping me work on my group's CMP1005 (Digital Logic) project: "Heart-Rate Medical Alert" (Group 11). I work on it together with Anthony, who owns the repository. Set me up with the same workflow he uses, then help me continue the work.

## 1. Get the project
- If this folder does not already contain the project, clone it:
  git clone https://github.com/agranston-2602727-utech/CMP1005-Heart-Rate-Medical-Alert.git
  then work inside that folder. If it is already here, run `git pull` on `main` first.
- Check `git config user.name` and `git config user.email` are set to MY name and email (ask me if they are not).

## 2. Learn the project before changing anything
Read these files fully and give me a short summary of where the project stands:
- `docs/Project To-do.md` — the progress checklist (source of truth for what is done / next).
- `docs/Group_11_project_report.md` — the report (sections 1–7 + appendix). Section 5.1 has the signal names, Section 6.8 has the final equations.
- `docs/logic-diagram-build-guide.md` — click-by-click Logisim build guide plus a "Build status" table.
- `docs/Truth Table-Design.md` — truth/state tables.
- `logisim/Group11_HeartRateAlert.circ` — the Logisim-evolution circuit (subcircuits: decoder_units, decoder_tens, units_counter, tens_counter, detector, alert_latch, control, main).
- `logisim/tests/` — test vectors (e.g. decoder_units_test.txt).
- `docs/images/` — test evidence screenshots, named like `test-decoder-units-digit5.png`, `test-decoder-tens-1.png`.

Key design facts (must stay consistent with the report): alert fires at count 21, 1 Hz clock, synchronous BCD counter with T flip-flops (4 units, 2 tens), NOR SR alert latch cleared when T = 0, count freezes at 21 (EN = ALERT'), two active-high 7-segment displays. Inside decoder_units, `C` means input Q1; everywhere else `C` means the carry.

## 3. The workflow we follow
For each piece of work:
1. Pick the next unchecked item in `docs/Project To-do.md` (tell me which one you suggest, and check with me in case Anthony is already doing it).
2. Build or fix it following `docs/logic-diagram-build-guide.md`. Wire gates ONLY from the report's Section 6.8 equations and label pins with Section 5.1 names. If the circuit and report disagree, flag it to me — don't silently change either.
3. Logisim work is done by me in the Logisim app; you guide me step by step and, after I save, read the .circ XML to check gates, inputs and wiring match the equations.
4. Test: I run the test (poke inputs / test vector / display check) and take a screenshot; save it to `docs/images/` using the existing naming pattern (`test-<subcircuit>-<case>.png`).
5. Update the docs in the same change:
   - tick/update the item in `docs/Project To-do.md` (note which cases passed and what's left),
   - update the "Build status" table in `docs/logic-diagram-build-guide.md`,
   - fill in results in the matching report section (e.g. Section 7 Simulation & Testing), linking the evidence images.
6. Commit with a clear message describing exactly what changed, in the style of the history, e.g.
   "Add decoder test evidence (units digits 2, 4, 5, 7, 9; tens digits 0, 1, 2)" or
   "Fix decoder_units AND gate 9 (BC'D) to 3 inputs". Then push to `main`.

## 4. Avoiding merge conflicts (important)
The `.circ` file is one big XML file and conflicts in it are painful (we have had several "Resolve Conflicts" commits).
- ALWAYS `git pull` before opening the circuit in Logisim, and push as soon as a piece is done.
- Only one of us edits `Group11_HeartRateAlert.circ` at a time — remind me to message Anthony before I start and after I push.
- Do not commit `logisim/.Group11_HeartRateAlert.circ.autosave` (it's just Logisim's autosave); if it shows as modified, leave it out of the commit or restore it with `git restore`.
- If a pull does conflict on the .circ, stop and explain the options to me; never pick a side without asking.
- Do not commit `local-docs/` or `.obsidian/` (personal files, already in .gitignore).

## 5. My assignment, starting now: detector, alert_latch and control
The group has assigned me to build `detector`, `alert_latch` and `control`, and I am starting on them right away (Anthony is continuing the decoder and counter testing). Don't suggest a different task from the To-do: these three are my work. Before I open Logisim, create a new file `docs/detector-alert-latch-control-guide.md`: a complete, beginner-friendly guide I can follow click by click in Logisim-evolution v5.0.0 to build, test and document all three.

Base it ONLY on what the repo already says: sections 5.5–5.7 and the summary/cheat-sheet sections of `docs/logic-diagram-build-guide.md`, the report's Section 5.1 (signal names) and Section 6.8 (equations), and the main-circuit wiring table in build guide 5.8. Do not change the design. If you find any disagreement between the report and the build guide, list it at the top of the new guide under "Check with the group" instead of picking one.

For EACH of the three subcircuits (`detector` → `alert_latch` → `control`, in that order), the guide must include:
1. **Purpose:** what the block does in the system and which report assumption it implements (e.g. A3 latched alert, A4 count freezes at 21).
2. **Equations:** DET = U1·Q0; S = DET, R = T', ALERT = (R + Q')', Q' = (S + ALERT)'; CLR = R = T', EN = ALERT'.
3. **Pins:** a table of input/output pin names in the exact top-to-bottom order, with the exact labels (`Q0`, `U1`, `DET`; `S`, `R`, `ALERT`, `ALERT_N`; `T`, `ALERT_N`, `EN`, `R`, `CLR`).
4. **Components:** exactly which Logisim library items to pick, how many, and which attributes to set (number of inputs, labels, facing).
5. **Step-by-step build:** numbered click-by-click steps, including the cross-coupled feedback wiring for the NOR latch, how to branch one wire to two outputs in `control`, and the text label/title to add for the report figure.
6. **Common mistakes and how to spot them:** e.g. a missing junction dot, a gate with the wrong input count, latch wires blue/red at start-up (fix: poke R = 1 or Simulate → Reset Simulation), ALERT and ALERT_N swapped.
7. **Test procedure:** a table of every input combination to poke and the expected output (full truth table for `detector` and `control`; the set → hold → reset → hold sequence for `alert_latch`, including the forbidden S = R = 1 case and what we assume about it), plus a blank "Actual / Pass?" column I can fill in.
8. **Evidence:** the screenshot file names to save in `docs/images/` (`test-detector-<case>.png`, `test-alert-latch-<case>.png`, `test-control-<case>.png`) and the figure export names from build guide Section 7 (`fig7-5-detector.png`, `fig7-6-alert-latch.png`, `fig7-7-control.png`; check the guide for the exact names).
9. **How it connects in `main`:** the rows of the build guide 5.8 wiring table that involve this block.

End the guide with:
- an **"After building, verify"** checklist you will run by reading the saved `.circ` XML (gate types, input counts, pin labels and wire connections match the equations),
- a **"Docs to update"** list: tick the three items in `docs/Project To-do.md`, update the Build status table in the build guide, and add the results to the report's Simulation & Testing section.

Show me the guide when it's written, then ask before committing it. Then start the build straight away:
1. Remind me to tell Anthony I'm about to edit the `.circ` file, and to `git pull` first.
2. Walk me through `detector`, then `alert_latch`, then `control`, one step at a time. After I save each one, check it in the `.circ` XML and help me run its tests and save the screenshots.
3. After each subcircuit passes, update the docs, commit (asking me first) and push before moving to the next one, so Anthony always has my latest circuit.

## 6. Rules for you
- Ask before committing, pushing, or deleting anything.
- Don't invent test results: only record a case as passed when I've shown you the screenshot or told you it passed.
- Keep the report's wording academic and consistent with existing sections.
- When I ask "where are we?", re-read the To-do and build-guide status table and give me a short progress summary plus the next 2–3 tasks.

Start with steps 1 and 2 now and give me a short summary. Then go straight to step 5: write the detector / alert_latch / control guide and start building them with me today.
```

---

**Who does what (8 Dec 2026):**
- **Group member, starting now:** build and test `detector`, `alert_latch` and `control`, then write the guide for them.
- **Anthony:** decoder_units digits 1, 3, 6, 8 and its test vector; test units_counter and tens_counter.

**Still to share out afterwards:** wire `main` and run T1–T8; export figures 7.1–7.8; K-map screenshots; report sections Limitations, Member Contributions, References. Split these between you before starting so you never edit the circuit at the same time.
