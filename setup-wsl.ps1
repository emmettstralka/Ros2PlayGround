# Elevated WSL2 + Ubuntu installer for ROS 2
$ErrorActionPreference = "Continue"
$log = "C:\Users\Semme\OneDrive\Desktop\ROS2_Playground\wsl-setup-log.txt"

function Log($msg) {
    $line = "$(Get-Date -Format 'HH:mm:ss') $msg"
    Add-Content -Path $log -Value $line
    Write-Host $line
}

Log "=== WSL setup starting ==="

# Enable required Windows features
Log "Enabling Microsoft-Windows-Subsystem-Linux..."
$r1 = dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
Log "WSL feature: exit=$LASTEXITCODE"

Log "Enabling VirtualMachinePlatform..."
$r2 = dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
Log "VM Platform: exit=$LASTEXITCODE"

# Prefer modern WSL from web if available
Log "Running wsl --install --no-distribution..."
wsl --install --no-distribution --web-download 2>&1 | ForEach-Object { Log $_ }

Log "Setting default version to WSL2..."
wsl --set-default-version 2 2>&1 | ForEach-Object { Log $_ }

# Try Ubuntu-22.04 first (best for ROS 2 Humble), then Ubuntu
$distro = $null
foreach ($name in @("Ubuntu-22.04", "Ubuntu")) {
    Log "Attempting install of $name ..."
    $out = wsl --install -d $name --no-launch --web-download 2>&1 | Out-String
    Log $out
    if ($LASTEXITCODE -eq 0 -or $out -match "successfully|already|Installed") {
        $distro = $name
        Log "Selected distro: $distro"
        break
    }
}

if (-not $distro) {
    Log "Falling back to: wsl --install -d Ubuntu"
    wsl --install -d Ubuntu --no-launch 2>&1 | ForEach-Object { Log $_ }
    $distro = "Ubuntu"
}

Log "=== Feature/install phase complete. Distro=$distro ==="
Log "REBOOT_REQUIRED=yes"
Log "After reboot: open Ubuntu once to create your Linux username/password, then re-run the ROS installer."

# Write a marker for the next step
@"
DISTRO=$distro
STATUS=needs_reboot
"@ | Set-Content "C:\Users\Semme\OneDrive\Desktop\ROS2_Playground\wsl-setup-status.txt"

Log "Do NOT auto-reboot. Please reboot manually when ready."
