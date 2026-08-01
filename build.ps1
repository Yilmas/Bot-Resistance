[CmdletBinding()]
param()

$projectRoot = $PSScriptRoot
$requiredFiles = @(
    "info.json",
    "data.lua",
    "control.lua",
    "settings.lua",
    "changelog.txt",
    "README.md",
    "LICENSE"
)

$optionalFiles = @(
    "thumbnail.png"
)

$requiredDirectories = @(
    "locale",
    "prototypes",
    "scripts"
)

foreach ($relativePath in $requiredFiles) {
    $path = Join-Path $projectRoot $relativePath
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Required release file is missing: $relativePath"
    }
}

foreach ($relativePath in $requiredDirectories) {
    $path = Join-Path $projectRoot $relativePath
    if (-not (Test-Path -LiteralPath $path -PathType Container)) {
        throw "Required release directory is missing: $relativePath"
    }
}

try {
    $metadata = Get-Content -LiteralPath (Join-Path $projectRoot "info.json") -Raw |
        ConvertFrom-Json -ErrorAction Stop
}
catch {
    throw "info.json is not valid JSON: $($_.Exception.Message)"
}

if ($metadata.name -notmatch "^[a-z0-9_-]+$") {
    throw "info.json contains an invalid mod name."
}

if ($metadata.version -notmatch "^\d+\.\d+\.\d+$") {
    throw "info.json contains an invalid mod version."
}

if ($metadata.factorio_version -ne "2.1") {
    throw "info.json must target Factorio 2.1."
}

$thumbnailPath = Join-Path $projectRoot "thumbnail.png"
$thumbnailDescription = "not included"

if (Test-Path -LiteralPath $thumbnailPath -PathType Leaf) {
    $pngBytes = [System.IO.File]::ReadAllBytes($thumbnailPath)
    $pngSignature = [byte[]](137, 80, 78, 71, 13, 10, 26, 10)

    if ($pngBytes.Length -lt 24) {
        throw "thumbnail.png is not a valid PNG file."
    }

    for ($index = 0; $index -lt $pngSignature.Length; $index++) {
        if ($pngBytes[$index] -ne $pngSignature[$index]) {
            throw "thumbnail.png is not a valid PNG file."
        }
    }

    $thumbnailWidth = [System.Net.IPAddress]::NetworkToHostOrder(
        [BitConverter]::ToInt32($pngBytes, 16)
    )
    $thumbnailHeight = [System.Net.IPAddress]::NetworkToHostOrder(
        [BitConverter]::ToInt32($pngBytes, 20)
    )

    if ($thumbnailWidth -ne $thumbnailHeight -or $thumbnailWidth -lt 144) {
        throw "thumbnail.png must be square and at least 144 x 144 pixels."
    }

    $thumbnailDescription = "$thumbnailWidth x $thumbnailHeight"
}

$buildRoot = [System.IO.Path]::GetFullPath((Join-Path $projectRoot ".build"))
$packageName = "$($metadata.name)_$($metadata.version)"
$packageRoot = [System.IO.Path]::GetFullPath((Join-Path $buildRoot $packageName))
$zipPath = [System.IO.Path]::GetFullPath(
    (Join-Path $buildRoot "$packageName.zip")
)

if (-not $packageRoot.StartsWith(
    $buildRoot + [System.IO.Path]::DirectorySeparatorChar,
    [System.StringComparison]::OrdinalIgnoreCase
)) {
    throw "Refusing to build outside the .build directory."
}

if (Test-Path -LiteralPath $packageRoot) {
    Remove-Item -LiteralPath $packageRoot -Recurse -Force
}

if (Test-Path -LiteralPath $zipPath) {
    Remove-Item -LiteralPath $zipPath -Force
}

New-Item -ItemType Directory -Path $packageRoot -Force | Out-Null

$files = @($requiredFiles)

foreach ($optionalFile in $optionalFiles) {
    $optionalPath = Join-Path $projectRoot $optionalFile
    if (Test-Path -LiteralPath $optionalPath -PathType Leaf) {
        $files += $optionalFile
    }
}

$directories = @(
    "locale",
    "prototypes",
    "scripts",
    "migrations",
    "graphics"
)

foreach ($file in $files) {
    $source = Join-Path $projectRoot $file
    if (Test-Path -LiteralPath $source) {
        Copy-Item -LiteralPath $source -Destination $packageRoot
    }
}

foreach ($directory in $directories) {
    $source = Join-Path $projectRoot $directory
    if (Test-Path -LiteralPath $source) {
        Copy-Item -LiteralPath $source -Destination $packageRoot -Recurse
    }
}

$packagedFiles = Get-ChildItem -LiteralPath $packageRoot -File -Recurse
$forbiddenNames = @(
    ".gitignore",
    "build.ps1",
    "MOD_PLAN.md"
)

foreach ($file in $packagedFiles) {
    if ($file.Name -in $forbiddenNames) {
        throw "Development file was included in the package: $($file.Name)"
    }
}

foreach ($relativePath in $requiredFiles) {
    $path = Join-Path $packageRoot $relativePath
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Package review failed; missing file: $relativePath"
    }
}

Compress-Archive -LiteralPath $packageRoot -DestinationPath $zipPath

Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::OpenRead($zipPath)

try {
    $archivedFiles = @(
        $archive.Entries |
            Where-Object { -not $_.FullName.EndsWith("/") }
    )

    if ($archivedFiles.Count -ne $packagedFiles.Count) {
        throw "ZIP review failed; file count does not match the package folder."
    }

    $expectedPrefix = "$packageName/"
    foreach ($entry in $archivedFiles) {
        if (-not $entry.FullName.StartsWith(
            $expectedPrefix,
            [System.StringComparison]::Ordinal
        )) {
            throw "ZIP review failed; entry is outside $packageName."
        }
    }
}
finally {
    $archive.Dispose()
}

Write-Host "Package review passed:"
Write-Host "  Name: $packageName"
Write-Host "  Factorio: $($metadata.factorio_version)"
Write-Host "  Thumbnail: $thumbnailDescription"
Write-Host "  Files: $($packagedFiles.Count)"
Write-Host "  Folder: $packageRoot"
Write-Host "  ZIP: $zipPath"
