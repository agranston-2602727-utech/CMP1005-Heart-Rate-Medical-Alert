# Report
- [x] [Introduction](Group_11_project_report.md)
- [x] [Assumptions](Group_11_project_report.md)
- [x] [Design Rationale](Group_11_project_report.md)
- [x] [Devices & Components](Group_11_project_report.md) (gate counts match the circuit, 8 Dec; still to add: Logisim symbol images in the Symbol column)
- [x] [Truth & State Tables](Group_11_project_report.md)
- [x] [Simplification](Group_11_project_report.md)
- [x] [Logic Diagrams](Group_11_project_report.md) (text and Figures 7.1–7.8 done, exported 8 Dec)
- [ ] [Simulation & Testing](Group_11_project_report.md) (every subcircuit test passes; T1–T7 pass at signal level on the wired `main` via `logisim/tests/run_all_tests.ps1`; still pending: on-screen screenshots of T1–T7, T8 stopwatch, timing diagram)
- [x] [Limitations & Improvements](Group_11_project_report.md)
- [x] [Member Contributions](Group_11_project_report.md) (written from all 42 commits; both members still to read and confirm the table before the interview)
- [ ] [References](Group_11_project_report.md) (remove the unrelated "Alternating current" entry; add course notes, a textbook and the Logisim-evolution docs)
- [x] [Appendix](Group_11_project_report.md)
---

# Logisim build
- [x] `decoder_units`: built and tested; all digits 0–9 pass (screenshots for 0, 2, 4, 5, 7, 9; test vector for all ten) (evidence in [docs/images](images/))
  - [x] Set AND gate 9 (BC'D) to 3 inputs and close the C' wire gap (checked in the saved file, 8 Dec)
  - [x] Digits 1, 3, 6, 8: passed by test vector (8 Dec); optional: add display screenshots
  - [x] Run the test vector `logisim/tests/decoder_units_test.txt` (10 of 10 pass, 8 Dec)
- [x] `decoder_tens`: built and tested; 0, 1, 2 all pass (evidence: images/test-decoder-tens-0/1/2.png)
- [x] `units_counter`: built and tested; counting 1 … 9, carry at 9, 9 → 0 rollover, hold (EN = 0) and clear (CLR = 1) all pass (evidence: images/test-units-counter-*.png)
  - [x] Reconcile the carry gate with the report: report now describes the circuit as built (own AND3 for C; totals 12 AND2, 5 AND3), 8 Dec
- [x] `tens_counter`: built and tested; 0 → 1 → 2, clear and hold (TC3, by test vector `tens_counter_test.txt`) all pass
- [x] `detector`: built and tested; DET-00, DET-01, DET-10, DET-11 all pass (evidence: images/test-detector-00/01/10/11.png)
- [x] `alert_latch`: built and tested; reset, hold, set, hold-after-set, reset-after-set and the forbidden S = R = 1 case all behave as table 5.8 (evidence: images/test-alert-latch-*.png)
- [x] `control`: built and tested; CTL-00, CTL-01, CTL-10, CTL-11 all pass (evidence: images/test-control-00/01/10/11.png)
- [ ] `main`: full system wired (8 Dec, uncommitted); T1–T7 pass at signal level (117-step automated test). Still to do: commit the .circ, set the tick frequency to 2 Hz, take screenshots of T1–T7 on the display/LED, T8 stopwatch, timing diagram
- [x] Export figures 7.1–7.8 to `docs/images/` (8 Dec; re-export if a subcircuit changes)
- [ ] Circled K-map screenshots (Window → Combinational Analysis → Minimized) for Section 6
---

# Before submission
- [ ] Commit and push the current work (wired `main`, figures 7.1–7.8, test vectors and runner, report and to-do edits, the 4 deleted docs). Leave out `docs/Screen Recording 2026-12-08 145713.mp4` (84 MB)
- [ ] Contact the tutor: deadline, interview slot, report format, whether Logisim library T flip-flops are allowed
- [ ] Cover page: student ID numbers, tutorial group, date; fix the table-of-contents links and section numbering
- [ ] Optional: delete the leftover "Units Test" label in `main` and re-export Figure 7.8
- [ ] Final proofread and export of the report (remove Obsidian `%% %%` notes, check every image renders)
- [ ] Interview preparation: mock-interview each other on the guide's questions, rehearse the live demo (09 → 10, alert at 21, reset)
- [ ] Submit the report and `.circ` on Moodle and attend the interview
---
