# DEMO_FLOW_GUIDE.md

# IWHI Demo Flow Guide (MFT + B2B + APIC)

This guide is a step-by-step script to run a live demo using assets in this folder.

## Demo Goal

Show an end-to-end enterprise integration flow:

1. Partner file arrives (MFT)
2. B2B validates/transforms the EDI PO
3. Integration calls APIC-managed Order API
4. Order is visible in backend/API/DB

## Prerequisites

- IWHI tenant access (MFT, B2B, Integration, APIC)
- Published APIC Product/Plan for `/orders`
- Valid app credentials (`x-ibm-client-id`, optional secret)
- FastAPI backend running and reachable by APIC target
- `config.ps1` configured in this folder

## Demo Artifacts

- Good EDI: `C:\Users\BingWang\Bing_B2B_demo\po_good.edi`
- Bad EDI: `C:\Users\BingWang\Bing_B2B_demo\po_bad.edi`
- Automation scripts: `run_demo.ps1`, `upload_sftp.ps1`, `verify_api.ps1`, `verify_db.ps1`

## 10-Minute Demo Script

### 1) Opening (1 min)

Say:

"I’ll show how IWHI handles file-based B2B onboarding and routes business transactions through managed APIs."

Show:

- high-level architecture (MFT -> B2B -> APIC -> FastAPI -> MySQL)

### 2) Happy Path: Good PO (4 min)

Action:

```powershell
cd C:\Users\BingWang\Bing_MFT_Demo
.\run_demo.ps1 -FileType good
```

Show in UI:

1. MFT transfer/job status = success
2. B2B transaction status = processed (not ignored)
3. Integration flow execution = success
4. APIC analytics shows `/orders` call
5. Orders visible in app/API/DB

Say:

"A partner 850 document was securely transferred, validated, transformed, and posted through APIC governance to the order backend."

### 3) Negative Path: Bad PO (3 min)

Action:

```powershell
cd C:\Users\BingWang\Bing_MFT_Demo
.\run_demo.ps1 -FileType bad
```

Show in UI:

1. File transfer may still succeed
2. B2B validation/rule rejects or errors document
3. No successful API order creation for bad document
4. Error details and traceability are visible

Say:

"This demonstrates governance and resilience: invalid partner payloads are controlled and observable."

### 4) Value Close (2 min)

Say:

- "MFT secures and audits file movement"
- "B2B standardizes partner document handling"
- "APIC enforces API security, plans, and analytics"
- "Together this is a single hybrid integration operating model"

## Presenter Checklist

Before session:

1. Confirm FastAPI is up (`http://127.0.0.1:8000/docs` if local)
2. Confirm APIC endpoint and credentials are valid
3. Confirm partner/agreement is active for X12 850
4. Confirm good PO has `SE*8*0001~`
5. Open these tabs beforehand:
   - MFT transfers page
   - B2B transactions page
   - APIC analytics
   - Orders viewer (`orders.php` or Swagger)

## Troubleshooting During Demo

- Transaction shows `Unknown/Ignored`:
  - partner IDs/qualifiers not matched in agreement
- APIC call missing:
  - integration flow not linked from B2B rule
- API 401/403:
  - app credentials or plan subscription issue
- API 5xx/timeouts:
  - APIC invoke target not reachable

## Backup Demo Plan

If live integration fails:

1. Show `po_good.edi` and mapping table
2. Show APIC call manually with sample JSON
3. Show existing successful transaction/audit record
4. Explain where failure occurred (connectivity/auth/policy)

This preserves the business story and platform value.
