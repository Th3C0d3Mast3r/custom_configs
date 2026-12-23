# Waits for the Sofle's Pro Micro bootloader (2341:0037), then writes and verifies a .hex.
#   powershell -ExecutionPolicy Bypass -File flash.ps1 -Hex <file.hex> [-VerifyOnly] [-Minutes 15]
# -VerifyOnly only compares the chip with the file; it writes nothing.
param(
    [Parameter(Mandatory)][string]$Hex,
    [switch]$VerifyOnly,
    [double]$Minutes = 15
)
$tool = "$env:LOCALAPPDATA\QMK\Toolbox"
if (-not (Test-Path -LiteralPath $Hex)) { "ABORT: no such file: $Hex"; exit 2 }
if (-not (Test-Path "$tool\avrdude.exe")) { 'ABORT: avrdude not found, install and open QMK Toolbox once'; exit 2 }
if (Get-Process qmk_toolbox -ErrorAction SilentlyContinue) { 'ABORT: close QMK Toolbox first'; exit 2 }

# The bootloader lives at 0x7000 and up. Full chip backups contain it and must not be written.
foreach ($line in Get-Content -LiteralPath $Hex) {
    if ($line -notmatch '^:([0-9A-Fa-f]{2})([0-9A-Fa-f]{4})([0-9A-Fa-f]{2})') { continue }
    $top = [Convert]::ToInt32($Matches[2], 16) + [Convert]::ToInt32($Matches[1], 16)
    if ($Matches[3] -eq '00' -and $top -gt 0x7000 -and -not $VerifyOnly) { 'ABORT: this file contains the bootloader area'; exit 2 }
}

$file = Get-Item -LiteralPath $Hex
Set-Location -LiteralPath $file.DirectoryName   # avrdude gets a bare file name, so spaces in the path are safe
$op = if ($VerifyOnly) { 'v' } else { 'w' }
$end = (Get-Date).AddMinutes($Minutes)

function Get-BootPort {
    $live = (Get-ItemProperty 'HKLM:\HARDWARE\DEVICEMAP\SERIALCOMM' -ErrorAction SilentlyContinue).PSObject.Properties |
        Where-Object { $_.Name -match 'USBSER' } | ForEach-Object { $_.Value }
    if (-not $live) { return }
    Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Enum\USB\VID_2341&PID_0037' -ErrorAction SilentlyContinue |
        ForEach-Object { (Get-ItemProperty "$($_.PSPath)\Device Parameters" -ErrorAction SilentlyContinue).PortName } |
        Where-Object { $live -contains $_ } | Select-Object -First 1
}

"ARMED for $($file.Name) until $($end.ToString('T')). Reset the half now."
for ($try = 1; $try -le 4; $try++) {
    while (-not ($port = Get-BootPort)) {
        if ((Get-Date) -ge $end) { 'RESULT: TIMEOUT, no bootloader seen'; exit 1 }
        Start-Sleep -Milliseconds 150
    }
    Start-Sleep -Milliseconds 400
    "try $try on $port"
    $text = & "$tool\avrdude.exe" -C "$tool\avrdude.conf" -p atmega32u4 -c avr109 -P $port -U "flash:${op}:$($file.Name):i" 2>&1 |
        ForEach-Object { "$_" } | Where-Object { $_ -notmatch 'RemoteException' } | Out-String
    $code = $LASTEXITCODE
    $text
    if ($code -eq 0 -and $text -match 'bytes of flash verified') { 'RESULT: VERIFIED'; exit 0 }
    if ($VerifyOnly -and $text -match 'mismatch') { 'RESULT: DIFFERENT'; exit 1 }
    Start-Sleep -Seconds 2
}
'RESULT: FAILED after 4 tries'
exit 1
