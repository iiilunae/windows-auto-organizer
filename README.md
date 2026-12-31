# Windows Auto File Organizer

Lightweight background automation utility built with **PowerShell** and **VBScript** to keep Windows folders automatically organized by file type and rules — running silently with zero UI clutter.

## Files

- `auto_organize.ps1` — Core PowerShell engine that monitors and sorts files automatically.
- `Start_Hidden.vbs` — Silent launcher wrapper to run the PowerShell script invisibly at startup.

## Setup

1. Review the folder paths and categorization rules inside `auto_organize.ps1` and update them for your machine.
2. Test manually first in PowerShell:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\auto_organize.ps1
   ```
3. To run automatically on Windows startup, copy `Start_Hidden.vbs` (or a shortcut to it) into:
   ```text
   %APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup
   ```
