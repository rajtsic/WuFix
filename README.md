# Windows Optimization Script

Welcome to the Windows Optimization Script! This script is designed to simplify and streamline various optimization tasks on your Windows system using native Windows commands. It covers a wide range of tasks to enhance your system's performance and stability. Please read this readme carefully before using the script.

## Table of Contents

- [Introduction](#introduction)
- [Usage](#usage)
  - [Option 1: Ease of use with single copy paste via Command Prompt (CMD)](#option-1-ease-of-use-with-command-promt)
  - [Option 2: Double-Click to Run](#option-2-double-click-to-run)
- [Script Variants](#script-variants)
  - [onlyWufix](#onlywufix)
  - [Normal](#normal)
- [Important Notes](#important-notes)
- [Runtime](#runtime)
- [Support and Feedback](#support-and-feedback)
- [Acknowledgments](#Acknowledgments)

## Introduction

This script simplifies a variety of optimization tasks for your Windows system. It includes tasks like enabling system restore, configuring service startup types, disabling Cortana, stopping Xbox-related services, adjusting power settings for better performance, cleaning temporary files, and resetting Windows Update policies.

## Usage

### Option 1: Ease of use with Command Prompt

Most ease of use, copy the following command, open cmd, copy the following command and paste it into cmd and press enter - et voilà!:

```shell
curl.exe -L --fail -o "%USERPROFILE%\Downloads\WuFix-main.CMD" https://raw.githubusercontent.com/rajtsic/WuFix/main/WuFix-main.CMD && "%USERPROFILE%\Downloads\WuFix-main.CMD" && exit
```

### Option 2: Double-Click to Run

The script is designed to automatically request and acquire administrative rights at the beginning. To run the script, simply follow these steps:

1. **Download the Script:** Download the script file to your computer.

2. **Rightclick and unblock** Locate the downloaded script file and right-click on it > choose properties > unblock > ok

3. **Double-Click to Run:** Double-click on it. The script will automatically request administrative rights when needed. It also supports being started from an already elevated Command Prompt.



## Script Variants

The script comes in two variants: "onlyWufix" and "Normal," each serving different purposes.

### onlyWufix

The "onlyWufix" variant mainly performs the following tasks:

- Checks for admin rights and elevates permissions if necessary.
- Creates a system restore point.
- Deletes temporary files.
- Resets BITS (Background Intelligent Transfer Service).
- Runs DISM (Deployment Imaging Service and Management Tool) scan.
- Executes SFC (System File Checker) scan.
- Reboots the system.
- Runs a chkdsk scan.

This script is effective in resolving Windows update issues and serves as a general system maintenance tool.

### Normal

The "Normal" variant does more for system performance and is targeted towards business and enterprise end-user computers but can be used by any Windows user. In addition to the tasks performed by "onlyWufix," the "Normal" script also:

- Stops and disables startup Xbox-related services.
- Disables Cortana (End of Life).
- Enables the use of the Print Screen button to open the Snipping Tool.
- Enables Storage Sense and configures basic settings.
- Customizes visual effects for enhanced performance.
- Enables Processor Performance Boost mode (if compatible hardware is present).
- Sets minimum and maximum processor states to 100% when plugged in.

## Important Notes

This script makes significant changes to your system settings, services, and configurations. Only use it if you are confident in its effects.

The launch command intentionally uses `curl.exe -L --fail -o` and `%USERPROFILE%` so downloads follow GitHub redirects, fail cleanly on HTTP errors, and work for usernames or profile paths that contain spaces.

Current Windows 10/11 compatibility notes:

- Windows 10 reached end of support on 14 October 2025 (consumer ESU ended 13 October 2026). The script still runs on Windows 10 but shows an end-of-support warning; Windows 11 is the only supported path.
- The script uses PowerShell/CIM for OS detection, System Restore setup and UAC self-elevation instead of WMIC and VBScript, because both WMIC and VBScript are deprecated or removed on newer Windows builds.
- Running the script from an already elevated Command Prompt is supported; it no longer depends on a temporary SID file that only existed after UAC self-elevation.
- Missing optional services or cache folders are skipped instead of stopping the full run.
- The disk check uses the online `chkdsk /scan` instead of `/r`: no full surface scan, no unnecessary wear on SSD/NVMe drives. Defects that need offline repair are queued for the upcoming reboot via a scheduled boot-time `chkdsk /spotfix` pass (a quick no-op when the volume is healthy).
- A run log is written to `%ProgramData%\WuFix-run.log` (outside the temp folders the script cleans) with step markers plus the full output of DISM, SFC and chkdsk. Attach it when asking for help.

### 2027 edition changes

- UAC self-elevation switched from generated VBScript to PowerShell (`Start-Process -Verb RunAs`), because VBScript became a feature-on-demand with Windows 11 24H2 and is planned for removal.
- Fixed the power-plan step: it used to duplicate the High Performance scheme but then activate and rename the built-in scheme instead of the duplicate. Now the built-in scheme is activated when present, otherwise a renamed copy ("Big Performance") is created and activated.
- Removed the Windows 7-era `regsvr32` DLL re-registration block (those DLLs no longer exist on Windows 10/11; DISM and SFC are the supported repair path).
- Removed dead cleanup paths from the Windows 3.x/XP era (`WIN386.SWP`, `windows\history`, `cookies`, `recent`, `ff*.tmp`) and the old Microsoft Teams kill-loop (retired July 2024).
- The Office update step now checks that `OfficeC2RClient.exe` exists before running it.
- Added the run log described above, a version stamp, and `.gitattributes` enforcement of CRLF line endings.

## Runtime

The script may take some time to complete, depending on your system's hardware and the tasks being performed. On average, it takes about 20-30 minutes to run within CMD.
The script will prompt you to reboot at the end. The disk check now runs online (`chkdsk /scan`), so it no longer adds a long offline scan after the reboot; defects needing offline repair are queued for a boot-time `/spotfix` pass at that reboot.

## Support and Feedback

For any questions, issues, or feedback related to this script, please visit the [GitHub Discussions page](https://github.com/rajtsic/WuFix/discussions). Your feedback is valuable in improving this script for the community.

Enjoy an optimized Windows experience! 🚀

<!-- ACKNOWLEDGMENTS -->
## Acknowledgments

Use this space to list resources you find helpful and would like to give credit to. I've included a few of my favorites to kick things off!

* [NicoKnowsTech and the NKT_tool project](https://github.com/NicoKnowsTech/NicoKnowsTech)
* [bmrf and the Tron project](https://github.com/bmrf/tron)
* [othneildrew and the Best-README-Template project](https://github.com/othneildrew/Best-README-Template)
