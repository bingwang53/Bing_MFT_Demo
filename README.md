# Bing MFT Demo Automation

This folder contains helper scripts to automate your local MFT + API verification demo.

## Files

- `config.ps1.example`: copy to `config.ps1` and fill values
- `upload_sftp.ps1`: uploads `po_good.edi` or `po_bad.edi` to partner SFTP
- `verify_api.ps1`: checks APIC `/orders` for expected customer/order
- `verify_db.ps1`: checks MySQL `product_order_db` for recent orders
- `run_demo.ps1`: runs upload + API/DB checks in sequence

## Quick Start

1. Copy config template:

```powershell
Copy-Item .\config.ps1.example .\config.ps1
```

2. Edit `config.ps1` values for your environment.

3. Run happy path:

```powershell
.\run_demo.ps1 -FileType good
```

4. Run bad path:

```powershell
.\run_demo.ps1 -FileType bad
```

## Notes

- `upload_sftp.ps1` supports two modes:
  - WinSCP SFTP upload (`UseWinSCP = $true`)
  - Local drop folder copy (`UseLocalDropFolder = $true`)
- Use local drop folder mode if your IWHI MFT pickup is watching a local/shared path.
