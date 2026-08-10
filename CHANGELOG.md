# Changelog

All notable changes to DNSFilterStatus will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.1] - 2026-08-10

### Added

- All shipped files (`.psd1`, `.psm1`, `Public/*.ps1`, `Private/*.ps1`) are now Authenticode-signed via Azure Trusted Signing, so the module loads cleanly under a `RemoteSigned` execution policy and in Constrained Language Mode environments.

## [1.0.0] - 2026-08-10

### Added

- `Get-DNSFilterStatus`: detects an installed DNSFilter roaming client and returns the upstream DNS resolvers it's actually forwarding to, read from `LoopbackProxy.LocalResolvers` in the agent's own `appsettings.json`.
- Searches all known `ProgramData` install locations (`DNS Agent`, `DNSFilter, Inc`, `DNSAgent`) to handle whitelabel/MSP-branded installs.
- Falls back to Windows service detection (`DNS Agent` / `DNSFilter Agent` / `DNSAgent`) so an install can still be flagged even if the config file can't be found.
- `-ConfigPath` parameter to point at a nonstandard or offline config file.
- Structured `PSCustomObject` output for pipeline/RMM consumption.
- Pester test suite covering module integrity and function behavior.
