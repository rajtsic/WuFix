 (cd "$(git rev-parse --show-toplevel)" && git apply --3way <<'EOF' 
diff --git a/README.md b/README.md
index 50448dd19ada6a212acf0865008f96bd2eec5d3e..0810d45ef9342ee3158f21ffb495366424a2f90a 100644
--- a/README.md
+++ b/README.md
@@ -1,98 +1,106 @@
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
 
-### Option 1: Ease of use with command promt
+### Option 1: Ease of use with Command Prompt
 
 Most ease of use, copy the following command, open cmd, copy the following command and paste it into cmd and press enter - et voilà!:
 
 ```shell
-curl https://raw.githubusercontent.com/rajtsic/WuFix/main/WuFix-main.CMD > C:\Users\%USERNAME%\Downloads\WuFix-main.CMD && C:\Users\%USERNAME%\Downloads\WuFix-main.CMD && exit
+curl.exe -L --fail -o "%USERPROFILE%\Downloads\WuFix-main.CMD" https://raw.githubusercontent.com/rajtsic/WuFix/main/WuFix-main.CMD && "%USERPROFILE%\Downloads\WuFix-main.CMD" && exit
 ```
 
 ### Option 2: Double-Click to Run
 
 The script is designed to automatically request and acquire administrative rights at the beginning. To run the script, simply follow these steps:
 
 1. **Download the Script:** Download the script file to your computer.
 
 2. **Rightclick and unblock** Locate the downloaded script file and right-click on it > choose properties > unblock > ok
 
-3. **Double-Click to Run:** (dont start as admin) Double-click on it. The script will automatically request and acquire administrative rights and proceed.
+3. **Double-Click to Run:** Double-click on it. The script will automatically request administrative rights when needed. It also supports being started from an already elevated Command Prompt.
 
 
 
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
 
+The launch command intentionally uses `curl.exe -L --fail -o` and `%USERPROFILE%` so downloads follow GitHub redirects, fail cleanly on HTTP errors, and work for usernames or profile paths that contain spaces.
+
+Current Windows 10/11 compatibility notes:
+
+- The script now uses PowerShell/CIM for OS detection and System Restore setup instead of WMIC, because WMIC is deprecated and is removed from newer Windows 11 feature updates.
+- Running the script from an already elevated Command Prompt is supported; it no longer depends on a temporary SID file that only existed after UAC self-elevation.
+- Missing optional services or cache folders are skipped instead of stopping the full run.
+
 ## Runtime
 
-The script may take some time to complete, depending on your system's hardware and the tasks being performed. On average, it takes about 20-30 minutes to run within CMD. 
+The script may take some time to complete, depending on your system's hardware and the tasks being performed. On average, it takes about 20-30 minutes to run within CMD.
 The script will prompt you to reboot, and after that, the chkdsk scan can take an additional 20-30 minutes or even longer.
 
 ## Support and Feedback
 
 For any questions, issues, or feedback related to this script, please visit the [GitHub Discussions page](https://github.com/rajtsic/WuFix/discussions). Your feedback is valuable in improving this script for the community.
 
 Enjoy an optimized Windows experience! 🚀
 
 <!-- ACKNOWLEDGMENTS -->
 ## Acknowledgments
 
 Use this space to list resources you find helpful and would like to give credit to. I've included a few of my favorites to kick things off!
 
 * [NicoKnowsTech and the NKT_tool project](https://github.com/NicoKnowsTech/NicoKnowsTech)
 * [bmrf and the Tron project](https://github.com/bmrf/tron)
-* [othneildrew and the Best-README-Template project](https://github.com/othneildrew/Best-README-Template) 
+* [othneildrew and the Best-README-Template project](https://github.com/othneildrew/Best-README-Template)
 
EOF
)
