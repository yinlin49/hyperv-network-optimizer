# Hyper-V Network Optimizer Script for USB Ethernet Adapters
# Run this script as Administrator

Write-Output "=== Hyper-V Network Optimizer ==="

# 1. Detect active physical adapter (ignore virtual interfaces like vEthernet/WSL)
$activeAdapter = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' -and $_.Virtual -eq $false } | Select-Object -First 1

if ($activeAdapter) {
    $adapterName = $activeAdapter.Name
    Write-Output "Found active physical network adapter: '$adapterName' ($($activeAdapter.InterfaceDescription))"
} else {
    $adapterName = "Ethernet"
    Write-Output "No active physical network adapter found. Using default adapter name: '$adapterName'"
}

Write-Output "Configuring advanced adapter properties for '$adapterName'..."

# Disable LSO (Large Send Offload)
Set-NetAdapterAdvancedProperty -Name $adapterName -DisplayName "Large Send Offload V2 (IPv4)" -DisplayValue "Disabled" -NoRestart -ErrorAction SilentlyContinue
Set-NetAdapterAdvancedProperty -Name $adapterName -DisplayName "Large Send Offload V2 (IPv6)" -DisplayValue "Disabled" -NoRestart -ErrorAction SilentlyContinue

# Disable USB Power Savings (Selective Suspend & Energy-Efficient Ethernet)
Set-NetAdapterAdvancedProperty -Name $adapterName -DisplayName "Energy-Efficient Ethernet" -DisplayValue "Disabled" -NoRestart -ErrorAction SilentlyContinue
Set-NetAdapterAdvancedProperty -Name $adapterName -DisplayName "SelectiveSuspend" -DisplayValue "Disabled" -NoRestart -ErrorAction SilentlyContinue
Set-NetAdapterAdvancedProperty -Name $adapterName -DisplayName "Suspend Low Power" -DisplayValue "Disabled" -NoRestart -ErrorAction SilentlyContinue

Write-Output "Restarting network adapter '$adapterName' to apply settings (network will disconnect temporarily)..."
Restart-NetAdapter -Name $adapterName -ErrorAction SilentlyContinue

Write-Output "Disabling RSC (Receive Segment Coalescing) on all Hyper-V Virtual Switches..."
$switches = Get-VMSwitch -ErrorAction SilentlyContinue
if ($switches) {
    foreach ($switch in $switches) {
        Write-Output "Disabling Software RSC on switch: '$($switch.Name)'"
        Set-VMSwitch -Name $switch.Name -EnableSoftwareRsc $false -ErrorAction SilentlyContinue
    }
} else {
    Write-Output "No virtual switches found or permission denied to read Hyper-V switches."
}

Write-Output "Optimization complete! Please verify network speed inside your virtual machine."
