# Exchange and Email Audit
Two read-only checks.

- `Get-ForwardingAudit.ps1`: finds mail being forwarded out by a mailbox setting or inbox rule.
- `Test-MailDns.ps1`: checks SPF, DKIM and DMARC for a domain.

## How to run
```powershell
Connect-ExchangeOnline          # or open the Exchange Management Shell
.\Get-ForwardingAudit.ps1
.\Test-MailDns.ps1 -Domain example.com
```
Use only on mail systems you manage. The report holds real addresses: keep it private.

## Testing status
Checked with sample data only. Not yet tested on a real Exchange system or live domain.
