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
  <img src="Screenshots/Directory%20Creation.png" width="45%" alt="Active Directory OU structure">
  <img src="Screenshots/Directory%20Security%20Groups.png" width="45%" alt="Active Directory security groups">
</p>

Assigned employees (ex: HRuser01, ITuser01) to OUs and GS groups  
Different GS groups allowed for different access for different departments, allowing for Least Privilege 

## File Share and Access Control:
Created the "Accounting" folder on DC01 and shared it to the network  
First granted GS_Acccounting SMB share read and write permissions as well as NTFS modify permissions, contrasted with an IT user who would not have those same permissions

| <img src="Screenshots/File%20share%20access%20permissions.png" width="350" alt="Accounting employee effective access"> | <img src="Screenshots/File%20share%20access%20permissions%282%29.png" width="350" alt="IT employee effective access"> |

