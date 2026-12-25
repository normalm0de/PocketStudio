# Optional Windows PowerShell helper for usbipd-win. Run elevated for bind.
# List the USB devices first. Supply the iPhone BUSID only on the second run.
param([ValidatePattern('^[0-9]+-[0-9]+$')][string]$BusId, [switch]$Bind)
usbipd list
if (-not $BusId) { return }
if ($Bind) {
    usbipd bind --busid $BusId
    if ($LASTEXITCODE -ne 0) { throw "Could not share USB device" }
}
usbipd attach --wsl --busid $BusId
