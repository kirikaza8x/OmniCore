# ==============================================================================
# OmniCore Docker Stack Menu  (PowerShell 7+)
#
# A friendly front end for `docker compose`: pick what to run instead of typing
# `docker compose up -d` (which starts every default service). Every action prints
# the exact docker command it runs, so you learn the commands as you go; for
# anything not in the menu, type the command yourself in infra/docker.
#
#   pwsh infra/docker/scripts/stack.ps1                      # interactive menu
#   pwsh infra/docker/scripts/stack.ps1 -Action up -Preset backend -With observability,azure
#   pwsh infra/docker/scripts/stack.ps1 -Action up -Service postgres,redis -DryRun   # only print the command
#
# Nothing is started unless you choose it. Cloud emulators (azure, aws) run only
# when asked for, one cloud at a time. See ../README.md and ../CLOUD-SIM.md.
# ==============================================================================
#Requires -Version 7.0
[CmdletBinding()]
param(
    [ValidateSet('menu', 'up', 'stop', 'down', 'restart', 'status', 'logs', 'build', 'ports', 'wipe', 'cloud')]
    [string]$Action = 'menu',
    [string]$Preset,            # infra | backend | full
    [string[]]$Service,         # explicit services (added to the preset)
    [string[]]$With,            # extras: observability, kafka-ui, azure, aws, aws-localstack
    [string]$Cloud,             # for -Action cloud: azure | aws | aws-localstack | none
    [switch]$Build,             # up: rebuild images first
    [switch]$Follow,            # logs: follow (Ctrl+C then ends the script)
    [switch]$Yes,               # do not ask for confirmation, copy .env.example if .env is missing
    [switch]$DryRun             # print the docker commands, run nothing that changes state
)

$ErrorActionPreference = 'Stop'
$DockerDir = Split-Path -Parent $PSScriptRoot
Set-Location $DockerDir

# ------------------------------------------------------------------ presets ---
# Services only: profiles are worked out from the compose files (see Get-Profiles).
$Presets = [ordered]@{
    infra   = @{ Label = 'Infrastructure only (postgres, redis, rabbitmq, minio, mailpit): run the APIs from your IDE'
                 Services = @('postgres', 'redis', 'rabbitmq', 'minio', 'mailpit') }
    backend = @{ Label = 'Backend: infrastructure + auth/user/notification APIs + gateway (compose also starts kafka for the APIs)'
                 Services = @('postgres', 'redis', 'rabbitmq', 'minio', 'mailpit', 'kafka', 'auth-api', 'user-api', 'notification-api', 'gateway') }
    full    = @{ Label = 'Full: backend + Next.js web client'
                 Services = @('postgres', 'redis', 'rabbitmq', 'minio', 'mailpit', 'kafka', 'auth-api', 'user-api', 'notification-api', 'gateway', 'web') }
}
$Extras = [ordered]@{
    'observability' = @{ Label = 'Seq + Prometheus + Grafana';                  Services = @('seq', 'prometheus', 'grafana') }
    'kafka-ui'      = @{ Label = 'Kafka UI';                                    Services = @('kafka-ui') }
    'azure'         = @{ Label = 'Azure emulator (Azurite), stops AWS ones';    Services = @('azure-emulator') }
    'azure-cosmos'  = @{ Label = 'Azure Cosmos DB emulator (vNext, NoSQL API, HTTPS)'; Services = @('azure-cosmos-emulator') }
    'azure-servicebus' = @{ Label = 'Azure Service Bus emulator (needs EULA + SQL password in .env, ~2 GB RAM)'; Services = @('azure-servicebus-emulator') }
    'aws'           = @{ Label = 'AWS emulator (official, built locally), stops Azure/LocalStack'; Services = @('aws-emulator') }
    'aws-localstack' = @{ Label = 'AWS emulator (LocalStack, needs LOCALSTACK_AUTH_TOKEN)'; Services = @('aws-emulator-localstack') }
}
$AzureSvc = @('azure-emulator', 'azure-cosmos-emulator', 'azure-servicebus-emulator', 'azure-servicebus-sql')
$AwsSvc   = @('aws-emulator', 'aws-emulator-localstack')
$Hints = @{
    gateway = 'API gateway (Swagger at /swagger)'; mailpit = 'mail inbox UI on 8025'; rabbitmq = 'management UI on 15672'
    minio = 'console on 9001'; 'kafka-ui' = 'Kafka UI'; seq = 'logs'; grafana = 'dashboards'; prometheus = 'metrics'
    web = 'web client'; 'azure-emulator' = 'Blob 10000, Queue 10001, Table 10002'; 'azure-servicebus-emulator' = 'AMQP 5673, mgmt 5300'; 'azure-cosmos-emulator' = 'HTTPS 8081, Data Explorer 1234'; 'aws-emulator' = 'HTTPS 9297 (own CA, see aws/share)'
}

# ---------------------------------------------------------------- docker I/O ---
$EnvFile = if (Test-Path '.env') { '.env' } else { '.env.example' }

function Get-ComposeArgs([string[]]$Profiles = @()) {
    $a = @('compose', '--env-file', $EnvFile)
    foreach ($p in ($Profiles | Sort-Object -Unique)) { $a += @('--profile', $p) }
    return , $a
}

# Runs a changing command, printing it first. Honors -DryRun.
function Invoke-Compose([string[]]$Profiles, [string[]]$ComposeArgs) {
    $full = (Get-ComposeArgs $Profiles) + $ComposeArgs
    Write-Host ("  > docker " + ($full -join ' ')) -ForegroundColor DarkGray
    if ($DryRun) { Write-Host '  (dry run: not executed)' -ForegroundColor Yellow; return }
    & docker @full | Out-Host
    if ($LASTEXITCODE -ne 0) { Write-Host "  docker exited with code $LASTEXITCODE" -ForegroundColor Red }
}

# Read-only helper (config, ps): always runs, output returned.
function Get-ComposeOutput([string[]]$Profiles, [string[]]$ComposeArgs) {
    $full = (Get-ComposeArgs $Profiles) + $ComposeArgs
    $out = & docker @full 2>&1
    if ($LASTEXITCODE -ne 0) { throw "docker compose failed: $($out -join "`n")" }
    return $out
}

function Test-Docker {
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { throw 'docker is not installed or not on PATH.' }
    if ($DryRun) { return }
    & docker info *> $null
    if ($LASTEXITCODE -ne 0) { throw 'Docker is not running. Start Docker Desktop (or the docker service) and try again.' }
}

function Initialize-Env {
    if (Test-Path '.env') { return }
    Write-Host '  No .env file yet (settings come from it).' -ForegroundColor Yellow
    if ($DryRun) { Write-Host '  (dry run: would copy .env.example to .env)' -ForegroundColor Yellow; return }
    if ($Yes -or (Confirm-Step 'Copy .env.example to .env now?')) {
        Copy-Item '.env.example' '.env'
        $script:EnvFile = '.env'
        Write-Host '  Created .env from .env.example (placeholders are CHANGE_ME: fine for local dev).' -ForegroundColor Green
    }
    else { throw 'Cannot continue without .env (cp .env.example .env).' }
}

# ------------------------------------------------------------------ catalog ---
$Catalog = @{}
function Initialize-Catalog {
    $profiles = @(Get-ComposeOutput @() @('config', '--profiles') | Where-Object { $_ })
    $json = (Get-ComposeOutput $profiles @('config', '--format', 'json')) -join "`n"
    $cfg = $json | ConvertFrom-Json
    foreach ($p in $cfg.services.PSObject.Properties) {
        $s = $p.Value
        $Catalog[$p.Name] = [pscustomobject]@{
            Name      = $p.Name
            Profiles  = @($s.profiles | Where-Object { $_ })
            DependsOn = @(if ($s.depends_on) { $s.depends_on.PSObject.Properties.Name })
            Ports     = @($s.ports | Where-Object { $_.published } | ForEach-Object { $_.published })
        }
    }
    $script:AllProfiles = $profiles
}

# The services plus everything they depend on (compose starts those too).
function Resolve-Closure([string[]]$Names) {
    $seen = [ordered]@{}
    $queue = [System.Collections.Queue]::new()
    foreach ($n in $Names) { $queue.Enqueue($n) }
    while ($queue.Count) {
        $n = $queue.Dequeue()
        if ($seen.Contains($n) -or -not $Catalog.ContainsKey($n)) { continue }
        $seen[$n] = $true
        foreach ($d in $Catalog[$n].DependsOn) { $queue.Enqueue($d) }
    }
    return @($seen.Keys)
}
# Fewest profiles that make all these services (and their dependencies) exist: one per service that needs one.
function Get-Profiles([string[]]$Names) {
    $chosen = @()
    foreach ($n in (Resolve-Closure $Names)) {
        $p = $Catalog[$n].Profiles
        if ($p.Count -and -not @($p | Where-Object { $_ -in $chosen }).Count) { $chosen += $p[0] }
    }
    return $chosen
}
# Empty list = everything, so every profile is enabled.
function Get-TargetProfiles([string[]]$Names) {
    if ($Names.Count) { return Get-Profiles $Names }
    return $script:AllProfiles
}

# ------------------------------------------------------------------ prompts ---
function Read-Line([string]$Prompt) { $v = Read-Host $Prompt; if ($null -eq $v) { '' } else { $v.Trim() } }

function Confirm-Step([string]$Question) {
    if ($Yes -or $DryRun) { return $true }
    return ((Read-Line "$Question [Y/n]") -notmatch '^(n|no)$')
}

# Single choice from [ordered]@{ key = label }; returns the key, or $null for 0/empty.
function Select-One([string]$Title, $Options, [string]$BackLabel = 'Back') {
    Write-Host ''; Write-Host $Title -ForegroundColor White
    $keys = @($Options.Keys); $i = 1
    foreach ($k in $keys) { Write-Host ("  {0,2}) {1}" -f $i, $Options[$k]); $i++ }
    Write-Host "   0) $BackLabel" -ForegroundColor DarkGray
    while ($true) {
        $r = Read-Line 'Choose'
        if ($r -eq '' -or $r -eq '0') { return $null }
        if ($r -match '^\d+$' -and [int]$r -ge 1 -and [int]$r -le $keys.Count) { return $keys[[int]$r - 1] }
        Write-Host '  Not a valid number.' -ForegroundColor Yellow
    }
}

# Several choices ("1,3" or "2-4"); Enter = none.
function Select-Many([string]$Title, $Options) {
    Write-Host ''; Write-Host $Title -ForegroundColor White
    $keys = @($Options.Keys); $i = 1
    foreach ($k in $keys) { Write-Host ("  {0,2}) {1}" -f $i, $Options[$k]); $i++ }
    while ($true) {
        $r = Read-Line 'Numbers separated by commas (Enter = none)'
        if ($r -eq '') { return @() }
        $picked = @(); $ok = $true
        foreach ($part in ($r -split '[,\s]+' | Where-Object { $_ })) {
            if ($part -match '^(\d+)-(\d+)$') { $lo = [int]$Matches[1]; $hi = [int]$Matches[2]; $nums = $lo..$hi }
            elseif ($part -match '^\d+$') { $nums = @([int]$part) }
            else { $ok = $false; break }
            foreach ($n in $nums) { if ($n -lt 1 -or $n -gt $keys.Count) { $ok = $false; break }; $picked += $keys[$n - 1] }
        }
        if ($ok) { return @($picked | Select-Object -Unique) }
        Write-Host '  Use numbers from the list, e.g. 1,3 or 2-4.' -ForegroundColor Yellow
    }
}

function Select-Services([string]$Title) {
    $opts = [ordered]@{}
    foreach ($n in ($Catalog.Keys | Sort-Object)) {
        $hint = if ($Hints.ContainsKey($n)) { "  - $($Hints[$n])" } else { '' }
        $opts[$n] = "$n$hint"
    }
    return Select-Many $Title $opts
}

# ---------------------------------------------------------- selection logic ---
function Split-List([string[]]$Items) {   # `pwsh -File ... -With a,b` delivers one string "a,b"
    return @($Items | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}
function Resolve-Selection([string]$PresetName, [string[]]$Extra, [string[]]$Explicit) {
    $Extra = Split-List $Extra; $Explicit = Split-List $Explicit
    $names = @()
    if ($PresetName) {
        if (-not $Presets.Contains($PresetName)) { throw "Unknown preset '$PresetName'. Use: $($Presets.Keys -join ', ')" }
        $names += $Presets[$PresetName].Services
    }
    $names += $Explicit
    foreach ($e in $Extra) {
        if (-not $Extras.Contains($e)) { throw "Unknown extra '$e'. Use: $($Extras.Keys -join ', ')" }
        $names += $Extras[$e].Services
    }
    $names = @($names | Where-Object { $_ } | Select-Object -Unique)
    foreach ($n in $names) { if (-not $Catalog.ContainsKey($n)) { throw "Unknown service '$n'. Known: $(($Catalog.Keys | Sort-Object) -join ', ')" } }
    return $names
}

# One cloud at a time (Azure or AWS); the two AWS flavours replace each other.
function Assert-OneCloud([string[]]$Names) {
    $az = @($Names | Where-Object { $_ -in $AzureSvc }).Count
    $aw = @($Names | Where-Object { $_ -in $AwsSvc }).Count
    if ($az -gt 0 -and $aw -gt 0) { throw 'Azure and AWS emulators in one run: pick one cloud (the point is not to run what you do not use).' }
    if ($aw -gt 1) { throw 'aws and aws-localstack are two AWS emulators: pick one.' }
}

# Stops emulators of the other cloud before starting one.
function Stop-OtherClouds([string[]]$Names) {
    $stop = @()
    if (@($Names | Where-Object { $_ -in $AzureSvc }).Count) { $stop += $AwsSvc }
    if (@($Names | Where-Object { $_ -in $AwsSvc }).Count) { $stop += $AzureSvc; $stop += @($AwsSvc | Where-Object { $_ -notin $Names }) }
    if ($stop.Count) { Invoke-Compose (Get-Profiles $stop) (@('rm', '-sf') + $stop) }
}

# -------------------------------------------------------------- the actions ---
function Start-Stack([string[]]$Names, [bool]$Rebuild) {
    if ($Names.Count -eq 0) { Write-Host '  Nothing selected: nothing started.' -ForegroundColor Yellow; return }
    Assert-OneCloud $Names
    $all = Resolve-Closure $Names
    $extra = @($all | Where-Object { $_ -notin $Names })
    Write-Host ''; Write-Host "  Will start: $($Names -join ', ')" -ForegroundColor Cyan
    if ($extra.Count) { Write-Host "  Plus what they depend on: $($extra -join ', ')" -ForegroundColor DarkCyan }
    if (-not (Confirm-Step 'Go ahead?')) { return }
    Initialize-Env
    Stop-OtherClouds $Names
    $a = @('up', '-d'); if ($Rebuild) { $a += '--build' }
    Invoke-Compose (Get-Profiles $Names) ($a + $Names)
}

# 'All' returns an empty list: the command then applies to everything, with every profile enabled.
function Select-Target([string]$Verb) {
    $c = Select-One "$Verb which services?" ([ordered]@{ all = 'All of them'; pick = 'Let me pick' })
    if (-not $c) { return $null }
    if ($c -eq 'all') { return , @() }
    $p = Select-Services "Pick services to $Verb"
    if ($p.Count -eq 0) { return $null }
    return , $p
}

function Stop-Stack([string[]]$Names) {
    Invoke-Compose (Get-TargetProfiles $Names) (@('stop') + $Names)
}
function Down-Stack([string[]]$Names) {
    if ($Names.Count) { Invoke-Compose (Get-TargetProfiles $Names) (@('rm', '-sf') + $Names) }
    else { Invoke-Compose $script:AllProfiles @('down', '--remove-orphans') }
}
function Restart-Stack([string[]]$Names) {
    Invoke-Compose (Get-TargetProfiles $Names) (@('restart') + $Names)
}
function Wipe-Stack {
    Write-Host '  This removes ALL containers, networks AND data volumes (databases, MinIO files, emulator data).' -ForegroundColor Red
    if (-not $Yes -and -not $DryRun) {
        if ((Read-Line "Type 'delete' to continue") -ne 'delete') { Write-Host '  Cancelled.'; return }
    }
    Invoke-Compose $script:AllProfiles @('down', '-v', '--remove-orphans')
}

function Show-Status {
    Invoke-Compose $script:AllProfiles @('ps', '-a', '--format', 'table {{.Service}}\t{{.State}}\t{{.Health}}\t{{.Ports}}')
    $port = if ($Catalog.ContainsKey('gateway') -and $Catalog['gateway'].Ports.Count) { $Catalog['gateway'].Ports[0] } else { '8080' }
    if ($DryRun) { return }
    try {
        $r = Invoke-WebRequest "http://localhost:$port/api/v1/auth/me" -SkipHttpErrorCheck -TimeoutSec 3
        $note = if ([int]$r.StatusCode -eq 401) { 'reachable (401 = gateway and auth answer)' } else { "answered $($r.StatusCode)" }
        Write-Host "  gateway :$port  $note" -ForegroundColor Green
    }
    catch { Write-Host "  gateway :$port  not reachable (not started?)" -ForegroundColor Yellow }
}

function Show-Logs([string[]]$Names, [bool]$FollowLogs) {
    $a = @('logs', '--tail', '200'); if ($FollowLogs) { $a += '-f' }
    if ($FollowLogs) { Write-Host '  Following: Ctrl+C stops the logs AND leaves this menu.' -ForegroundColor Yellow }
    Invoke-Compose (Get-TargetProfiles $Names) ($a + $Names)
}

function Show-Ports {
    Write-Host ''; Write-Host '  Published ports (from your compose config and .env):' -ForegroundColor White
    foreach ($n in ($Catalog.Keys | Sort-Object)) {
        $s = $Catalog[$n]; if (-not $s.Ports.Count) { continue }
        $urls = ($s.Ports | ForEach-Object { "localhost:$_" }) -join ', '
        $hint = if ($Hints.ContainsKey($n)) { "  ($($Hints[$n]))" } else { '' }
        $prof = if ($s.Profiles.Count) { "  [profile: $($s.Profiles -join ', ')]" } else { '' }
        Write-Host ("  {0,-24} {1}{2}{3}" -f $n, $urls, $hint, $prof)
    }
}

function Set-CloudEmulator([string]$Which) {
    switch ($Which) {
        'none' { $all = $AzureSvc + $AwsSvc; Invoke-Compose (Get-Profiles $all) (@('rm', '-sf') + $all) }
        { $_ -in 'azure', 'azure-servicebus', 'azure-cosmos', 'aws', 'aws-localstack' } { Start-Stack $Extras[$Which].Services $false }
        default { throw "Unknown cloud '$Which'. Use azure, azure-servicebus, azure-cosmos, aws, aws-localstack or none." }
    }
}

# --------------------------------------------------------------------- menu ---
function Show-Header {
    Write-Host '=====================================================' -ForegroundColor Cyan
    Write-Host '            [+] OMNICORE DOCKER STACK MENU           ' -ForegroundColor White
    Write-Host '=====================================================' -ForegroundColor Cyan
    Write-Host '  Nothing starts unless you choose it. Commands are shown as they run.' -ForegroundColor DarkGray
}

function Select-ForUp {
    $presetOpts = [ordered]@{}
    foreach ($k in $Presets.Keys) { $presetOpts[$k] = "$k - $($Presets[$k].Label)" }
    $presetOpts['custom'] = 'custom - pick services yourself'
    $p = Select-One 'What do you want to run?' $presetOpts
    if (-not $p) { return $null }
    $names = @()
    if ($p -eq 'custom') { $names = Select-Services 'Pick services (their dependencies start too)' }
    else { $names = Resolve-Selection $p @() @() }
    $extraOpts = [ordered]@{}
    foreach ($k in $Extras.Keys) { $extraOpts[$k] = "$k - $($Extras[$k].Label)" }
    $chosen = Select-Many 'Add extras to go with it? (optional)' $extraOpts
    $names = Resolve-Selection $null $chosen $names
    return , $names
}

function Start-Menu {
    Test-Docker
    Initialize-Catalog
    while ($true) {
        Write-Host ''; Show-Header
        $a = Select-One 'What do you want to do?' ([ordered]@{
                up = 'Start services'; build = 'Start services and rebuild images'; status = 'Status and health'
                logs = 'Logs'; stop = 'Stop (keeps containers)'; restart = 'Restart'; down = 'Down (remove containers, keep data)'
                ports = 'Show ports / URLs'; cloud = 'Cloud emulator (Azure or AWS, one at a time)'; wipe = 'Wipe everything including data'
            }) 'Quit'
        if (-not $a) { Write-Host 'Bye.'; return }
        try {
            switch ($a) {
                { $_ -in 'up', 'build' } { $sel = Select-ForUp; if ($sel) { Start-Stack $sel ($a -eq 'build') } }
                'status'  { Show-Status }
                'logs'    {
                    $t = Select-Target 'Show logs of'
                    if ($null -ne $t) {
                        $f = (Select-One 'Mode' ([ordered]@{ last = 'Last 200 lines'; follow = 'Follow (Ctrl+C leaves the menu)' })) -eq 'follow'
                        Show-Logs $t $f
                    }
                }
                'stop'    { $t = Select-Target 'Stop'; if ($null -ne $t) { Stop-Stack $t } }
                'restart' { $t = Select-Target 'Restart'; if ($null -ne $t) { Restart-Stack $t } }
                'down'    { $t = Select-Target 'Remove'; if ($null -ne $t) { Down-Stack $t } }
                'ports'   { Show-Ports }
                'cloud'   {
                    $c = Select-One 'Which cloud emulator?' ([ordered]@{
                            azure = 'Azure Storage (Azurite)'; 'azure-servicebus' = 'Azure Service Bus (heavier)'; 'azure-cosmos' = 'Azure Cosmos DB (vNext)'; aws = 'AWS (official AWS Emulator, built locally)'; 'aws-localstack' = 'AWS (LocalStack)'; none = 'Stop all emulators' })
                    if ($c) { Set-CloudEmulator $c }
                }
                'wipe'    { Wipe-Stack }
            }
        }
        catch { Write-Host "  $($_.Exception.Message)" -ForegroundColor Red }
        [void](Read-Line 'Press Enter to return to the menu')
    }
}

# --------------------------------------------------------------- entry point ---
try {
    if ($Action -eq 'menu') { Start-Menu; return }
    Test-Docker
    Initialize-Catalog
    $names = Resolve-Selection $Preset $With $Service
    switch ($Action) {
        'up'      { Start-Stack $names $Build.IsPresent }
        'build'   { Start-Stack $names $true }
        'stop'    { Stop-Stack $names }
        'down'    { Down-Stack $names }
        'restart' { Restart-Stack $names }
        'status'  { Show-Status }
        'logs'    { Show-Logs $names $Follow.IsPresent }
        'ports'   { Show-Ports }
        'wipe'    { Wipe-Stack }
        'cloud'   { if (-not $Cloud) { throw '-Cloud azure|aws|aws-localstack|none is required with -Action cloud.' }; Set-CloudEmulator $Cloud }
    }
}
catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}
