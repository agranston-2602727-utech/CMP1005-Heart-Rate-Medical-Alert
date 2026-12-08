# Report
- [x] [Introduction](Group_11_project_report.md)
- [x] [Assumptions](Group_11_project_report.md)
- [x] [Design Rationale](Group_11_project_report.md)
- [x] [Devices & Components](Group_11_project_report.md)
- [x] [Truth & State Tables](Group_11_project_report.md)
- [x] [Simplification](Group_11_project_report.md)
- [x] [Logic Diagrams](Group_11_project_report.md) (text done; figure images still to export)
- [ ] [Simulation & Testing](Group_11_project_report.md) (tables written; decoder_units digits 0, 2, 4, 5, 7, 9, decoder_tens 0, 1, 2 and detector (all 4 cases) passed; other results pending)
- [ ] [Limitations & Improvements](Group_11_project_report.md)
- [ ] [Member Contributions](Group_11_project_report.md)
- [ ] [References](Group_11_project_report.md)
- [x] [Appendix](Group_11_project_report.md)
---

# Logisim build ([guide](logic-diagram-build-guide.md))
- [ ] `decoder_units`: built; digits 0, 2, 4, 5, 7, 9 verified (evidence in [docs/images](images/))
  - [x] Set AND gate 9 (BC'D) to 3 inputs and close the C' wire gap (checked in the saved file, 8 Dec)
  - [ ] Test digits 1–9 on the display in `main`: **0, 2, 4, 5, 7, 9 passed** (screenshots in docs/images); still to do: 1, 3, 6, 8
  - [ ] Run the test vector `logisim/tests/decoder_units_test.txt`
- [x] `decoder_tens`: built and tested; 0, 1, 2 all pass (evidence: images/test-decoder-tens-0/1/2.png)
- [ ] `units_counter`: built; test 0 → 9 → 0 and carry
- [ ] `tens_counter`: built; test 00 → 01 → 10
- [x] `detector`: built and tested; DET-00, DET-01, DET-10, DET-11 all pass (evidence: images/test-detector-00/01/10/11.png)
- [ ] `alert_latch`: build and test
- [ ] `control`: build and test
- [ ] `main`: wire the full system (remove temporary pins `ta`–`td`), run T1–T8, capture a timing diagram
- [ ] Export figures 7.1–7.8 to `docs/images/`
- [ ] Circled K-map screenshots (Window → Combinational Analysis → Minimized) for Section 6
---
