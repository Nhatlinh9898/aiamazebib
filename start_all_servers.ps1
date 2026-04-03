# Universal Server Starter for CascadeProjects
# PowerShell script to start all available servers

param(
    [string]$Action = "start",
    [string[]]$Servers = @()
)

$BasePath = Split-Path -Parent $MyInvocation.MyCommand.Path
$Script:RunningServers = @{}

function Write-ColorText {
    param([string]$Text, [string]$Color = "White")
    Write-Host $Text -ForegroundColor $Color
}

function Get-ServerConfig {
    return @{
        "AmazeBid" = @{
            Path = Join-Path $BasePath "AmazeBid"
            Command = "npm run dev"
            Port = 5173
            Type = "node"
            Description = "Main AmazeBid e-commerce platform"
        }
        "AmazeBid-Shop-Bid" = @{
            Path = Join-Path $BasePath "AmazeBid-Shop-Bid-liver-trim"
            Command = "npm run dev"
            Port = 3000
            Type = "node"
            Description = "AmazeBid Shop Bid trimmed version"
        }
        "OpenSpace-Frontend" = @{
            Path = Join-Path $BasePath "OpenSpace\frontend"
            Command = "npm run dev"
            Port = 3789
            Type = "node"
            Description = "OpenSpace dashboard frontend"
        }
        "AI-System" = @{
            Path = $BasePath
            Command = "python simple_ai_server.py"
            Port = 8001
            Type = "python"
            Description = "Simple AI System server"
        }
        "OpenSpace-Core" = @{
            Path = Join-Path $BasePath "OpenSpace"
            Command = "python -m openspace"
            Port = 8080
            Type = "python"
            Description = "OpenSpace core system"
        }
        "OpenClaw" = @{
            Path = Join-Path $BasePath "openclaw"
            Command = "npm run dev"
            Port = 3000
            Type = "node"
            Description = "OpenClaw AI gateway"
        }
    }
}

function Test-ServerExists {
    param([hashtable]$Config)
    
    if (-not (Test-Path $Config.Path)) {
        return $false
    }
    
    if ($Config.Type -eq "node") {
        return Test-Path (Join-Path $Config.Path "package.json")
    } elseif ($Config.Type -eq "python") {
        return $true  # AI system always exists
    }
    
    return $false
}

function Get-AvailableServers {
    $AllConfigs = Get-ServerConfig
    $Available = @{}
    
    foreach ($Name in $AllConfigs.Keys) {
        $Config = $AllConfigs[$Name]
        if (Test-ServerExists $Config) {
            $Available[$Name] = $Config
        }
    }
    
    return $Available
}

function Start-Server {
    param([string]$Name, [hashtable]$Config)
    
    try {
        Write-ColorText "🚀 Starting $Name..." "Green"
        
        # Change to server directory
        Push-Location $Config.Path
        
        # Start the server
        if ($Config.Type -eq "node") {
            $Process = Start-Process -FilePath "npm" -ArgumentList "run", "dev" -PassThru -WindowStyle Hidden
        } else {
            $Process = Start-Process -FilePath "python" -ArgumentList $Config.Command.Split(" ") -PassThru -WindowStyle Hidden
        }
        
        Pop-Location
        
        $Script:RunningServers[$Name] = @{
            Process = $Process
            Config = $Config
            Started = Get-Date
        }
        
        Write-ColorText "✅ $Name started (PID: $($Process.Id))" "Green"
        
    } catch {
        Write-ColorText "❌ Failed to start $Name`: $($_.Exception.Message)" "Red"
    }
}

function Test-ServerHealth {
    param([hashtable]$Config)
    
    try {
        $Response = Invoke-WebRequest -Uri "http://localhost:$($Config.Port)" -TimeoutSec 5 -UseBasicParsing
        return $Response.StatusCode -eq 200
    } catch {
        return $false
    }
}

function Show-ServerStatus {
    $Available = Get-AvailableServers
    
    Write-ColorText "`n📊 Server Status Summary:" "Cyan"
    Write-Host "┌" + ("─" * 60) + "┐"
    Write-Host "│" + "SERVER".PadRight(25) + "│" + "PORT".PadRight(8) + "│" + "STATUS".PadRight(25) + "│"
    Write-Host "├" + ("─" * 60) + "┤"
    
    foreach ($Name in $Available.Keys) {
        $Config = $Available[$Name]
        if ($Script:RunningServers.ContainsKey($Name)) {
            $Status = "🟢 Running"
        } else {
            $Status = "🔴 Stopped"
        }
        Write-Host "│" + $Name.PadRight(25) + "│" + $Config.Port.ToString().PadRight(8) + "│" + $Status.PadRight(25) + "│"
    }
    
    Write-Host "└" + ("─" * 60) + "┘"
}

function Start-AllServers {
    $Available = Get-AvailableServers
    
    if ($Servers.Count -gt 0) {
        $ServersToStart = @{}
        foreach ($ServerName in $Servers) {
            if ($Available.ContainsKey($ServerName)) {
                $ServersToStart[$ServerName] = $Available[$ServerName]
            } else {
                Write-ColorText "⚠️ Server '$ServerName' not found or not available" "Yellow"
            }
        }
        $Available = $ServersToStart
    }
    
    Write-ColorText "🔍 Discovered $($Available.Count) servers:" "Cyan"
    foreach ($Name in $Available.Keys) {
        $Config = $Available[$Name]
        Write-Host "  - $Name`: $($Config.Description) (port $($Config.Port))"
    }
    
    Write-ColorText "`n🚀 Starting servers..." "Green"
    
    # Start servers with staggered timing
    foreach ($Name in $Available.Keys) {
        Start-Server $Name $Available[$Name]
        Start-Sleep -Seconds 2
    }
    
    # Wait for servers to start
    Start-Sleep -Seconds 5
    
    # Check server health
    Write-ColorText "`n🏥 Checking server health..." "Cyan"
    foreach ($Name in $Available.Keys) {
        $Config = $Available[$Name]
        if (Test-ServerHealth $Config) {
            Write-ColorText "✅ $Name - http://localhost:$($Config.Port)" "Green"
        } else {
            Write-ColorText "⚠️ $Name - Not responding yet" "Yellow"
        }
    }
    
    Show-ServerStatus
    
    # Keep monitoring
    try {
        Write-ColorText "`n🔄 Monitoring servers... (Press Ctrl+C to stop all)" "Cyan"
        while ($true) {
            Start-Sleep -Seconds 1
        }
    } catch [System.Management.Automation.HaltCommandException] {
        Write-ColorText "`n🛑 Stopping all servers..." "Yellow"
        Stop-AllServers
    }
}

function Stop-AllServers {
    foreach ($Name in $Script:RunningServers.Keys) {
        $ServerInfo = $Script:RunningServers[$Name]
        try {
            Write-ColorText "🛑 Stopping $Name..." "Yellow"
            $ServerInfo.Process.Kill()
            Write-ColorText "✅ $Name stopped" "Green"
        } catch {
            Write-ColorText "❌ Error stopping $Name`: $($_.Exception.Message)" "Red"
        }
    }
    $Script:RunningServers.Clear()
}

function Show-ServersList {
    $Available = Get-AvailableServers
    Write-ColorText "🔍 Found $($Available.Count) servers:" "Cyan"
    foreach ($Name in $Available.Keys) {
        $Config = $Available[$Name]
        Write-Host "  - $Name`: $($Config.Description) (port $($Config.Port))"
    }
}

# Main execution
switch ($Action) {
    "list" {
        Show-ServersList
    }
    "start" {
        Start-AllServers
    }
    default {
        Write-Host "Usage: .\start_all_servers.ps1 [-Action list|start] [-Servers Server1,Server2,...]"
        Write-Host "Examples:"
        Write-Host "  .\start_all_servers.ps1 list"
        Write-Host "  .\start_all_servers.ps1 start"
        Write-Host "  .\start_all_servers.ps1 start -Servers AmazeBid,AI-System"
    }
}
