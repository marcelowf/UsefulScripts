$rootDirectory = Split-Path -Parent $MyInvocation.MyCommand.Definition
$oldName = 'TemplateApi'
$newName = 'YourApiName'

function Rename-ItemIfMatch {
    param ([System.IO.FileSystemInfo]$item)

    if ($item.Name -like "*$oldName*") {
        $newNameOnly = $item.Name -replace $oldName, $newName
        $newPath = Join-Path $item.PSParentPath $newNameOnly
        if (Test-Path $newPath) { return }
        try { Rename-Item -Path $item.FullName -NewName $newNameOnly }
        catch { Write-Host "Error: '$($item.FullName)': $_" -ForegroundColor Red }
    }
}

function Replace-ContentIfMatch {
    param ([System.IO.FileInfo]$file)

    try {
        $content = Get-Content -Path $file.FullName -Raw -ErrorAction Stop

        if ($content -match [regex]::Escape($oldName)) {
            $newContent = $content -replace $oldName, $newName
            if ($newContent -ne $content) { Set-Content -Path $file.FullName -Value $newContent -Encoding UTF8 }
        }
    }
    catch { Write-Host "Skipped: $($file.FullName)" -ForegroundColor DarkYellow }
}

Get-ChildItem -Path $rootDirectory -Recurse -File | ForEach-Object { Rename-ItemIfMatch $_ }
Get-ChildItem -Path $rootDirectory -Recurse -Directory | Sort-Object FullName -Descending | ForEach-Object { Rename-ItemIfMatch $_ }
Get-ChildItem -Path $rootDirectory -Recurse -File | ForEach-Object { Replace-ContentIfMatch $_ }

