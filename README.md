# Auto IT

A little PowerShell menu I put together to speed up the more repetitive stuff I do day to day — unlocking accounts, resetting passwords, remoting into machines, pushing files over, etc. 

I made it for my own desktop-support work and ended up sharing it with my team. Some of the newer
guys I've trained say they use it every day.

## What it does

- Look up an AD user
- See who's logged into a PC
- Restart a PC
- Unlock an AD account
- Reset a password
- RDP into a PC
- Open a remote PowerShell session
- Send a file to a PC
- Pop a message up on someone's screen
- Browse a PC's C$ share
- Toggle Ethernet / Wi-Fi

## Setup

Edit the few variables at the top of the script (your file server, Wi-Fi SSID, adapter names), then
run it:

```powershell
.\AutoIT.ps1
```

Pick an option from the menu, hit `0` to quit.

## A couple notes

- No passwords are saved in the script — it asks once with `Get-Credential` and reuses it for the
  session.
- You'll need the ActiveDirectory module for the AD options, and rights to do the remote stuff.
- Might add logging and a non-interactive mode down the line.
