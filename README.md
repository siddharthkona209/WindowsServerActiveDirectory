# Windows Active Directory Lab

## Overview:
Set up a simulated Windows Server Domain Controller and DNS server in Windows Server 2025 and a simulated workstation using Windows 11 Enterprise using separate Oracle VirtualBox VM's on an isolated internal network. The focus of the lab was in Windows Active Directory management, security, and group policy, with degrees of troubleshooting, both simulated and unintentional. 
A few of the domain management highlights of the lab included:
- Creating the AD and its organizational units and users
- Creating security groups, adding users to the appropriate groups, and dictating SMB share/NTFS permissions to folders depending on group
- Joining workstations to the domain and setting up Group Policy Objects
- Explored Domain GPO's related to Login security, writing powershell script to track and alert based on login attempt counts

## Architecture:
Hypervisor: Oracle VirtualBox  
Domain Controller: DC01  
DC IP: 10.10.10.10  
Workstation: PC01  
PC IP: 10.10.10.20  
AD Domain: corp.example.test

## Configuration:
Created an OU structure within corp.example.test sorting users, workstations, and corresponding global security groups  
Accounting, HR, and IT OUs with respective security groups (GS_IT, GS_HR, GS_Accounting)

<p align="center">
  <img src="Screenshots/Directory%20Creation.png" width="49%" alt="Active Directory OU structure">
  <img src="Screenshots/Directory%20Security%20Groups.png" width="49%" alt="Active Directory security groups">
</p>

Assigned employees (ex: HRuser01, ITuser01) to OUs and GS groups  
Different GS groups allowed for different access for different departments, allowing for Least Privilege 

## File Share and Access Control:
Created the "Accounting" folder on DC01 and shared it to the network  
First removed all permissions unrelated to Admin, system, and creator owner, and granted GS_Acccounting SMB share read and write permissions as well as NTFS modify permissions

<p align="center">
  <img src="Screenshots/File%20Sharing%20for%20GS_Accounting.png" width="45%" alt="SMB Share Permissions">
  <img src="Screenshots/NTFS%20Permissions%20for%20GS_Accounting%20.png" width="45%" alt="NTFS Permissions">
</p>

Required a given user to be in the GS_Accounting group for access to the folder, contrasted with an IT user who would not have those same permissions

| <img src="Screenshots/File%20share%20access%20permissions.png" width="47%" alt="Accounting employee effective access"> | <img src="Screenshots/File%20share%20access%20permissions%282%29.png" width="46%" alt="IT employee effective access"> |

## Group Policy Configuration:
Linked three GPOs to the Workstations OU to reflect policies that would be implemented to all domain workstations:  
- Idle workstation locking after 10 minutes of inactivity
- Enabled the auditing of login attempts to Windows Security logs
- Configured Defender Firewall to block inbound connections, but allow outbound connections

<p align="center">
  <img src="Screenshots/GPO%2010minlockout.png" width="45%" alt="Workstation inactivity lock policy">
  <img src="Screenshots/GPO%20LogonAuditing.png" width="45%" alt="Logon auditing policy">
</p>

<p align="center">
  <img src="Screenshots/GPO%20Firewall.png" width="55%" alt="Windows Defender Firewall Group Policy">
</p>

Verified each change on PC01 using powershell -> gpresult, as well as testing the phenomenon itself  

### Default Domain Policy Lockout
Configured a lockout after 5 failed password attempts with a 10 minute duration and a 10 minute reset cooldown
<p align="center">
  <img src="Screenshots/GPO%20Default%20Domain%20Policy%205%20Attempt%20Lockout.png" width="60%" alt="Domain account lockout policy">
</p>

Tested functionality using PC01 through HRuser01, intentionally locking myself out, and finding the Security Event ID 4740 (user account locked out)

<p align="center">
  <img src="Screenshots/GPO%20Default%20Domain%20Policy%205%20Attempt%20Lockout%20Result.png" width="60%" alt="Account lockout test result">
</p>

Unlocked the account using AD admin afterwards and confirmed the ability to log in again.

##Failed Login Monitor and Alert
Created a PowerShell script to record and analyze events of Windows Security 4625 (failed login):

<p align="center">
  <img src="Screenshots/Failed%20Login%20Powershell%20Alert.png" width="80%" alt="PowerShell failed login Script">
</p>

- Searches for failed logins over the last day
- tracks the offending users and adds to individual counts
- Has a "failcount" variable, past which an alert is issued for the offending user
- Reports back within the shell with alerts for exceeding failcount
  
<p align="center">
  <img src="Screenshots/Failed%20Login%20Powershell%20Output.png" width="60%" alt="FailedLoginReport.csv">
</p>

- Exports a "FailedLoginReport" CSV with "Name" and "Count" Columns for failed logins

<p align="center">
  <img src="Screenshots/Failed%20Login%20Powershell%20Failed%20Login%20REport%20CSV.png" width="60%" alt="FailedLoginReport.csv">
</p>

- Exports a larger "FailedLoginDetails" CSV with every instance, tracking time, logon type, status, and associated process behind the login prompt

<p align="center">
  <img src="Screenshots/Failed%20Login%20Powershell%20Failed%20Login%20Details%20CSV.png" width="60%" alt="FailedLoginReport.csv">
</p>

## Unexpected Miscellaneous Troubleshooting
1. Early on, had an issue where Kerberos authentication was failing due to a constant mismatch in time between DC01 and PC01, despite multiple commands to resync PC01

<p align="center">
  <img src="Screenshots/Time%20Desync%20error%20between%20domain%20and%20computer.png" width="100%" alt="Time synchronization error between domain controller and workstation">
</p>

Noticed that the clocks were slowly drifting apart, indicating an issue with how at least one of them was keeping time. Synced both to EST and did not have the issue again

2. Had an issue where PC01 would periodically shut itself down with no warning. Examining event viewer showed that there was no activation for the Windows 11 Enterprise demo because the VM had never been connected to the internet to undergo any Windows activation. Resolved by temporarily connecting the VM to the internet to allow the license to validate

3. Couldn't get the Login Alert Script to run in PowerShell. It kept failing due to a Windows Execution Policy

<p align="center">
  <img src="Screenshots/Failed%20Login%20Powershell%20Can't%20Output%20due%20to%20Windows%20Execution%20Policy.png" width="100%" alt="PowerShell script blocked by Windows execution policy">
</p>

Resolved for testing by doing an execution policy bypass line to temporarily exempt the script from the policy

## Skills Demonstrated
- Windows Server Administration
- Active Directory Domain Services
- DNS Configuration
- OU, Security Group, and User Management
- GPO Configuration and Execution
- SMB Share and NTFS permissions
- Windows Event Viewer Analysis
- Security Event Analysis and PowerShell scripting
