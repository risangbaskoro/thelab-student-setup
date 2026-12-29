$PiIP = "192.168.68.123,192.168.68.214"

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

# 3. Disable some Chrome permissions.
$paths = @(
    "HKLM:\SOFTWARE\Policies\Google\Chrome",
    "HKLM:\SOFTWARE\Policies\Chromium",
    "HKLM:\SOFTWARE\Policies\Microsoft\Edge"
)
Write-Host "Altering browser policies..." -ForegroundColor Yellow
foreach ($path in $paths) {
    if (-not (Test-Path $path)) {
        New-Item -Path $path -Force | Out-Null
    }

    # Password manager and autofill
    Set-ItemProperty -Path $path -Name "PasswordManagerEnabled" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "PasswordSharingEnabled" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "PasswordLeakDetectionEnabled" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "PasswordManagerPasskeysEnabled" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "AutofillGenAiSettings" -Value 2 -Type DWord
    Set-ItemProperty -Path $path -Name "AutofillSettings" -Value '[{"url_pattern":"*","blocked_types":["all"]}]' -Type String

    # Promotional bloat
    Set-ItemProperty -Path $path -Name "MetricsReportingEnabled" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "PrivacySandboxPromptEnabled" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "PrivacySandboxAdTopicsEnabled" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "PrivacySandboxSiteEnabledAdsEnabled" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "PrivacySandboxAdMeasurementEnabled" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "PromotionalTabsEnabled" -Value 0 -Type DWord

    # Disable Google Account / browser sign-in & sync
    Set-ItemProperty -Path $path -Name "BrowserSignin" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "SyncDisabled" -Value 1 -Type DWord
    Set-ItemProperty -Path $path -Name "RestrictSigninToPattern" -Value "" -Type String

    # Single profile
    Set-ItemProperty -Path $path -Name "BrowserAddPersonEnabled" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "BrowserGuestModeEnabled" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "IncognitoModeAvailability" -Value 1 -Type DWord

    # Chrome extensions
    # Set-ItemProperty -Path $path -Name "ExtensionInstallBlocklist" -Value '[]' -Type String
    # Set-ItemProperty -Path $path -Name "ExtensionInstallAllowlist" -Value '["*"]' -Type String
    # Set-ItemProperty -Path $path -Name "ExtensionSettings" -Value '{"*":{"installation_mode":"allowed"}}' -Type String
    Remove-ItemProperty -Path $path -Name "ExtensionInstallBlocklist" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $path -Name "ExtensionInstallAllowlist" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $path -Name "ExtensionSettings" -ErrorAction SilentlyContinue

    # Force browsers to use OS/adapter DNS.
    Set-ItemProperty -Path $path -Name "DnsOverHttpsMode" -Value "off" -Type String
    Remove-ItemProperty -Path $path -Name "DnsOverHttpsTemplates" -ErrorAction SilentlyContinue
}
Write-Host "Browser policies changed." -ForegroundColor Yellow

Write-Host "Done! Restart Chrome and Edge to apply policies." -ForegroundColor Cyan
