<#
.SYNOPSIS
  Read-only: lists mailboxes and inbox rules that forward mail, a common sign of account takeover.
  Needs an Exchange Online (Connect-ExchangeOnline) or Exchange Server management session.
#>
param([string]$OutFile = ".\forwarding-report.csv")
$ErrorActionPreference = 'Stop'
$found = @(foreach ($box in Get-Mailbox -ResultSize Unlimited) {
    if ($box.ForwardingSmtpAddress -or $box.ForwardingAddress) {
        [pscustomobject]@{ Mailbox = $box.PrimarySmtpAddress; Source = 'mailbox setting'
            Target = "$($box.ForwardingSmtpAddress) $($box.ForwardingAddress)".Trim() }
    }
    foreach ($rule in Get-InboxRule -Mailbox $box.DistinguishedName) {
        $target = @($rule.ForwardTo) + @($rule.ForwardAsAttachmentTo) + @($rule.RedirectTo) | Where-Object { $_ }
        if ($target) {
            [pscustomobject]@{ Mailbox = $box.PrimarySmtpAddress; Source = "inbox rule: $($rule.Name)"
                Target = $target -join '; ' }
        }
    }
})
$found | Export-Csv $OutFile -NoTypeInformation
Write-Host "$($found.Count) forwarding entries saved to $OutFile"
