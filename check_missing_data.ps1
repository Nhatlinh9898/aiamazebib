# Script kiểm tra data còn thiếu trong USB
param(
    [string]$SourcePath = "d:\User_Data_Backup\CascadeProjects",
    [string]$USBPath = "F:\CascadeProjects_Backup"
)

Write-Host "=== KIỂM TRA DATA CÒN THIẾU TRONG USB ===" -ForegroundColor Green

function Compare-Folders {
    param($source, $target, $folderName)
    
    Write-Host "`nKiểm tra $folderName..." -ForegroundColor Yellow
    
    # Kiểm tra các thư mục con
    $sourceDirs = Get-ChildItem -Path $source -Directory -ErrorAction SilentlyContinue
    
    $missingDirs = $sourceDirs | Where-Object { 
        $targetPath = Join-Path $target $_.Name
        -not (Test-Path $targetPath)
    }
    
    if ($missingDirs.Count -gt 0) {
        Write-Host "Thư mục con còn thiếu:" -ForegroundColor Red
        $missingDirs | ForEach-Object { Write-Host "  - $($_.Name)" }
    }
    
    # Kiểm tra các file quan trọng
    $importantFiles = @("package.json", "requirements.txt", "README.md", ".env.example", "docker-compose.yml", "Dockerfile")
    
    foreach ($file in $importantFiles) {
        $sourceFile = Join-Path $source $file
        $targetFile = Join-Path $target $file
        
        if (Test-Path $sourceFile) {
            if (Test-Path $targetFile) {
                # Kiểm tra kích thước file
                $sourceSize = (Get-Item $sourceFile).Length
                $targetSize = (Get-Item $targetFile).Length
                
                if ($sourceSize -ne $targetSize) {
                    Write-Host "File $file có kích thước khác biệt!" -ForegroundColor Yellow
                    Write-Host "  Source: $([math]::Round($sourceSize/1MB,2)) MB"
                    Write-Host "  Target: $([math]::Round($targetSize/1MB,2)) MB"
                }
            } else {
                Write-Host "Thiếu file quan trọng: $file" -ForegroundColor Red
            }
        }
    }
    
    # Kiểm tra node_modules (nếu có)
    $sourceNodeModules = Join-Path $source "node_modules"
    $targetNodeModules = Join-Path $target "node_modules"
    
    if (Test-Path $sourceNodeModules) {
        if (-not (Test-Path $targetNodeModules)) {
            Write-Host "Thiếu node_modules!" -ForegroundColor Red
        } else {
            $sourceSize = (Get-ChildItem $sourceNodeModules -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
            $targetSize = (Get-ChildItem $targetNodeModules -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
            
            if ($sourceSize -ne $targetSize) {
                Write-Host "node_modules có kích thước khác biệt!" -ForegroundColor Yellow
                Write-Host "  Source: $([math]::Round($sourceSize/1GB,2)) GB"
                Write-Host "  Target: $([math]::Round($targetSize/1GB,2)) GB"
            }
        }
    }
}

# Kiểm tra các thư mục đã có trong USB
$usbFolders = Get-ChildItem -Path $USBPath -Directory

foreach ($folder in $usbFolders) {
    $sourceFolder = Join-Path $SourcePath $folder.Name
    $usbFolder = $folder.FullName
    
    if (Test-Path $sourceFolder) {
        Compare-Folders -source $sourceFolder -target $usbFolder -folderName $folder.Name
    }
}

# Kiểm tra các thư mục còn thiếu hoàn toàn
$sourceFolders = Get-ChildItem -Path $SourcePath -Directory | Select-Object -ExpandProperty Name
$usbFolderNames = $usbFolders | Select-Object -ExpandProperty Name
$missingFolders = $sourceFolders | Where-Object { $_ -notin $usbFolderNames }

if ($missingFolders.Count -gt 0) {
    Write-Host "`nTHƯ MỤC CÒN THIẾU HOÀN TOÀN:" -ForegroundColor Red
    $missingFolders | ForEach-Object { 
        $size = (Get-ChildItem (Join-Path $SourcePath $_) -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        Write-Host "- ${_}: $([math]::Round($size/1GB,2)) GB" 
    }
}

Write-Host "`n=== KIỂM TRA HOÀN TẤT ===" -ForegroundColor Green
