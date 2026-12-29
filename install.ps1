# Installs Ichor on Windows, or updates it:
#
#   irm https://raw.githubusercontent.com/erdinhrmwn/ichor/main/install.ps1 | iex
#
# $env:ICHOR_BIN   the folder to install to, instead of %LOCALAPPDATA%\Programs\Ichor
# $env:ICHOR_FROM  a folder to take the files from, instead of the latest release

# All of it is a function, so that a download that breaks off runs nothing, and nothing is left behind.
function Install-Ichor {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'Continue'
    $release = 'https://github.com/erdinhrmwn/ichor/releases/latest/download'
    $name = 'ichor-windows-x86_64.zip'

    if (-not [Environment]::Is64BitOperatingSystem) { throw 'Ichor needs a 64-bit Windows' }
    [Net.ServicePointManager]::SecurityProtocol =
        [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    $bin = if ($env:ICHOR_BIN) { $env:ICHOR_BIN } else { Join-Path $env:LOCALAPPDATA 'Programs\Ichor' }
    $target = Join-Path $bin 'ichor.exe'
    $work = Join-Path ([IO.Path]::GetTempPath()) ([Guid]::NewGuid())
    New-Item -ItemType Directory -Path $work | Out-Null
    try {
        Write-Host 'Downloading Ichor...'
        foreach ($file in 'SHA256SUMS', $name) {
            $to = Join-Path $work $file
            if ($env:ICHOR_FROM) {
                Copy-Item (Join-Path $env:ICHOR_FROM $file) $to
            } else {
                Invoke-WebRequest -UseBasicParsing "$release/$file" -OutFile $to
            }
        }

        $line = Get-Content (Join-Path $work 'SHA256SUMS') | Where-Object { $_ -match "\s\*?$([regex]::Escape($name))$" }
        $digest = (Get-FileHash -Algorithm SHA256 (Join-Path $work $name)).Hash
        if (-not $line -or ($line -split '\s')[0] -ne $digest) {
            throw 'the download is damaged, and nothing was installed'
        }
        Expand-Archive (Join-Path $work $name) (Join-Path $work 'files')
        $new = Join-Path $work 'files\ichor.exe'
        $version = & $new --version
        if ($LASTEXITCODE -ne 0) { throw 'the program does not start, and nothing was installed' }

        New-Item -ItemType Directory -Force -Path $bin | Out-Null
        # A program that runs cannot be replaced on Windows, but it can be moved aside.
        $old = "$target.old"
        if (Test-Path $old) { Remove-Item $old -ErrorAction SilentlyContinue }
        if (Test-Path $target) { Move-Item -Force $target $old }
        Copy-Item $new $target
        Remove-Item $old -ErrorAction SilentlyContinue
        Write-Host "Installed $version to $target"
    } finally {
        Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
    }

    $path = [Environment]::GetEnvironmentVariable('Path', 'User')
    if (($path -split ';') -notcontains $bin) {
        [Environment]::SetEnvironmentVariable('Path', "$bin;$path", 'User')
        Write-Host 'Added that folder to your PATH. Open a new terminal, so that it is known there.'
    }
    Write-Host ''
    Write-Host 'Start it in the folder of a project: ichor'
    Write-Host 'The first time, it asks for the address of your server and your key.'
}

Install-Ichor
