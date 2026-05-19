# Script tối ưu hóa dung lượng USB - loại bỏ data trùng lặp
param(
    [string]$SourcePath = "d:\User_Data_Backup\CascadeProjects",
    [string]$USBPath = "F:\CascadeProjects_Backup"
)

Write-Host "=== TỐI ƯU HÓA DUNG LƯỢNG USB ===" -ForegroundColor Green

function Get-FolderSize {
    param($Path)
    
    if (-not (Test-Path $Path)) {
        return 0
    }
    
    $size = (Get-ChildItem $Path -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    return $size
}

function Remove-RedundantData {
    param($SourcePath, $USBPath, $FolderName)
    
    $sourceFolder = Join-Path $SourcePath $FolderName
    $usbFolder = Join-Path $USBPath $FolderName
    
    if (-not (Test-Path $sourceFolder) -or -not (Test-Path $usbFolder)) {
        return
    }
    
    Write-Host "`nKiểm tra $FolderName..." -ForegroundColor Yellow
    
    # Kiểm tra node_modules - có thể xóa để cài lại
    $usbNodeModules = Join-Path $usbFolder "node_modules"
    if (Test-Path $usbNodeModules) {
        $nodeSize = Get-FolderSize -Path $usbNodeModules
        Write-Host "Phát hiện node_modules: $([math]::Round($nodeSize/1GB,2)) GB" -ForegroundColor Cyan
        
        $choice = Read-Host "Bạn có muốn xóa node_modules để giải phóng dung lượng không? (y/n)"
        if ($choice -eq 'y' -or $choice -eq 'Y') {
            Remove-Item -Path $usbNodeModules -Recurse -Force
            Write-Host "✅ Đã xóa node_modules, giải phóng $([math]::Round($nodeSize/1GB,2)) GB" -ForegroundColor Green
        }
    }
    
    # Kiểm tra các thư mục cache
    $cacheFolders = @("cache", ".cache", "__pycache__", "dist", "build", ".next", "out")
    foreach ($cacheFolder in $cacheFolders) {
        $usbCache = Join-Path $usbFolder $cacheFolder
        if (Test-Path $usbCache) {
            $cacheSize = Get-FolderSize -Path $usbCache
            $cacheSizeMB = [math]::Round($cacheSize/1MB,2)
            Write-Host "Phát hiện cache ${cacheFolder}: ${cacheSizeMB} MB" -ForegroundColor Cyan
            
            $choice = Read-Host "Xóa cache ${cacheFolder}? (y/n)"
            if ($choice -eq 'y' -or $choice -eq 'Y') {
                Remove-Item -Path $usbCache -Recurse -Force
                Write-Host "✅ Đã xóa ${cacheFolder}, giải phóng $([math]::Round($cacheSize/1MB,2)) MB" -ForegroundColor Green
            }
        }
    }
    
    # Kiểm tra log files
    $logFolders = @("logs", ".logs", "log")
    foreach ($logFolder in $logFolders) {
        $usbLogs = Join-Path $usbFolder $logFolder
        if (Test-Path $usbLogs) {
            $logSize = Get-FolderSize -Path $usbLogs
            Write-Host "Phát hiện logs ${logFolder}: $([math]::Round($logSize/1MB,2)) MB" -ForegroundColor Cyan
            
            $choice = Read-Host "Xóa logs ${logFolder}? (y/n)"
            if ($choice -eq 'y' -or $choice -eq 'Y') {
                Remove-Item -Path $usbLogs -Recurse -Force
                Write-Host "✅ Đã xóa ${logFolder}, giải phóng $([math]::Round($logSize/1MB,2)) MB" -ForegroundColor Green
            }
        }
    }
    
    # Kiểm tra models có thể tải lại
    $usbModels = Join-Path $usbFolder "models"
    if (Test-Path $usbModels) {
        $modelsSize = Get-FolderSize -Path $usbModels
        Write-Host "Phát hiện models: $([math]::Round($modelsSize/1GB,2)) GB" -ForegroundColor Cyan
        
        if ($modelsSize -gt 1GB) {
            $choice = Read-Host "Models lớn ($([math]::Round($modelsSize/1GB,2)) GB) có thể tải lại. Xóa để giải phóng dung lượng? (y/n)"
            if ($choice -eq 'y' -or $choice -eq 'Y') {
                Remove-Item -Path $usbModels -Recurse -Force
                Write-Host "✅ Đã xóa models, giải phóng $([math]::Round($modelsSize/1GB,2)) GB" -ForegroundColor Green
            }
        }
    }
}

# Hiển thị trạng thái hiện tại
$usbDrive = Get-Volume -DriveLetter 'F'
$usbSize = $usbDrive.Size
$usbUsed = $usbDrive.Size - $usbDrive.SizeRemaining
$usbFree = $usbDrive.SizeRemaining

Write-Host "Trạng thái USB hiện tại:" -ForegroundColor Yellow
Write-Host "Tổng dung lượng: $([math]::Round($usbSize/1GB,2)) GB"
Write-Host "Đã sử dụng: $([math]::Round($usbUsed/1GB,2)) GB"
Write-Host "Còn trống: $([math]::Round($usbFree/1GB,2)) GB"

# Phân tích các thư mục trong USB
Write-Host "`nPhân tích dung lượng các thư mục trong USB:" -ForegroundColor Yellow
$usbFolders = Get-ChildItem -Path $USBPath -Directory
foreach ($folder in $usbFolders) {
    $size = Get-FolderSize -Path $folder.FullName
    Write-Host "$($folder.Name): $([math]::Round($size/1GB,2)) GB"
}

# Tối ưu hóa từng thư mục
$choice = Read-Host @"
Bạn muốn:
1. Tối ưu hóa tất cả các thư mục
2. Tối ưu hóa thư mục cụ thể
3. Xem danh sách các file có thể xóa
Lựa chọn của bạn (1/2/3)
"@

switch ($choice) {
    "1" {
        # Tối ưu hóa tất cả
        foreach ($folder in $usbFolders) {
            Remove-RedundantData -SourcePath $SourcePath -USBPath $USBPath -FolderName $folder.Name
        }
    }
    
    "2" {
        # Tối ưu hóa thư mục cụ thể
        Write-Host "Danh sách thư mục:" -ForegroundColor Yellow
        for ($i = 0; $i -lt $usbFolders.Count; $i++) {
            $size = Get-FolderSize -Path $usbFolders[$i].FullName
            Write-Host "$($i+1). $($usbFolders[$i].Name) - $([math]::Round($size/1GB,2)) GB"
        }
        
        $selection = Read-Host "Nhập số thư mục muốn tối ưu (cách nhau bằng dấu phẩy)"
        $indices = $selection.Split(',').Trim()
        
        foreach ($index in $indices) {
            if ($index -match '^\d+$' -and [int]$index -ge 1 -and [int]$index -le $usbFolders.Count) {
                $folder = $usbFolders[[int]$index - 1]
                Remove-RedundantData -SourcePath $SourcePath -USBPath $USBPath -FolderName $folder.Name
            }
        }
    }
    
    "3" {
        # Hiển thị danh sách file có thể xóa
        Write-Host "DANH SÁCH CÁC FILE/THƯ MỤC CÓ THỂ XÓA:" -ForegroundColor Yellow
        
        foreach ($folder in $usbFolders) {
            Write-Host "`n=== $($folder.Name) ===" -ForegroundColor Cyan
            
            $usbFolder = $folder.FullName
            
            # Kiểm tra node_modules
            $nodeModules = Join-Path $usbFolder "node_modules"
            if (Test-Path $nodeModules) {
                $size = Get-FolderSize -Path $nodeModules
                Write-Host "  node_modules: $([math]::Round($size/1GB,2)) GB (có thể cài lại bằng npm install)"
            }
            
            # Kiểm tra cache
            $cacheFolders = @("cache", ".cache", "__pycache__", "dist", "build", ".next", "out")
            foreach ($cache in $cacheFolders) {
                $cachePath = Join-Path $usbFolder $cache
                if (Test-Path $cachePath) {
                    $size = Get-FolderSize -Path $cachePath
                    Write-Host "  ${cache}: $([math]::Round($size/1MB,2)) MB (cache)"
                }
            }
            
            # Kiểm tra logs
            $logFolders = @("logs", ".logs", "log")
            foreach ($log in $logFolders) {
                $logPath = Join-Path $usbFolder $log
                if (Test-Path $logPath) {
                    $size = Get-FolderSize -Path $logPath
                    Write-Host "  $log: $([math]::Round($size/1MB,2)) MB (logs)"
                }
            }
            
            # Kiểm tra models
            $models = Join-Path $usbFolder "models"
            if (Test-Path $models) {
                $size = Get-FolderSize -Path $models
                Write-Host "  models: $([math]::Round($size/1GB,2)) GB (có thể tải lại)"
            }
        }
    }
    
    default {
        Write-Host "Lựa chọn không hợp lệ!" -ForegroundColor Red
        return
    }
}

# Hiển thị trạng thái sau khi tối ưu
$usbDrive = Get-Volume -DriveLetter 'F'
$usbFreeAfter = $usbDrive.SizeRemaining
$spaceFreed = $usbFreeAfter - $usbFree

Write-Host "`n=== KẾT QUẢ TỐI ƯU ===" -ForegroundColor Green
Write-Host "Dung lượng giải phóng: $([math]::Round($spaceFreed/1GB,2)) GB"
Write-Host "USB còn trống: $([math]::Round($usbFreeAfter/1GB,2)) GB"

Write-Host "`nSau khi tối ưu, bạn có thể chạy smart_sync.ps1 để đồng bộ các phần còn thiếu!" -ForegroundColor Yellow
