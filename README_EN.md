<p align="right"><a href="README.md">Polski</a> | <strong>English</strong></p>

# Astral Frontier AGA v1.0.0

Bare-metal 3D Space Combat Simulator for **Commodore Amiga 1200 (MC68020+ / AGA / 256 Colors)** & **THEA1200**.

- **Download WHDLoad (.LHA):** https://github.com
- **Download FS-UAE / WinUAE (.ZIP):** https://github.com

---

## 1. Hardware Requirements

- **THEA1200** console (A1200 AGA mode, 2 MB Chip RAM + Fast RAM)
- **Commodore Amiga 1200 / 4000** with **AGA** chipset, **MC68030 / 68040 / 68060** accelerator, and at least **4 MB Fast RAM**
- **Emulators:** FS-UAE, WinUAE, Amiberry, RetroArch (PUAE)

## 2. Installation & Running

### A) THEA1200 Console (.lha package)
1. Copy `AstralFrontier_AGA_THEA1200.lha` to your USB stick / SD card in the THEA1200 games directory.
2. Launch the game directly from the THEA1200 menu (includes both WHDLoad `.slave`/`.info` files and `S/startup-sequence`).
3. Campaign progress, pilot rank, and weapon loadout are automatically saved to `fs2_save.dat`.

### B) FS-UAE / WinUAE (_FSUAE.zip package)
1. Extract `AstralFrontier_AGA_THEA1200_FSUAE.zip` to a folder on your PC/Linux drive.
2. Configure the emulator as **Amiga 1200** (`68020`/`68060`, **AGA**, **2 MB Chip RAM + 8 MB Fast RAM**, **Kickstart 3.1**).
3. Mount the extracted folder as hard drive `DH0:` (`S/startup-sequence` boots the game automatically).

## 3. Controls

| Key / Input | Action |
| :--- | :--- |
| **Mouse / Joystick (Port 2)** | Pitch / Yaw Flight Control |
| **Left Mouse Button / Space** | Fire Primary Cannons / Menu Confirm |
| **Right Mouse Button / Tab** | Engage Afterburner |
| **Left Alt / Return** | Launch Homing Missile |
| **Q / A** | Increase / Decrease Throttle (0–100%) |
| **F** | Match Combat Speed (75%) |
| **Backspace / \\** | Full Stop (0%) / Full Throttle (100%) |
| **E / T** | Target Nearest Enemy / Cycle Radar Targets |
| **S** | Cycle Target Subsystem (Hull / Engines / Turrets / Shield Gen) |
| **R** | Equalize 4-Quadrant Directional Shields |
| **1 / 2 / 3 / 4** | Energy Transfer System — ETS (Weapons / Shields / Engines / Balanced) |
| **V** | Cycle Wingman Squadron Orders |
| **M** | Toggle Background Music |
| **ESC** | Save Campaign Progress (`fs2_save.dat`) and Exit to OS |

## 4. Building with Original FreeSpace 2 (.vp) Assets

```bash
./build_original_fs2.sh "/path/to/Freespace 2"

cd ~/freespace2-thea1200 && cat << 'EOF' > README_EN.md
# Astral Frontier AGA v1.0.0

Bare-metal 3D Space Combat Simulator for Commodore Amiga 1200 (AGA) & THEA1200.

- Download WHDLoad (.LHA): https://github.com
- Download FS-UAE (.ZIP): https://github.com

## Requirements & Installation
- THEA1200 (A1200 AGA mode) or Amiga 1200/4000 (AGA, 68030/040/060, min. 4 MB Fast RAM).
- Copy the .lha archive to THEA1200 or mount the extracted _FSUAE.zip folder as DH0:.

## Controls
- Mouse / Joystick (Port 2): Pitch / Yaw
- LMB / Space: Fire Cannons | RMB / Tab: Afterburner | Left Alt / Return: Missile
- Q / A: Throttle +/- | F: Match Speed (75%) | Backspace / \: 0% / 100%
- E / T: Nearest / Next Target | S: Cycle Subsystem | R: Equalize Shields
- 1 / 2 / 3 / 4: ETS (Guns / Shields / Engines / Reset) | V: Wingman Orders | M: Music | ESC: Save & Exit

## Building with Original FreeSpace 2 (.vp) Assets
`./build_original_fs2.sh "/path/to/Freespace 2"`

## Screenshots
![Clean-room 1](docs/screen_1.png) ![FS2 1](docs/fs2_screen_1.png)
![Clean-room 2](docs/screen_2.png) ![FS2 2](docs/fs2_screen_2.png)
![Clean-room 3](docs/screen_3.png) ![FS2 3](docs/fs2_screen_3.png)
![Clean-room 4](docs/screen_4.png) ![FS2 4](docs/fs2_screen_4.png)
