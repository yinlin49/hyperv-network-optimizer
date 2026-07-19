# Hyper-V Network Optimizer

A PowerShell utility to optimize network performance and speed for Hyper-V Virtual Machines, specifically tuned for hosts using **USB Ethernet adapters** (such as ASIX USB to Gigabit Ethernet) and experiencing throttled network throughput (e.g., download/upload speeds stuck under 10 Mbps).

## 🚀 Quick Start

### Prerequisites
* **Windows Host** with Hyper-V enabled.
* **Administrator Privileges** (required to modify network adapter settings and Virtual Switches).

---

## 💻 Part 1: Host Optimization (Run on Main PC)

1. Open **Windows PowerShell** as Administrator on your host PC:
   * Press the **Windows Key**, type `PowerShell`.
   * Right-click **Windows PowerShell** and select **Run as Administrator**.

2. Navigate to this directory:
   ```powershell
   cd "C:\Users\dinhq\Workspaces\hyperv-network-optimizer"
   ```

3. Execute the host optimization script:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\optimize.ps1
   ```

*(Note: Your host's internet connection will temporarily disconnect for 3-5 seconds while the network adapter restarts).*

---

## 🖥️ Part 2: Guest Optimization (Run Inside Virtual Machine)

If your virtual machine (e.g., Windows VM) is experiencing slow download speeds but fast upload speeds, you must optimize the guest adapter settings.

1. **Copy** the script file [optimize-guest.ps1](file:///C:/Users/dinhq/Workspaces/hyperv-network-optimizer/optimize-guest.ps1) from your host machine into the Virtual Machine.
2. Inside the Virtual Machine, open **Windows PowerShell** as Administrator.
3. Run the guest script:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\optimize-guest.ps1
   ```

---

## 🛠️ What These Scripts Do

### Host Script (`optimize.ps1`):
1. **Disables Large Send Offload (LSOv2):** Turns off LSO for both IPv4 and IPv6 on the physical USB adapter. LSO offloading on USB Ethernet controllers is highly prone to packet segmentation bugs, causing packet loss and severe throughput caps on VM connections.
2. **Disables USB Power Saving Features:** Disables `Energy-Efficient Ethernet`, `Selective Suspend`, and `Suspend Low Power`. This prevents Windows from throttling the USB adapter power state, which causes latency spikes and connection dropping in VMs.
3. **Disables RSC (Receive Segment Coalescing) on Virtual Switches:** Disabling RSC on the Hyper-V Virtual Switch via `-EnableSoftwareRsc $false` fixes a Windows bug where virtual machines suffer extremely slow download or upload rates on external switches.

### Guest Script (`optimize-guest.ps1`):
1. **Disables Guest RSC:** Voids Receive Segment Coalescing on virtual adapters inside the VM, resolving the slow-download/fast-upload discrepancy.
2. **Disables Guest LSO:** Disables Large Send Offload on virtual adapters to ensure smooth transmission.
3. **Disables IPsec Offloading:** Reduces guest CPU overhead and latency.

---

## ⚠️ Important Scenarios & Side Effects

### 1. Temporary Network Disconnection
* **Effect:** When the host script runs `Restart-NetAdapter`, the host and all virtual machines will lose internet connection for **3 to 5 seconds**.
* **Precautions:** Avoid running this script during active downloads, video calls, or Remote Desktop (RDP) sessions.

### 2. Plugging the USB Adapter into a Different Port
* **Effect:** Windows manages USB Ethernet adapter advanced configurations on a per-port basis. If you unplug the adapter and plug it into a different USB port, Windows will detect it as a new network interface and reset the settings to factory defaults.
* **Solution:** Re-run the `optimize.ps1` script in Administrator PowerShell on the host PC whenever you change USB ports.

### 3. Windows Update Driver Overwrite
* **Effect:** Occasional Windows Updates may install new driver versions for your ASIX/USB card and reset advanced properties.
* **Solution:** If VM network speeds drop in the future, simply run the host script again to re-apply the optimizations.

### 4. Slight Host CPU Usage Increase
* **Effect:** Disabling LSO means the host CPU handles packet segmentation instead of the network card hardware.
* **Impact:** For modern multi-core processors, this impact is negligible (typically **less than 1-2% CPU overhead**) and is well worth the stable, high-speed VM connection.
