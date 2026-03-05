@echo off
:: ============================================================
::  CIS Benchmark Hardening Script - Windows 10/11 Home
::  Based on CIS Microsoft Windows Benchmark (Level 1)
::  Safe for home use - preserves normal functionality
::  Run as Administrator
:: ============================================================

net session >nul 2>&1
if %errorLevel% NEQ 0 (
    echo [ERROR] Please run this script as Administrator.
    pause
    exit /b 1
)

echo ============================================================
echo  CIS Benchmark Hardening - Windows Home Edition
echo  Starting hardening process...
echo ============================================================
echo.

:: ============================================================
:: [1] ACCOUNT POLICIES
:: ============================================================
echo [*] Applying Account Policies...

:: Password must be at least 14 characters (CIS 1.1.4)
net accounts /minpwlen:14

:: Password history - remember last 24 passwords (CIS 1.1.1)
net accounts /uniquepw:24

:: Maximum password age - 365 days (CIS 1.1.2)
net accounts /maxpwage:365

:: Minimum password age - 1 day (CIS 1.1.3)
net accounts /minpwage:1

:: Account lockout threshold - 5 invalid attempts (CIS 1.2.1)
net accounts /lockoutthreshold:5

:: Account lockout duration - 15 minutes (CIS 1.2.2)
net accounts /lockoutduration:15

:: Reset lockout counter after 15 minutes (CIS 1.2.3)
net accounts /lockoutwindow:15

echo [OK] Account Policies applied.
echo.

:: ============================================================
:: [2] WINDOWS DEFENDER / ANTIVIRUS
:: ============================================================
echo [*] Configuring Windows Defender...

:: Enable Real-time protection
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v "DisableRealtimeMonitoring" /t REG_DWORD /d 0 /f

:: Enable cloud-delivered protection
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" /v "SpynetReporting" /t REG_DWORD /d 2 /f

:: Enable PUA (Potentially Unwanted Application) protection
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v "PUAProtection" /t REG_DWORD /d 1 /f

:: Enable behavior monitoring
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v "DisableBehaviorMonitoring" /t REG_DWORD /d 0 /f

:: Enable scanning of downloaded files and attachments
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v "DisableIOAVProtection" /t REG_DWORD /d 0 /f

echo [OK] Windows Defender configured.
echo.

:: ============================================================
:: [3] WINDOWS FIREWALL
:: ============================================================
echo [*] Configuring Windows Firewall...

:: Enable Windows Firewall for all profiles
netsh advfirewall set allprofiles state on

:: Set default inbound to block
netsh advfirewall set allprofiles firewallpolicy blockinbound,allowoutbound

:: Enable logging (dropped packets)
netsh advfirewall set allprofiles logging droppedconnections enable
netsh advfirewall set allprofiles logging maxfilesize 16384

:: Domain profile
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" /v "EnableFirewall" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" /v "DefaultInboundAction" /t REG_DWORD /d 1 /f

:: Private profile
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile" /v "EnableFirewall" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile" /v "DefaultInboundAction" /t REG_DWORD /d 1 /f

:: Public profile
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" /v "EnableFirewall" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" /v "DefaultInboundAction" /t REG_DWORD /d 1 /f

echo [OK] Windows Firewall configured.
echo.

:: ============================================================
:: [4] WINDOWS UPDATE
:: ============================================================
echo [*] Configuring Windows Update...

:: Enable automatic updates
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "NoAutoUpdate" /t REG_DWORD /d 0 /f

:: Auto-download and schedule install (4 = auto download and schedule)
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "AUOptions" /t REG_DWORD /d 4 /f

:: Enable Windows Update for other Microsoft products
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "SetPolicyDrivenUpdateSourceForOtherUpdates" /t REG_DWORD /d 1 /f

echo [OK] Windows Update configured.
echo.

:: ============================================================
:: [5] NETWORK SECURITY
:: ============================================================
echo [*] Applying Network Security settings...

:: Disable NetBIOS over TCP/IP (reduces attack surface)
reg add "HKLM\SYSTEM\CurrentControlSet\Services\NetBT\Parameters\Interfaces" /v "NetbiosOptions" /t REG_DWORD /d 2 /f

:: Disable LLMNR (Link-Local Multicast Name Resolution)
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient" /v "EnableMulticast" /t REG_DWORD /d 0 /f

:: Disable IPv6 if not needed (optional - comment out if you use IPv6)
:: reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters" /v "DisabledComponents" /t REG_DWORD /d 255 /f

:: Disable anonymous enumeration of SAM accounts (CIS 2.3.10.2)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v "RestrictAnonymousSAM" /t REG_DWORD /d 1 /f

:: Disable anonymous enumeration of shares (CIS 2.3.10.3)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v "RestrictAnonymous" /t REG_DWORD /d 1 /f

:: Require NTLMv2 and refuse LM & NTLM (CIS 2.3.11.7)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v "LmCompatibilityLevel" /t REG_DWORD /d 5 /f

:: Enable LDAP client signing (CIS 2.3.11.8)
reg add "HKLM\SYSTEM\CurrentControlSet\Services\LDAP" /v "LDAPClientIntegrity" /t REG_DWORD /d 1 /f

:: Disable sending unencrypted password to third-party SMB servers
reg add "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" /v "EnablePlainTextPassword" /t REG_DWORD /d 0 /f

:: Enable SMB signing (client - required)
reg add "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" /v "RequireSecuritySignature" /t REG_DWORD /d 1 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" /v "EnableSecuritySignature" /t REG_DWORD /d 1 /f

:: Enable SMB signing (server - required)
reg add "HKLM\SYSTEM\CurrentControlSet\Services\LanManServer\Parameters" /v "RequireSecuritySignature" /t REG_DWORD /d 1 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\LanManServer\Parameters" /v "EnableSecuritySignature" /t REG_DWORD /d 1 /f

echo [OK] Network Security settings applied.
echo.

:: ============================================================
:: [6] USER ACCOUNT CONTROL (UAC)
:: ============================================================
echo [*] Configuring UAC settings...

:: Enable UAC (CIS 2.3.17.1)
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "EnableLUA" /t REG_DWORD /d 1 /f

:: Prompt for consent on the secure desktop for admins (CIS 2.3.17.5)
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "ConsentPromptBehaviorAdmin" /t REG_DWORD /d 2 /f

:: Prompt for credentials for standard users (CIS 2.3.17.6)
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "ConsentPromptBehaviorUser" /t REG_DWORD /d 3 /f

:: Detect application installations and prompt (CIS 2.3.17.3)
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "EnableInstallerDetection" /t REG_DWORD /d 1 /f

:: Run all admins in Admin Approval Mode (CIS 2.3.17.7)
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "FilterAdministratorToken" /t REG_DWORD /d 1 /f

:: Virtualize file/registry write failures to per-user locations
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "EnableVirtualization" /t REG_DWORD /d 1 /f

echo [OK] UAC configured.
echo.

:: ============================================================
:: [7] AUDIT POLICY (Event Logging)
:: ============================================================
echo [*] Configuring Audit Policies...

:: Account Logon
auditpol /set /subcategory:"Credential Validation" /success:enable /failure:enable

:: Account Management
auditpol /set /subcategory:"User Account Management" /success:enable /failure:enable
auditpol /set /subcategory:"Security Group Management" /success:enable /failure:enable

:: Logon/Logoff
auditpol /set /subcategory:"Logon" /success:enable /failure:enable
auditpol /set /subcategory:"Logoff" /success:enable /failure:enable
auditpol /set /subcategory:"Account Lockout" /success:enable /failure:enable
auditpol /set /subcategory:"Special Logon" /success:enable /failure:enable

:: Object Access
auditpol /set /subcategory:"Removable Storage" /success:enable /failure:enable

:: Policy Change
auditpol /set /subcategory:"Audit Policy Change" /success:enable /failure:enable
auditpol /set /subcategory:"Authentication Policy Change" /success:enable /failure:enable

:: Privilege Use
auditpol /set /subcategory:"Sensitive Privilege Use" /success:enable /failure:enable

:: System
auditpol /set /subcategory:"System Integrity" /success:enable /failure:enable
auditpol /set /subcategory:"Security System Extension" /success:enable /failure:enable
auditpol /set /subcategory:"System Integrity" /success:enable /failure:enable

:: Process Tracking
auditpol /set /subcategory:"Process Creation" /success:enable /failure:disable

echo [OK] Audit Policies configured.
echo.

:: ============================================================
:: [8] EVENT LOG SIZES
:: ============================================================
echo [*] Configuring Event Log sizes...

:: Application log - 32MB
wevtutil sl Application /ms:32768000

:: Security log - 196MB (CIS recommendation)
wevtutil sl Security /ms:196608000

:: System log - 32MB
wevtutil sl System /ms:32768000

echo [OK] Event Log sizes configured.
echo.

:: ============================================================
:: [9] DISABLE UNNECESSARY / RISKY SERVICES
:: ============================================================
echo [*] Disabling unnecessary services...

:: Disable Remote Registry (CIS 5.x)
sc config "RemoteRegistry" start= disabled
sc stop "RemoteRegistry"

:: Disable Telnet (if installed)
sc config "TlntSvr" start= disabled >nul 2>&1

:: Disable WinRM (Windows Remote Management) - safe for home users
sc config "WinRM" start= disabled
sc stop "WinRM" >nul 2>&1

:: Disable Routing and Remote Access
sc config "RemoteAccess" start= disabled
sc stop "RemoteAccess" >nul 2>&1

:: Disable Simple TCP/IP Services (if installed)
sc config "simptcp" start= disabled >nul 2>&1

:: Disable FTP Publishing Service (if installed)
sc config "MSFTPSVC" start= disabled >nul 2>&1

:: Disable IIS Admin (if installed)
sc config "IISADMIN" start= disabled >nul 2>&1

:: Disable Peer Name Resolution Protocol (not needed for home users)
sc config "PNRPsvc" start= disabled >nul 2>&1

:: Disable HomeGroup services (deprecated in Windows 10 1803+)
sc config "HomeGroupListener" start= disabled >nul 2>&1
sc config "HomeGroupProvider" start= disabled >nul 2>&1

:: Disable Infrared Monitor (rarely needed)
sc config "irmon" start= disabled >nul 2>&1

:: Disable Message Queuing (not needed for home users)
sc config "MSMQ" start= disabled >nul 2>&1

echo [OK] Unnecessary services disabled.
echo.

:: ============================================================
:: [10] SCREEN LOCK / INACTIVITY SETTINGS
:: ============================================================
echo [*] Configuring Screen Lock settings...

:: Screen saver timeout - 900 seconds (15 minutes) (CIS)
reg add "HKCU\Control Panel\Desktop" /v "ScreenSaveTimeOut" /t REG_SZ /d "900" /f

:: Enable screen saver
reg add "HKCU\Control Panel\Desktop" /v "ScreenSaveActive" /t REG_SZ /d "1" /f

:: Require password on screen saver resume
reg add "HKCU\Control Panel\Desktop" /v "ScreenSaverIsSecure" /t REG_SZ /d "1" /f

:: Machine inactivity limit (interactive logon) - 900 seconds
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "InactivityTimeoutSecs" /t REG_DWORD /d 900 /f

echo [OK] Screen Lock settings applied.
echo.

:: ============================================================
:: [11] CREDENTIAL / SECRETS PROTECTION
:: ============================================================
echo [*] Configuring Credential Protection...

:: Enable Credential Guard prerequisite: no storing LAN Manager hash
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v "NoLMHash" /t REG_DWORD /d 1 /f

:: Enable LSA Protection (RunAsPPL)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v "RunAsPPL" /t REG_DWORD /d 1 /f

:: Prevent caching of logon credentials (limit cached logons to 4)
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v "CachedLogonsCount" /t REG_SZ /d "4" /f

:: Do not display last username on logon screen (CIS 2.3.7.4)
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "DontDisplayLastUserName" /t REG_DWORD /d 1 /f

:: Require Ctrl+Alt+Del (CIS 2.3.7.1)
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "DisableCAD" /t REG_DWORD /d 0 /f

echo [OK] Credential Protection configured.
echo.

:: ============================================================
:: [12] REMOTE ACCESS / RDP HARDENING
:: ============================================================
echo [*] Configuring Remote Access settings...

:: Disable Remote Assistance (CIS)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Remote Assistance" /v "fAllowToGetHelp" /t REG_DWORD /d 0 /f

:: Disable RDP (Windows Home doesn't support hosting, but disable anyway)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server" /v "fDenyTSConnections" /t REG_DWORD /d 1 /f

:: If RDP must be used - require NLA (Network Level Authentication)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" /v "UserAuthentication" /t REG_DWORD /d 1 /f

:: Set RDP encryption level to high (CIS)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" /v "MinEncryptionLevel" /t REG_DWORD /d 3 /f

echo [OK] Remote Access settings applied.
echo.

:: ============================================================
:: [13] INTERNET EXPLORER / LEGACY BROWSER HARDENING
:: ============================================================
echo [*] Applying IE/Legacy browser hardening...

:: Disable Internet Explorer Enhanced Security (IE is deprecated but still present)
reg add "HKLM\SOFTWARE\Policies\Microsoft\Internet Explorer\Main" /v "DisableFirstRunCustomize" /t REG_DWORD /d 1 /f

:: Disable auto-open of downloads
reg add "HKCU\Software\Microsoft\Windows\Shell\AttachmentExecute" /v "" /t REG_SZ /d "" /f

:: Enable SmartScreen Filter
reg add "HKCU\Software\Microsoft\Internet Explorer\PhishingFilter" /v "EnabledV9" /t REG_DWORD /d 1 /f

echo [OK] Browser hardening applied.
echo.

:: ============================================================
:: [14] WINDOWS EXPLORER / SHELL HARDENING
:: ============================================================
echo [*] Hardening Windows Explorer settings...

:: Show file extensions (important for detecting fake files)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "HideFileExt" /t REG_DWORD /d 0 /f

:: Show hidden files
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "Hidden" /t REG_DWORD /d 1 /f

:: Disable Autorun/AutoPlay for all drives (CIS)
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v "NoAutoplayfornonVolume" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\IniFileMapping\Autorun.inf" /v "" /t REG_SZ /d "@SYS:DoesNotExist" /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v "NoDriveTypeAutoRun" /t REG_DWORD /d 255 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v "NoDriveTypeAutoRun" /t REG_DWORD /d 255 /f

echo [OK] Explorer settings hardened.
echo.

:: ============================================================
:: [15] POWERSHELL HARDENING
:: ============================================================
echo [*] Configuring PowerShell security...

:: Set PowerShell execution policy to RemoteSigned (CIS)
powershell -Command "Set-ExecutionPolicy RemoteSigned -Scope LocalMachine -Force" >nul 2>&1

:: Enable PowerShell Script Block Logging (CIS 18.9.95.1)
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging" /v "EnableScriptBlockLogging" /t REG_DWORD /d 1 /f

:: Enable PowerShell Transcription
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\PowerShell\Transcription" /v "EnableTranscripting" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\PowerShell\Transcription" /v "EnableInvocationHeader" /t REG_DWORD /d 1 /f

echo [OK] PowerShell security configured.
echo.

:: ============================================================
:: [16] WINDOWS DEFENDER EXPLOIT PROTECTION (DEP / ASLR)
:: ============================================================
echo [*] Configuring Exploit Protection...

:: Enable DEP (Data Execution Prevention) for all programs
bcdedit /set nx AlwaysOn >nul 2>&1

:: Configure EMET/Exploit Protection settings via PowerShell
powershell -Command "Set-ProcessMitigation -System -Enable DEP,SEHOP,ForceRelocateImages,BottomUp,HighEntropy" >nul 2>&1

echo [OK] Exploit Protection configured.
echo.

:: ============================================================
:: [17] PRIVACY / TELEMETRY REDUCTION (while keeping Windows functional)
:: ============================================================
echo [*] Reducing unnecessary telemetry...

:: Set telemetry to Security level (1 = basic, reduces data sent to MS)
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v "AllowTelemetry" /t REG_DWORD /d 1 /f

:: Disable advertising ID
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" /v "Enabled" /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo" /v "DisabledByGroupPolicy" /t REG_DWORD /d 1 /f

:: Disable Activity History / Timeline (CIS 18.1.3)
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v "EnableActivityFeed" /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v "PublishUserActivities" /t REG_DWORD /d 0 /f

echo [OK] Telemetry settings updated.
echo.

:: ============================================================
:: [18] SECURE DNS (Optional but recommended)
:: ============================================================
echo [*] Configuring DNS security...

:: Prefer encrypted DNS (Cloudflare 1.1.1.1 as example - safe for home)
:: This sets the DNS client to prefer DoH when available
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters" /v "EnableAutoDoh" /t REG_DWORD /d 2 /f

echo [OK] DNS security configured.
echo.

:: ============================================================
:: [19] BITLOCKER NOTE (Windows Home Limitation)
:: ============================================================
echo [NOTE] BitLocker full-disk encryption requires Windows Pro or higher.
echo        Windows Home includes "Device Encryption" - ensure it is enabled:
echo        Settings ^> Update ^& Security ^> Device encryption
echo.

:: ============================================================
:: [20] ENABLE SECURE BOOT CHECK NOTE
:: ============================================================
echo [NOTE] Please verify the following manually in Windows Security:
echo        1. Secure Boot is enabled (UEFI firmware settings)
echo        2. TPM 2.0 is enabled
echo        3. Core Isolation / Memory Integrity is ON
echo           (Windows Security ^> Device Security ^> Core isolation details)
echo.

:: ============================================================
:: FINAL CLEANUP AND SUMMARY
:: ============================================================
echo ============================================================
echo  HARDENING COMPLETE
echo ============================================================
echo.
echo  Applied CIS Benchmark settings:
echo   [1]  Account Policies (password/lockout)
echo   [2]  Windows Defender Antivirus
echo   [3]  Windows Firewall (all profiles)
echo   [4]  Windows Update (auto-enabled)
echo   [5]  Network Security (SMB signing, NTLM hardening)
echo   [6]  UAC (Admin Approval Mode)
echo   [7]  Audit Policy (login, privilege, policy events)
echo   [8]  Event Log sizes (Security: 192MB)
echo   [9]  Disabled risky services (RemoteRegistry, WinRM, etc.)
echo   [10] Screen lock and inactivity timeout (15 min)
echo   [11] Credential protection (LSA, no LM hash)
echo   [12] Remote Access / RDP disabled
echo   [13] Legacy browser hardening
echo   [14] Explorer (show extensions, disable AutoRun)
echo   [15] PowerShell (RemoteSigned + script logging)
echo   [16] DEP / ASLR / Exploit Protection
echo   [17] Telemetry reduced (Basic level)
echo   [18] DNS-over-HTTPS preferred
echo.
echo  Manual actions still required:
echo   - Enable Device Encryption (Settings)
echo   - Verify Secure Boot in UEFI
echo   - Enable Memory Integrity (Windows Security)
echo   - Review any LOB apps that use disabled services
echo.
echo  A system restart is recommended for all settings to take effect.
echo ============================================================

pause
