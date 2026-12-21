# Changelog

All notable changes to this project are documented in this file.

## [2027.1] - 2026-12-21

Modernization pass for Windows 10/11 as they exist in 2027. No new features;
behavior is preserved except where a step was broken, dead, or unsafe.

### Fixed
- **UAC self-elevation** no longer generates a VBScript. VBScript became a
  feature-on-demand with Windows 11 24H2 and is planned for removal, which would
  break elevation on future builds. Elevation now uses
  `Start-Process -Verb RunAs` from PowerShell.
- **Power plan step**: the script used to duplicate the built-in High Performance
  scheme but then activate and rename the *built-in* GUID, orphaning the duplicate
  and renaming a built-in scheme. It now activates the built-in scheme when present,
  or duplicates it, renames the copy to "Big Performance", and activates that.
- **Office update** step checks that `OfficeC2RClient.exe` exists before running it.
- **Disk check** switched from `chkdsk /r` (full offline surface scan, slow and
  unnecessarily hard on SSD/NVMe system drives) to online `chkdsk /scan`, with a
  boot-time `/spotfix` pass scheduled for the upcoming reboot so defects needing
  offline repair are actually queued (a quick no-op on a healthy volume).
- Normalized the `Sfc /ScanNow` switch to `Sfc /SCANNOW`.

### Removed
- The Windows 7-era `regsvr32` DLL re-registration block: most listed DLLs no
  longer exist on Windows 10/11 and `regsvr32 /s` failed silently while the script
  still reported success. DISM `/RestoreHealth` and SFC are the supported repairs.
- Dead cleanup paths from the Windows 3.x/XP era (`WIN386.SWP`, `windows\history`,
  `windows\cookies`, `windows\recent`, `ff*.tmp`), redundant 8.3-name duplicates of
  the temp folders, and no-op `del` calls on directories.
- The old Microsoft Teams (`Teams.exe`) kill-loop; the client was retired in
  July 2024. Only the new Teams client is handled.

### Added
- **Run log** at `%ProgramData%\WuFix-run.log`, outside the temp folders the script
  cleans: step markers plus the full teed output of DISM, SFC and chkdsk, so results
  survive the window closing and the mid-run temp cleanup.
- **Windows 10 end-of-support warning** (support ended 14 October 2025; consumer
  ESU ended 13 October 2026). The script still runs on Windows 10.
- **Version stamp** (`WUFIX_VERSION`) printed at startup and written to the log.
- **`.gitattributes`** enforcing CRLF for batch files (byte-exact storage), so the
  raw-file download in the README serves CRLF and cmd.exe parsing is reliable.
