# Reads the citation figures from Google Scholar, writes them into
# _pages\publications.html, and rebuilds the site. It does not publish.
#   powershell -ExecutionPolicy Bypass -File update-citations.ps1
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$url  = 'https://scholar.google.com/citations?user=ciKFEUcAAAAJ&hl=en'
$file = "$PSScriptRoot\_pages\publications.html"
$utf8 = New-Object System.Text.UTF8Encoding($false)

try { $page = (Invoke-WebRequest -Uri $url -UseBasicParsing -UserAgent 'Mozilla/5.0' -TimeoutSec 30).Content }
catch { Write-Output "Google Scholar could not be read, so nothing was changed. Try again later. ($($_.Exception.Message))"; exit 1 }

# The table holds: citations, h-index, i10-index, each as (all, last five years).
$n = [regex]::Matches($page, 'gsc_rsb_std">(\d+)<')
if ($n.Count -ne 6) { Write-Output 'Google Scholar did not show the expected figures, so nothing was changed.'; exit 1 }
$new = [ordered]@{
  'cite-total' = $n[0].Groups[1].Value
  'cite-h'     = $n[2].Groups[1].Value
  'cite-i10'   = $n[4].Groups[1].Value
  'cite-date'  = (Get-Date).ToString('d MMMM yyyy', [Globalization.CultureInfo]::InvariantCulture)
}
$html = [IO.File]::ReadAllText($file, $utf8)
foreach ($id in $new.Keys) {
  $find = "(?<=id=`"$id`">)[^<]*"
  if ([regex]::Matches($html, $find).Count -ne 1) { Write-Output "Could not find $id in publications.html, so nothing was changed."; exit 1 }
  $html = [regex]::Replace($html, $find, [string]$new[$id])
}
[IO.File]::WriteAllText($file, $html, $utf8)
Write-Output "Citations $($new['cite-total']), h-index $($new['cite-h']), i10-index $($new['cite-i10']), as of $($new['cite-date'])"
& "$PSScriptRoot\build.ps1"
