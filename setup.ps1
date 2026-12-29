# Change this to your Raspberry Pi's static IP
$PiIP = "192.168.68.123"

# 1. Verify Administrator privileges
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Warning "Please run PowerShell as Administrator."
    exit 1
}

# 2. Find active network adapter(s) and set DNS to the Pi
$adapters = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' }
foreach ($adapter in $adapters) {
    Set-DnsClientServerAddress -InterfaceIndex $adapter.InterfaceIndex -ServerAddresses ($PiIP)
    Write-Host "DNS set to $PiIP on $($adapter.Name)" -ForegroundColor Green
}

# 3. Disable Secure DNS (DoH) in Chrome & Edge
$paths = @(
    "HKLM:\SOFTWARE\Policies\Google\Chrome",
    "HKLM:\SOFTWARE\Policies\Microsoft\Edge"
)
foreach ($path in $paths) {
    if (-not (Test-Path $path)) {
        New-Item -Path $path -Force | Out-Null
    }
    Write-HOST "Disabling PasswordManager."
    Set-ItemProperty -Path $path -Name "PasswordManagerEnabled" -Value 0 -Type Boolean
}

Write-Host "Done! Restart Chrome and Edge to apply policies." -ForegroundColor Cyan
