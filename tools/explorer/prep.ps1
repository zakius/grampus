# Makes the folders tools/shot.sh shows, in the signed-in user's profile: sample, probe, probe2.
$names = @{
  sample = @("Report final version 2024.pdf", "my_project_notes.txt", "IMG_20240512_183045.jpg",
    "Quarterly-budget-summary-2025.xlsx", "README.md", "a.txt", "archive.tar.gz", "setup.sh",
    "very long file name that keeps going and going forever.docx", "CamelCaseDocumentName.odt",
    ("Zdj" + [char]0x0119 + "cia z wakacji.zip"))
  probe = @("a b c d e f g h i j k l m n o p q r s t u v w x y z aa bb cc dd ee ff gg hh ii jj.txt", "Short.txt",
    "longwordwithoutanyspacesatallthatgoesonandonandonforever.txt", "two words.txt",
    "dash-separated-words-in-a-long-name.txt")
  probe2 = @((1..12 | ForEach-Object { "f{0:D2}.txt" -f $_ }) + "zz a much longer name that wraps onto lines.txt")
}
foreach ($folder in $names.Keys) {
  $d = Join-Path $env:USERPROFILE $folder
  Remove-Item -Recurse -Force $d -ErrorAction SilentlyContinue
  New-Item -ItemType Directory $d | Out-Null
  foreach ($n in $names[$folder]) { New-Item -ItemType File -Path (Join-Path $d $n) | Out-Null }
}
foreach ($sub in "Documents", "Music", "Project files") { New-Item -ItemType Directory (Join-Path $env:USERPROFILE "sample\$sub") | Out-Null }
