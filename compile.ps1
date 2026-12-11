<#
.SYNOPSIS
	Builds a single Lua executable by amalgamating source files.
.DESCRIPTION
	Scans the directory recursively for .lua files, applies priority sorting
	(Managers (EventManager first) -> Core/Config -> Other Configs -> Commands -> Modules/Other),
	and combines them into one output file inside the hidden '.build' folder.
.PARAMETER OutputFile
	The name of the final combined lua file inside '.build'. Defaults to 'LobbyPlus.lua'.
.PARAMETER Version
	Version stamped into global.version in the build, e.g. 1.0.0. Empty keeps the one in Core\config.lua.
.PARAMETER DeployDir
	Folder the build is copied to after a successful build (Zeepkist BepInEx plugins). Empty skips the copy.
#>

param(
	[string]$OutputFile = "LobbyPlus.lua",
	[string]$Version = "",
	[string]$DeployDir = "G:\SteamLibrary\steamapps\common\Zeepkist\BepInEx\plugins",
	[switch]$NoExitPause = $false
)

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   Lua Project Builder" -ForegroundColor Cyan
Write-Host "   Starting at: $PWD" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan

# --- OUTPUT PATH SETUP ---
$BuildDir = Join-Path $PWD ".build"
if (-not (Test-Path $BuildDir)) {
	New-Item -ItemType Directory -Path $BuildDir | Out-Null
}
$TargetOutputPath = Join-Path $BuildDir $OutputFile
$RootPath = $PWD.Path

# --- HELPER FUNCTIONS ---

function DebugLog {
	param(
		[Parameter(Mandatory = $true)][string]$Message,
		[switch]$Red,
		[switch]$NoNewline
	)
	$color = if ($Red) { "Red" } else { "DarkGray" }
	$prefix = if ($Red) { "[ERR] " } else { "[INFO] " }
	if ($NoNewline) {
		Write-Host "$prefix$Message" -ForegroundColor $color -NoNewline
	} else {
		Write-Host "$prefix$Message" -ForegroundColor $color
	}
}

# Returns $true if any path segment starts with a dot (hidden folder), e.g. .git, .idea, .build
function Test-HasHiddenSegment {
	param([string]$FullPath)
	foreach ($segment in ($FullPath -split '\\')) {
		if ($segment -match '^\.') { return $true }
	}
	return $false
}

# Builds a friendly label using the immediate two folder levels relative to project root,
# e.g. "Core/EventManager", "Commands/Admin", "Modules" (if only one level deep), or "Root".
function Get-FriendlyPath {
	param(
		[Parameter(Mandatory = $true)][string]$FullName,
		[Parameter(Mandatory = $true)][string]$RootPath
	)

	$full = $FullName
	$root = $RootPath.TrimEnd('\')

	if ($full.ToLower().StartsWith($root.ToLower())) {
		$relative = $full.Substring($root.Length).TrimStart('\')
	} else {
		$relative = $full
	}

	$parts = $relative -split '\\'
	# Drop the filename itself; keep only folder segments.
	$folderParts = $parts[0..($parts.Length - 2)]

	if ($folderParts.Length -eq 0) {
		return "Root"
	} elseif ($folderParts.Length -eq 1) {
		return $folderParts[0]
	} else {
		return "$($folderParts[0])/$($folderParts[1])"
	}
}

function AddSource {
	param(
		[Parameter(Mandatory = $true)]$File,
		[Parameter(Mandatory = $true)][string]$Label
	)
	try {
		if (-not (Test-Path $File.FullName)) {
			Write-Host "   [WARN] File not found: $($File.Name)" -ForegroundColor Yellow
			return
		}
		$relativeFolder = Get-FriendlyPath -FullName $File.FullName -RootPath $RootPath

        $filePath = $File.FullName          # Get full path to access properties
        $fileObj  = Get-Item -Path $filePath # Creates an object containing file metadata (modified date)
        
        # Format the modified time as a string (e.g., "2023-10-27 14:30")
        $modTime = $fileObj.LastWriteTime.ToString('yyyy-MM-dd HH:mm')
        
        $content = [string]::Join("`n", @(
            "-- [$modTime] : $($relativeFolder)/$($File.Name)"
            (Get-Content -Path $File.FullName -Raw -Encoding UTF8)
        )) + "`n"

		$script:ContentBuilder.Add($content)
		Write-Host "   > $Label : $($File.Name)" -ForegroundColor Gray
	} catch {
		Write-Host "   [ERROR] Failed to load: $($File.Name) - $($_.Exception.Message)" -ForegroundColor Red
	}
}

# --- GATHER ALL LUA FILES ONCE, FILTER HIDDEN FOLDERS ---
Write-Host "[1/6] Scanning project for .lua files..." -ForegroundColor Magenta

$AllLuaFiles = Get-ChildItem -Path . -Recurse -Filter "*.lua" -File |
	Where-Object {
		$relative = $_.FullName.Substring($RootPath.Length).TrimStart('\')

		# Skip files sitting directly in the project root (no subfolder).
		if ($relative -notmatch '\\') {
			DebugLog "Skipping root-level file: $relative"
			return $false
		}

		$isHidden = Test-HasHiddenSegment -FullPath $relative
		if ($isHidden) {
			DebugLog "Skipping hidden-path file: $relative"
		}
		return -not $isHidden
	}

DebugLog "Total .lua files found (after hidden-folder filtering): $($AllLuaFiles.Count)"

# --- 1. MANAGERS: *_manager.lua inside a "Core" folder (event_manager.lua first), absolute highest priority ---
Write-Host "[2/6] Searching for Managers..." -ForegroundColor Magenta
$EventManagerFile = $AllLuaFiles | Where-Object {
	$_.Name -ilike "*_manager.lua" -and ($_.FullName.ToLower() -match '\\core\\')
} | Sort-Object @{ Expression = { $_.Name -ine "event_manager.lua" } }, FullName

# --- 2. CORE CONFIG: Core\config.lua specifically (highest config priority) ---
Write-Host "[3/6] Searching for Core Config..." -ForegroundColor Green
$coreConfigFiles = $AllLuaFiles | Where-Object {
	$_.Name -ieq "config.lua" -and ($_.FullName.ToLower() -match '\\core\\')
}

# --- 3. OTHER CONFIGS: any other config.lua (module-level configs etc.) ---
Write-Host "[4/6] Searching for Other Configs..." -ForegroundColor Green
$coreConfigNames = $coreConfigFiles | ForEach-Object { $_.FullName }
$otherConfigFiles = $AllLuaFiles | Where-Object {
	$_.Name -ieq "config.lua" -and ($coreConfigNames -notcontains $_.FullName)
}

# --- 4. COMMANDS: any file under a "Commands" folder ---
Write-Host "[5/6] Searching for Command Files..." -ForegroundColor Green
$commandFiles = $AllLuaFiles | Where-Object {
	$isEventMgr = $EventManagerFile -contains $_
	$isConfig   = $_.Name -ieq "config.lua"
	($_.FullName.ToLower() -match '\\commands\\') -and -not $isEventMgr -and -not $isConfig
}

# --- 5. EVERYTHING ELSE: Modules and any other remaining files ---
Write-Host "[6/6] Searching for Other/Module Files..." -ForegroundColor Green
$handledPaths = @()
$handledPaths += $EventManagerFile | ForEach-Object { $_.FullName }
$handledPaths += $coreConfigFiles | ForEach-Object { $_.FullName }
$handledPaths += $otherConfigFiles | ForEach-Object { $_.FullName }
$handledPaths += $commandFiles | ForEach-Object { $_.FullName }

$OtherFiles = $AllLuaFiles | Where-Object { $handledPaths -notcontains $_.FullName }

# --- COMBINE LOGIC ---
$script:ContentBuilder = [System.Collections.Generic.List[string]]::new()

Write-Host ""
Write-Host "=== SUMMARY ===" -ForegroundColor Yellow
Write-Host "Managers Found: $($EventManagerFile.Count)" -ForegroundColor Yellow
Write-Host "Core Config Found: $($coreConfigFiles.Count)" -ForegroundColor Yellow
Write-Host "Other Configs Found: $($otherConfigFiles.Count)" -ForegroundColor Yellow
Write-Host "Command Files Found: $($commandFiles.Count)" -ForegroundColor Yellow
Write-Host "Other/Module Files Found: $($OtherFiles.Count)" -ForegroundColor Yellow
Write-Host ""

# --- ORDER OF OPERATIONS ---

# Step A: Managers (Absolute Highest Priority)
if ($EventManagerFile.Count -gt 0) {
	Write-Host "[1/5] Loading Managers..." -ForegroundColor Magenta
	foreach ($e in $EventManagerFile) {
		AddSource $e (Get-FriendlyPath -FullName $e.FullName -RootPath $RootPath)
	}
}

# Step B: Core Config (Core\config.lua first, absolute priority among configs)
if ($coreConfigFiles.Count -gt 0) {
	Write-Host "[2/5] Loading Core Config..." -ForegroundColor Green
	foreach ($c in $coreConfigFiles | Sort-Object FullName) {
		AddSource $c (Get-FriendlyPath -FullName $c.FullName -RootPath $RootPath)
	}
}

# Step C: Other Configs (every other config.lua found anywhere)
if ($otherConfigFiles.Count -gt 0) {
	Write-Host "[3/5] Loading Other Configs..." -ForegroundColor Green
	foreach ($c in $otherConfigFiles | Sort-Object FullName) {
		AddSource $c (Get-FriendlyPath -FullName $c.FullName -RootPath $RootPath)
	}
}

# Step D: Commands
if ($commandFiles.Count -gt 0) {
	Write-Host "[4/5] Loading Commands..." -ForegroundColor Green
	foreach ($f in $commandFiles | Sort-Object FullName) {
		AddSource $f (Get-FriendlyPath -FullName $f.FullName -RootPath $RootPath)
	}
}

# Step E: Everything else (Modules / Other)
if ($OtherFiles.Count -gt 0) {
	Write-Host "[5/5] Loading Modules/Other..." -ForegroundColor Green
	# Core loads before Modules/other folders; within Core and within each module,
	# functions load before events (organizational only, nothing runs at load time)
	$sortedOther = $OtherFiles | Sort-Object `
		@{ Expression = { $_.FullName.ToLower() -notmatch '\\core\\' } },
		@{ Expression = {
			# Group by module folder (e.g. Modules\Tips); Core is a single group
			$rel = $_.FullName.Substring($RootPath.Length).TrimStart('\')
			if ($rel -match '^core\\') { '' } else { ($rel -split '\\')[0..1] -join '\' }
		} },
		@{ Expression = {
			$p = $_.FullName.ToLower()
			if ($p -match '\\functions(\\|\.lua$)') { 0 } elseif ($p -match '\\events(\\|\.lua$)') { 1 } else { 2 }
		} },
		FullName
	foreach ($f in $sortedOther) {
		AddSource $f (Get-FriendlyPath -FullName $f.FullName -RootPath $RootPath)
	}
}

# --- FINALIZE ---

if ($ContentBuilder.Count -eq 0) {
	Write-Host "No Lua files found to build." -ForegroundColor Red
	if (-not $NoExitPause) {
        Read-Host "Press Enter to exit"
    }
} else {
	Write-Host ""
	if ($Version -ne "") {
		# Replaces version = "..." in the global table of Core\config.lua
		$stamped = $false
		for ($i = 0; $i -lt $ContentBuilder.Count; $i++) {
			$versionRegex = [regex]'(?m)^(\s*)version = "[^"]*",'
			if ($versionRegex.IsMatch($ContentBuilder[$i])) {
				$ContentBuilder[$i] = $versionRegex.Replace($ContentBuilder[$i], "`${1}version = `"$Version`",", 1)
				$stamped = $true
				break
			}
		}
		if (-not $stamped) { throw "Version line not found in the build" }
		Write-Host "Version: $Version" -ForegroundColor Cyan
	}
	Write-Host "Writing output to: $TargetOutputPath" -ForegroundColor Cyan
	# UTF-8 without BOM; Set-Content on Windows PowerShell 5.1 writes ANSI and mangles non-ASCII text
	[System.IO.File]::WriteAllText($TargetOutputPath, [string]::Join("`n", $ContentBuilder), (New-Object System.Text.UTF8Encoding $false))

	# --- SYNTAX CHECK (optional) ---
	# Parses the output with Lua 5.2 (matches MoonSharp) without running it; game APIs are not needed.
	# Looks for .tools\lua52\luac52.exe, then luac52/luac on PATH. Skipped if none are found.
	$Luac = $null
	$LocalLuac = Join-Path $RootPath ".tools\lua52\luac52.exe"
	if (Test-Path $LocalLuac) {
		$Luac = $LocalLuac
	} else {
		foreach ($name in @("luac52", "luac")) {
			$cmd = Get-Command $name -ErrorAction SilentlyContinue
			if ($cmd) { $Luac = $cmd.Source; break }
		}
	}

	if ($Luac) {
		Write-Host "Syntax check: $Luac" -ForegroundColor Cyan
		# luac reports errors on stderr; with "Stop", Windows PowerShell 5.1 would treat that as a fatal error
		$prevErrorAction = $ErrorActionPreference
		$ErrorActionPreference = "Continue"
		$luacOutput = & $Luac -p $TargetOutputPath 2>&1 | ForEach-Object { "$_" }
		$luacExitCode = $LASTEXITCODE
		$ErrorActionPreference = $prevErrorAction
		if ($luacExitCode -ne 0) {
			Write-Host "========================================" -ForegroundColor Red
			Write-Host "   SYNTAX ERROR" -ForegroundColor Red
			foreach ($line in $luacOutput) {
				Write-Host "   $line" -ForegroundColor Red
				# Map the combined file's line number back to the source file using the "-- [time] : path" headers
				if ($line -match ':(\d+):') {
					$errLine = [int]$Matches[1]
					$outLines = [System.IO.File]::ReadAllLines($TargetOutputPath)
					for ($i = [Math]::Min($errLine, $outLines.Length) - 1; $i -ge 0; $i--) {
						if ($outLines[$i] -match '^-- \[[^\]]*\] : (.+)$') {
							Write-Host "   -> $($Matches[1]) line $($errLine - ($i + 1))" -ForegroundColor Yellow
							break
						}
					}
				}
			}
			Write-Host "========================================" -ForegroundColor Red
			if (-not $NoExitPause) {
				Read-Host "Press Enter to exit"
			}
			exit 1
		}
		Write-Host "Syntax check passed." -ForegroundColor Green
	} else {
		Write-Host "Syntax check skipped (luac not found; see .tools\lua52\luac52.exe)" -ForegroundColor DarkGray
	}

	# --- DEPLOY: copy the build into the game's plugins folder ---
	if ($DeployDir -ne "") {
		if (Test-Path $DeployDir) {
			Copy-Item -Path $TargetOutputPath -Destination (Join-Path $DeployDir $OutputFile) -Force
			Write-Host "Copied to: $(Join-Path $DeployDir $OutputFile)" -ForegroundColor Green
		} else {
			Write-Host "Deploy skipped, folder not found: $DeployDir" -ForegroundColor Yellow
		}
	}

	Write-Host "========================================" -ForegroundColor Cyan
	Write-Host "   BUILD SUCCESSFUL!" -ForegroundColor Green
	Write-Host "   Output: .build\$OutputFile" -ForegroundColor Yellow
	Write-Host "========================================" -ForegroundColor Cyan

    if (-not $NoExitPause) {
        Read-Host "Press Enter to exit"
    }

}