# Runs every Logisim test for the project without opening the GUI.
# Usage (from the repository root, in PowerShell):
#   powershell -ExecutionPolicy Bypass -File logisim/tests/run_all_tests.ps1
#
# 1. Subcircuit test vectors: decoder_units, units_counter, tens_counter, alert_latch.
# 2. Truth tables of the combinational blocks (decoder_tens, detector, control), printed for checking
#    against report tables 5.7, 5.9 and 5.11.
# 3. System test of main (report 8.3, T1-T7 at signal level). Test vectors cannot drive a Clock
#    component or read a display, so the script makes a temporary copy of the circuit in which
#    main's Clock is replaced by an input pin CLKIN and output pins are attached to the existing
#    tunnels Q0, U1, ALERT_N, CARRY, EN, CLR and R. The real .circ file is not changed.

param(
  [string]$Logisim = 'C:\Program Files\logisim-evolution\logisim-evolution.exe'
)
$ErrorActionPreference = 'Stop'
$root  = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$circ  = Join-Path $root 'logisim\Group11_HeartRateAlert.circ'
$tests = $PSScriptRoot
$work  = Join-Path ([IO.Path]::GetTempPath()) 'hrma-tests'
New-Item -ItemType Directory -Force $work | Out-Null

function Invoke-Logisim([string]$ArgLine) {
  $out = Join-Path $work 'out.txt'; $err = Join-Path $work 'err.txt'
  Start-Process $Logisim -ArgumentList $ArgLine -RedirectStandardOutput $out -RedirectStandardError $err -NoNewWindow -Wait
  Get-Content $out, $err | Where-Object { $_ -notmatch '^\d+ *$|^\s*$' }
}

Write-Host '== Subcircuit test vectors' -ForegroundColor Cyan
foreach ($n in 'decoder_units', 'units_counter', 'tens_counter', 'alert_latch') {
  Write-Host "-- $n"
  Invoke-Logisim "-w $n `"$(Join-Path $tests "${n}_test.txt")`" `"$circ`""
}

Write-Host '== Truth tables of the combinational blocks' -ForegroundColor Cyan
foreach ($n in 'decoder_tens', 'detector', 'control') {
  Write-Host "-- $n"
  Invoke-Logisim "-t table --toplevel-circuit $n `"$circ`""
}

Write-Host '== System test of main (T1-T7, signal level)' -ForegroundColor Cyan
[xml]$x = Get-Content $circ -Raw
$m = $x.project.circuit | Where-Object name -eq 'main'
$clk = $m.comp | Where-Object name -eq 'Clock'
if (-not $clk) { throw 'main has no Clock component' }
$pin = $x.CreateElement('comp')
$pin.SetAttribute('lib', '0'); $pin.SetAttribute('loc', $clk.loc); $pin.SetAttribute('name', 'Pin')
$pin.InnerXml = '<a name="appearance" val="classic" /><a name="label" val="CLKIN" />'
[void]$m.ReplaceChild($pin, $clk)
$y = 2000
foreach ($t in 'Q0', 'U1', 'ALERT_N', 'CARRY', 'EN', 'CLR', 'R') {
  $loc = "(3000,$y)"; $y += 40
  $tn = $x.CreateElement('comp'); $tn.SetAttribute('lib', '0'); $tn.SetAttribute('loc', $loc); $tn.SetAttribute('name', 'Tunnel')
  $tn.InnerXml = "<a name=`"label`" val=`"$t`" />"
  $op = $x.CreateElement('comp'); $op.SetAttribute('lib', '0'); $op.SetAttribute('loc', $loc); $op.SetAttribute('name', 'Pin')
  $op.InnerXml = "<a name=`"appearance`" val=`"classic`" /><a name=`"facing`" val=`"west`" /><a name=`"output`" val=`"true`" /><a name=`"label`" val=`"o_$t`" />"
  [void]$m.AppendChild($tn); [void]$m.AppendChild($op)
}
$testCirc = Join-Path $work 'main_test.circ'
$x.Save($testCirc)

# Expected values come from the design: after k rising edges with T = 1 the count is k,
# Q0 = k mod 2, U1 = 1 from 20, CARRY = 1 when the units digit is 9 (and EN = 1),
# the alert sets at 21 (ALERT_N = 0, EN = 0) and the count then freezes; T = 0 clears everything.
$rows = New-Object System.Collections.Generic.List[string]
$rows.Add('<Set> <Seq> T CLKIN o_Q0 o_U1 o_ALERT_N o_CARRY o_EN o_CLR o_R')
$script:seq = 0
function Add-Row($set, $T, $clk, $count, [bool]$alert) {
  $script:seq++
  $q0 = $count % 2; $u1 = [int]($count -ge 20); $en = [int](-not $alert)
  $carry = [int](($count % 10) -eq 9 -and $en -eq 1); $clr = [int]($T -eq 0)
  $rows.Add("$set $script:seq $T $clk $q0 $u1 $en $carry $en $clr $clr")
}
# Set 1: T1 idle (clock with T = 0), T4 alert at 21, T5 frozen for 3 more pulses, T6 recovery,
#        T7 carry at 09 and 19
$script:seq = 0; $count = 0; $alert = $false
Add-Row 1 0 0 0 $false; Add-Row 1 0 1 0 $false; Add-Row 1 0 0 0 $false; Add-Row 1 1 0 0 $false
for ($i = 1; $i -le 24; $i++) {
  if (-not $alert) { $count++ }
  if ($count -eq 21) { $alert = $true }
  Add-Row 1 1 1 $count $alert; Add-Row 1 1 0 $count $alert
}
Add-Row 1 0 0 0 $false; Add-Row 1 0 1 0 $false; Add-Row 1 0 0 0 $false
# Set 2: T3 just under the limit: 20 counts, no alert, then T = 0 resets
$script:seq = 0; $count = 0
Add-Row 2 0 0 0 $false; Add-Row 2 1 0 0 $false
for ($i = 1; $i -le 20; $i++) { $count++; Add-Row 2 1 1 $count $false; Add-Row 2 1 0 $count $false }
Add-Row 2 0 0 0 $false
# Set 3: T2 short fluctuation: 8 counts, then T = 0 resets with no alert
$script:seq = 0; $count = 0
Add-Row 3 0 0 0 $false; Add-Row 3 1 0 0 $false
for ($i = 1; $i -le 8; $i++) { $count++; Add-Row 3 1 1 $count $false; Add-Row 3 1 0 $count $false }
Add-Row 3 0 0 0 $false
$vec = Join-Path $work 'main_system_test.txt'
[IO.File]::WriteAllLines($vec, $rows)
Invoke-Logisim "-w main `"$vec`" `"$testCirc`""
Write-Host "(temporary files in $work)"
