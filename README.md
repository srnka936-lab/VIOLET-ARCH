# VIOLET-ARCH (`v1.0.0`)

**VIOLET-ARCH** is a lightweight, zero-compositor Arch Linux desktop distribution built for low-latency gaming, older/mid-range hardware, and fast daily productivity.

## Highlights
- **Zero-Compositor X11 Desktop:** Pure **Openbox + Tint2 + xfdesktop** without Picom for minimal input lag, low RAM footprint (~350 MB idle), and zero compositor freezes across Intel, AMD, and NVIDIA GPUs.
- **Adaptive Top / Bottom Taskbar:** Switch between bottom and top taskbar layouts in one click—Start Menu, Wi-Fi, Volume, Notifications, Calendar, and the live System Monitor widget reposition automatically.
- **Gaming & Thermal Control Center:** Hardware-aware CPU turbo/TDP unlock (`intel_pstate`, AMD `boost`, ACPI `platform_profile`), safe Intel/AMD/NVIDIA undervolt & power-limit tuning, raw mouse input, and stability testing.
- **Dual-Boot & Single-OS Installer (`violet-installer`):** Guided graphical installer with automatic EFI/BIOS detection, side-by-side dual-boot alongside Windows/Linux, and clean full-disk wipe.
- **Built-in Tools:** Custom Start Menu (`violet-start`), App Store (`violet-store`), Sortable Task Manager (`violet-tasks`), Lock Screen (`violet-lock`), Login Greeter (`violet-greeter`), and First-Boot Setup Wizard (`violet-welcome`).

## Live Environment
- **User / Password:** `violet` / `violet` (auto-login enabled on Live ISO)
- **Shortcuts:** `Super` (Start Menu), `Super+E` (Files), `Super+Return` (Terminal), `Super+L` (Lock), `Ctrl+Shift+Esc` (Task Manager)

## Flashing to USB
Write the ISO directly to a USB stick (replace `/dev/sdX` with your USB drive):

    sudo dd bs=4M if=VIOLET-ARCH-Stable-v1.0.0.iso of=/dev/sdX status=progress oflag=sync
