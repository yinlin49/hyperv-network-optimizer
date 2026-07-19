# Hyper-V Guest Network Optimizer
# Run this script inside the Virtual Machine as Administrator

Write-Output "=== Hyper-V Guest Network Optimizer ==="

# Check for Administrator privileges
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Warning "This script must be run as Administrator! Please re-run PowerShell as Administrator."
    Exit
}

Write-Output "1. Disabling RSC (Receive Segment Coalescing) on all guest network adapters..."
# Disable RSC on all network adapters inside the VM
Disable-NetAdapterRsc -Name "*" -Confirm:$false -ErrorAction SilentlyContinue

Write-Output "2. Disabling LSO (Large Send Offload) on all guest network adapters..."
# Disable Large Send Offload (IPv4 & IPv6)
Disable-NetAdapterLso -Name "*" -IPv4 -IPv6 -Confirm:$false -ErrorAction SilentlyContinue

Write-Output "3. Disabling IPsec Offload (if active)..."
# Disable IPsec Offload to reduce CPU overhead and latency inside VM
Disable-NetAdapterIPsecOffload -Name "*" -Confirm:$false -ErrorAction SilentlyContinue

Write-Output "4. Verifying current network settings..."
Get-NetAdapter | ForEach-Object {
    $name = $_.Name
    $rsc = Get-NetAdapterRsc -Name $name -ErrorAction SilentlyContinue
    $lso = Get-NetAdapterLso -Name $name -ErrorAction SilentlyContinue
    
    Write-Output "----------------------------------------"
    Write-Output "Adapter Name: $name"
    
    if ($rsc) {
        Write-Output "RSC IPv4 Enabled: $($rsc.IPv4Enabled)"
        Write-Output "RSC IPv6 Enabled: $($rsc.IPv6Enabled)"
    } else {
        Write-Output "RSC: Not supported or Disabled"
    }
    
    if ($lso) {
        Write-Output "LSO IPv4 Enabled: $($lso.IPv4Enabled)"
        Write-Output "LSO IPv6 Enabled: $($lso.IPv6Enabled)"
    } else {
        Write-Output "LSO: Not supported or Disabled"
    }
}
Write-Output "----------------------------------------"
Write-Output "Guest optimization complete! Please test your network speed now."
