# PyCTool - Silent Software Installer

A lightweight Windows batch utility (`PyCTool_ThanhNguyenVN93_Slient.bat`) for silently installing essential applications, system runtimes, and network configurations on both modern Windows (10/11) and legacy Windows (7/8/8.1).

## Features

- **Automatic Administrator Elevation**: Automatically requests UAC/Administrator privileges on launch.
- **OS & Architecture Detection**: Detects 32-bit/64-bit architecture and distinguishes between Windows 10/11 and legacy Windows (7/8/8.1).
- **WinGet & Legacy Fallback**:
  - Uses `winget` on Windows 10/11 (automatically installs App Installer if missing).
  - Falls back to direct downloads on Windows 7/8 (with automatic TLS 1.2 registry configuration).
- **Automatic Network Setup**: Configures DNS (`1.1.1.1` / `8.8.8.8`) and disables IPv6 on startup.
- **Timestamped Logging**: Saves execution logs to `logs\PyCTool_YYYYMMDD_HHMMSS.log`.
- **Two Installation Modes**:
  - **Full Combo**: Silently installs all included apps, runtimes, and cleans up temporary downloaded files.
  - **Custom Mode**: Allows selecting individual or multiple items using space-separated numbers (e.g., `1 5 6 9`).

## Included Software & Runtimes

### Applications
- **VLC Media Player**
- **Notepad++**
- **Mozilla Firefox**
- **7-Zip**
- **Supermium** (Windows 7/10/11)
- **SumatraPDF**
- **Everything Search**
- **TriKey** (configured with Auto Admin)
- **Telegram Desktop**
- **ShareX**
- **Full Vietnamese Fonts**

### Runtimes & System Components
- **Visual C++ Redistributables** (2005–2022)
- **.NET Desktop Runtime** (6.0 & 8.0)
- **DirectX End-User Runtime**
- **.NET Framework 3.5** (via DISM `NetFx3`)
- **Windows 7 Patches** *(Legacy OS only)*: `KB3140245` (TLS 1.2), `KB4474419` (SHA-2), and `.NET Framework 4.8`

## Usage

1. Download [`PyCTool_ThanhNguyenVN93_Slient.bat`](PyCTool_ThanhNguyenVN93_Slient.bat).
2. Double-click the file to run it (it will automatically prompt for Administrator privileges).
3. Choose an option from the main menu:
   - `[1]` **Full Combo** — Install all apps & runtimes and clean up temporary files.
   - `[2]` **Custom** — Select specific apps/runtimes by entering space-separated numbers.
   - `[3]` **Upgrade All** — Update all installed packages via `winget upgrade --all`.
   - `[4]` **Windows 7 Patches** *(shown on Windows 7/8 only)* — Install TLS 1.2, SHA-2, and .NET 4.8.
   - `[5]` **DNS & Network Settings** — Configure AdGuard, Google, Cloudflare, or DHCP DNS, toggle IPv6, flush DNS, or reset network settings.
   - `[6]` **Enable .NET Framework 3.5** — Enable `NetFx3` using DISM.
   - `[0]` **Exit**

> **Tip:** You can pass `--resume` as a command-line argument to jump directly to the Full Combo installation (`INSTALL_ALL`).

## Requirements

- Windows 7 / 8 / 8.1 / 10 / 11 (32-bit or 64-bit)
- Active internet connection
- Administrator privileges
