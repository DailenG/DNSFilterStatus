# DNSFilterStatus

[![PowerShell Gallery](https://img.shields.io/powershellgallery/v/DNSFilterStatus?label=PSGallery&color=blue)](https://www.powershellgallery.com/packages/DNSFilterStatus)
[![PowerShell Gallery Downloads](https://img.shields.io/powershellgallery/dt/DNSFilterStatus?label=Downloads&color=green)](https://www.powershellgallery.com/packages/DNSFilterStatus)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

**Tells you if the DNSFilter roaming client is installed, and which DNS servers it's actually forwarding to.**

DNSFilter's Windows agent ("DNS Agent") binds a local DNS proxy to `127.0.0.1` and forwards queries upstream to resolvers of its own choosing. Because Windows itself is pointed at the loopback address, `Get-DnsClientServerAddress` and `ipconfig /all` only ever show `127.0.0.1` - the real upstream DNS servers are hidden inside the agent's own configuration file.

DNSFilterStatus reads that configuration directly and surfaces what's really going on, with no administrator privileges required.

---

## Installation

### PowerShell Gallery (Recommended)

```powershell
Install-Module -Name DNSFilterStatus -Scope CurrentUser
```

### Manual

```powershell
git clone https://github.com/DailenG/DNSFilterStatus.git "$env:USERPROFILE\Documents\PowerShell\Modules\DNSFilterStatus"
Import-Module DNSFilterStatus
```

---

## Quick Start

```powershell
Import-Module DNSFilterStatus

# Is it installed, and what's it using?
Get-DNSFilterStatus

# Just the resolver list
(Get-DNSFilterStatus).DNSServers

# Quick pass/fail for a script or RMM check
if ((Get-DNSFilterStatus).Installed) { 'DNSFilter is present' }
```

Example output:

```
Installed ConfigPath                                          DNSServers
--------- ----------                                          ----------
     True C:\ProgramData\DNS Agent\Settings\appsettings.json  {192.168.100.5, 192.168.100.10}
```

---

## Functions

| Function | Description |
|---|---|
| `Get-DNSFilterStatus` | Returns install status and the upstream DNS resolvers from the agent's `LoopbackProxy.LocalResolvers` config |

### `Get-DNSFilterStatus`

Checks, in order:

1. `%ProgramData%\DNS Agent\Settings\appsettings.json`
2. `%ProgramData%\DNSFilter, Inc\Settings\appsettings.json`
3. `%ProgramData%\DNSAgent\Settings\appsettings.json`
4. `%ProgramData%\DNSFilter, Inc\Settings\appsettings.overrides.json`

covering both the standard installer and whitelabel/MSP-branded deployments. If no config file is found at any of those paths, it falls back to checking for the `DNS Agent` / `DNSFilter Agent` / `DNSAgent` Windows service so an install can still be flagged even when the DNS server list itself isn't available.

Returns a `PSCustomObject` with:

| Property | Type | Description |
|---|---|---|
| `Installed` | `bool` | Whether the agent's config file or service was found |
| `DNSServers` | `string[]` | The upstream resolvers from `LoopbackProxy.LocalResolvers` |
| `ConfigPath` | `string` | The config file path that was actually read (`$null` if none was found) |

Supports `-ConfigPath <path>` to read a specific file instead of searching the default locations (useful for testing, or an install in a nonstandard location).

---

## Requirements

- Windows PowerShell 5.1+ or PowerShell 7+
- No administrator privileges needed - `ProgramData` is readable by any user

## License

[MIT](LICENSE)
