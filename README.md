# Heart-Rate Medical Alert (CMP1005, Group 11)

A digital logic design for a wearable heart-rate alert, built and simulated in **Logisim-evolution**.

Short changes in heart rate are normal, so the device does not raise an alarm straight away. When the heart rate changes (switch **T** = 1), a seconds counter starts and shows the elapsed time on two 7-segment displays. If the change lasts **more than 20 seconds**, an alert latch turns on the **ALERT** LED and the count freezes at 21. When the heart rate returns to normal (T = 0), the counter and the alert are cleared.

The circuit is built from T flip-flop BCD counters, BCD-to-7-segment decoders, a limit detector, a NOR SR latch and a small control block. Each block is a separate subcircuit, tested on its own and then in the complete system.

**Group members:** Anthony Granston and Romecia Holness. **Lecturer:** Ms. Karlene Black.

## What is in the repository

| Folder / file | Contents |
|---|---|
| `logisim/Group11_HeartRateAlert.circ` | The complete Logisim circuit (`main` plus 7 subcircuits) |
| `logisim/tests/` | Test vectors for the subcircuits and `run_all_tests.ps1`, which runs every test automatically |
| `docs/Group_11_project_report.md` | The project report (design, truth tables, K-maps, logic diagrams, testing) |
| `docs/images/` | Logic-diagram figures and test screenshots used in the report |
| `docs/Project To-do.md` | Task tracker |

## How to download the project

You only need **one** of the options below. Option 1 is the easiest if you have never used Git.

Repository page: <https://github.com/agranston-2602727-utech/CMP1005-Heart-Rate-Medical-Alert>

> If the page says **404 / not found**, the repository is private: sign in to GitHub with an account that has been given access, then open the link again.

### Option 1: Download as a ZIP (no Git needed)

1. Open the repository page (link above) in your web browser.
2. Click the green **Code** button near the top right of the file list.
3. Click **Download ZIP**. A file named `CMP1005-Heart-Rate-Medical-Alert-main.zip` is saved, usually to your **Downloads** folder.
4. Right-click the ZIP file and choose **Extract All…** (Windows) or double-click it (macOS), then choose where to put the folder.
5. Open the extracted folder. The circuit is in `logisim\Group11_HeartRateAlert.circ`.

A ZIP is a one-time copy: it does not update. Download it again to get later changes.

### Option 2: Clone with Git (keeps a copy you can update)

1. Install Git from <https://git-scm.com/downloads> if you do not have it (check with `git --version`).
2. Open a terminal (PowerShell on Windows, Terminal on macOS) and go to the folder where you want the project, for example:

   ```powershell
   cd $HOME\Documents
   ```

3. Download (clone) the repository:

   ```powershell
   git clone https://github.com/agranston-2602727-utech/CMP1005-Heart-Rate-Medical-Alert.git
   ```

   If it asks you to sign in, sign in with your GitHub account (a browser window may open).
4. Move into the project folder:

   ```powershell
   cd CMP1005-Heart-Rate-Medical-Alert
   ```

5. Later, to get the newest version:

   ```powershell
   git pull
   ```

### Option 3: GitHub Desktop (Git with buttons instead of commands)

1. Install GitHub Desktop from <https://desktop.github.com> and sign in with your GitHub account.
2. On the repository page, click the green **Code** button, then **Open with GitHub Desktop**.
3. Choose a local folder and click **Clone**.
4. To get later changes, click **Fetch origin**, then **Pull origin**.

## How to open and run the circuit

1. Install **Logisim-evolution v5.0.0** from <https://github.com/logisim-evolution/logisim-evolution/releases> (the circuit was built with this version).
2. In Logisim-evolution choose **File → Open** and select `logisim/Group11_HeartRateAlert.circ`.
3. Double-click **`main`** in the circuit list on the left.
4. Choose **Simulate → Auto-Tick Frequency → 2 Hz** (a 1 Hz clock), then **Simulate → Auto-Tick Enabled** (Ctrl+K).
5. With the Poke tool (the hand), click the input **T** to set it to 1 (heart rate changed) or 0 (normal). Watch the seconds display and the ALERT LED: the alert turns on at 21 seconds and clears when T returns to 0.

### Run the automated tests (optional, Windows)

From the project folder, with Logisim-evolution installed in the default location:

```powershell
powershell -ExecutionPolicy Bypass -File logisim/tests/run_all_tests.ps1
```

This runs every subcircuit test vector and a 117-step test of the complete system, without opening the Logisim window.
