# IdleOn Multi-Account Manager — Phase 1

Phase 1 adds a configurable PowerShell launch engine while keeping the existing VBS launchers available. It focuses on safe, predictable launching; the graphical manager, backup/restore, and process-closing controls are planned for later phases.

## Requirements
- Windows 10 or Windows 11
- PowerShell 5.1 or later
- Steam version of Legends of IdleOn
- A local copy of LegendsOfIdleon.exe

## First run
1. Download the repository or clone it.
2. Open PowerShell in the repository folder.
3. Run:
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\launcher\IdleOn-Manager.ps1" -Configure
4. On first run, the manager creates %APPDATA%\IdleOnManager\config.json and opens it in Notepad.
5. Set executablePath to the full path of LegendsOfIdleon.exe and save.

The starter configuration includes two accounts. Add more objects to the accounts array, giving each account a unique id and unique profilePath. Environment variables such as %APPDATA% are expanded automatically.

## Commands
List accounts:
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\launcher\IdleOn-Manager.ps1" -List

Launch one account:
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\launcher\IdleOn-Manager.ps1" -AccountId account-1

Launch all accounts:
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\launcher\IdleOn-Manager.ps1" -All

Override the delay:
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\launcher\IdleOn-Manager.ps1" -All -DelaySeconds 8

## Safety and behavior
- Validates the configured executable before starting.
- Creates missing profile directories.
- Checks running LegendsOfIdleon.exe command lines and skips a profile that already appears to be running.
- Does not terminate game processes, modify the registry, collect credentials, or send data over the network.
- Writes logs to %APPDATA%\IdleOnManager\launcher.log.
- Each account must use a different profile directory.
- Process detection depends on Windows exposing process command lines through CIM; if access is restricted, detection may be incomplete.

## Existing launchers
The existing VBS launchers remain unchanged and available in Phase 1.

## Known limitations
This is a launch-engine foundation, not yet the full GUI manager. Account editing is done in JSON. Backup/restore, closing selected accounts, GUI controls, portable packaging, and installer are follow-up work.

The separate-profile method is not a guarantee of game-policy approval or compatibility. The project has only tested Google Sign-In; other sign-in methods are unverified. Review the game's current rules and maintain local backups.
