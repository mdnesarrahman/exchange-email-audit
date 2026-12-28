<#
.SYNOPSIS
  Checks a domain's SPF, DKIM and DMARC records. Uses public DNS only (Windows).
.EXAMPLE
  .\Test-MailDns.ps1 -Domain example.com -Selector selector1,selector2
#>
param(
    [Parameter(Mandatory)][string]$Domain,
    [string[]]$Selector = @('selector1', 'selector2', 'google')
)
function Get-Txt($name) {
    Resolve-DnsName -Name $name -Type TXT -ErrorAction SilentlyContinue |
        Where-Object { $_.Strings } | ForEach-Object { $_.Strings -join '' }
}
$spf = @(Get-Txt $Domain | Where-Object { $_ -like 'v=spf1*' })
if ($spf.Count -ne 1) { "SPF: FAIL ($($spf.Count) records, there should be exactly 1)" }
elseif ($spf[0] -match '-all$') { "SPF: PASS $($spf[0])" }
else { "SPF: WARN not ending in -all: $($spf[0])" }

$dmarc = @(Get-Txt "_dmarc.$Domain" | Where-Object { $_ -like 'v=DMARC1*' })
if ($dmarc.Count -ne 1) { "DMARC: FAIL (no single record)" }
elseif ($dmarc[0] -match ';\s*p=(quarantine|reject)') { "DMARC: PASS $($dmarc[0])" }
else { "DMARC: WARN monitoring only: $($dmarc[0])" }

$keys = @($Selector | Where-Object { Get-Txt "$_._domainkey.$Domain" })
if ($keys) { "DKIM: PASS selector(s) found: $($keys -join ', ')" }
else { "DKIM: WARN none of the tried selectors answered; ask your mail provider for the selector name" }
