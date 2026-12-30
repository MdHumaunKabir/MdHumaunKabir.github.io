# Wraps each file in _pages\ with the shared header and footer, and writes the
# finished page to this folder. Run after editing anything in _pages\:
#   powershell -ExecutionPolicy Bypass -File build.ps1
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)

# Name of the lab, used on every page. Change it here and run this script again.
$lab = 'Bioinformatics and Data Science Lab'

$pages = @(
  @{ file='index.html';        nav='Home';         title="$lab | JSTU";          desc="$lab at Jamalpur Science & Technology University, Bangladesh: machine learning for biomedical research, disease diagnosis, drug screening, and natural language processing." }
  @{ file='research.html';     nav='Research';     title="Research | $lab";      desc="Research themes and funded projects of $lab." }
  @{ file='publications.html'; nav='Publications'; title="Publications | $lab";  desc="Journal articles, conference papers and technical reports from $lab." }
  @{ file='people.html';       nav='People';       title="People | $lab";        desc="Members of $lab." }
  @{ file='activities.html';   nav='Activities';   title="Activities | $lab";    desc="Talks, research visits and awards." }
  @{ file='contact.html';      nav='Contact';      title="Contact | $lab";       desc="How to contact $lab." }
)
foreach ($p in $pages) {
  $nav = ($pages | ForEach-Object {
    $cur = if ($_.file -eq $p.file) { ' aria-current="page"' } else { '' }
    "      <a href=`"$($_.file)`"$cur>$($_.nav)</a>"
  }) -join "`n"
  $html = [IO.File]::ReadAllText("$root\_pages\_layout.html", $utf8)
  $body = [IO.File]::ReadAllText("$root\_pages\$($p.file)", $utf8)
  $html = $html.Replace('{{title}}', $p.title).Replace('{{desc}}', $p.desc.Replace('&', '&amp;')).Replace('{{nav}}', $nav).Replace('{{body}}', $body).Replace('{{lab}}', $lab)
  [IO.File]::WriteAllText("$root\$($p.file)", $html, $utf8)
  Write-Output "built $($p.file)"
}
