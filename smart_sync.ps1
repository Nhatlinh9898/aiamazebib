# Script đồng bộ thông minh - chỉ copy phần còn thiếu
param(
    [string]$SourcePath = "d:\User_Data_Backup\CascadeProjects",
    [string]$USBPath = "F:\CascadeProjects_Backup"
)

Write-Host "=== ĐỒNG BỘ THÔNG MINH - CHỈ COPY PHẦN THIẾU ===" -ForegroundColor Green

function Sync-Folder {
    param($source, $target, $folderName)
    
    Write-Host "`nĐồng bộ $folderName..." -ForegroundColor Yellow
    
    # Tạo thư mục target nếu chưa có
    if (-not (Test-Path $target)) {
        New-Item -ItemType Directory -Path $target -Force | Out-Null
        Write-Host "Đã tạo thư mục: $folderName" -ForegroundColor Green
    }
    
    # Lấy danh sách file trong source
    $sourceFiles = Get-ChildItem -Path $source -Recurse -File -ErrorAction SilentlyContinue
    $copiedCount = 0
    $skippedCount = 0
    $errorCount = 0
    
    foreach ($file in $sourceFiles) {
        $relativePath = $file.FullName.Replace($source, "").TrimStart("\")
        $targetFile = Join-Path $target $relativePath
        
        # Tạo thư mục con nếu cần
        $targetDir = Split-Path $targetFile -Parent
        if (-not (Test-Path $targetDir)) {
            New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
        }
        
        # Kiểm tra file đã tồn tại và cùng kích thước
        if (Test-Path $targetFile) {
            $sourceSize = $file.Length
            $targetSize = (Get-Item $targetFile).Length
            
            if ($sourceSize -eq $targetSize) {
                $skippedCount++
                continue
            }
        }
        
        # Copy file
        try {
            Copy-Item -Path $file.FullName -Destination $targetFile -Force
            $copiedCount++
            Write-Host "✓ ${relativePath}" -ForegroundColor Cyan
        } catch {
            $errorCount++
            Write-Host "✗ Lỗi copy $relativePath : $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    
    Write-Host "Hoàn thành ${folderName}: Đã copy $copiedCount, Bỏ qua $skippedCount, Lỗi $errorCount" -ForegroundColor Green
}

# Kiểm tra dung lượng USB
$usbDrive = Get-Volume -DriveLetter 'F'
$usbFree = $usbDrive.SizeRemaining
Write-Host "USB trống: $([math]::Round($usbFree/1GB,2)) GB" -ForegroundColor Cyan

# Lấy danh sách các thư mục cần đồng bộ
$choice = Read-Host @"
Chọn phương thức đồng bộ:
1. Đồng bộ tất cả các thư mục
2. Đồng bộ thư mục cụ thể
3. Kiểm tra trước khi đồng bộ
Lựa chọn của bạn (1/2/3)
"@

switch ($choice) {
    "1" {
        # Đồng bộ tất cả
        $folders = Get-ChildItem -Path $SourcePath -Directory
        foreach ($folder in $folders) {
            $sourcePath = $folder.FullName
            $targetPath = Join-Path $USBPath $folder.Name
            Sync-Folder -source $sourcePath -target $targetPath -folderName $folder.Name
        }
    }
    
    "2" {
        # Đồng bộ thư mục cụ thể
        $folders = Get-ChildItem -Path $SourcePath -Directory
        Write-Host "Danh sách thư mục:" -ForegroundColor Yellow
        for ($i = 0; $i -lt $folders.Count; $i++) {
            $size = (Get-ChildItem $folders[$i].FullName -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
            Write-Host "$($i+1). $($folders[$i].Name) - $([math]::Round($size/1GB,2)) GB"
        }
        
        $selection = Read-Host "Nhập số thư mục muốn đồng bộ (cách nhau bằng dấu phẩy)"
        $indices = $selection.Split(',').Trim()
        
        foreach ($index in $indices) {
            if ($index -match '^\d+$' -and [int]$index -ge 1 -and [int]$index -le $folders.Count) {
                $folder = $folders[[int]$index - 1]
                $sourcePath = $folder.FullName
                $targetPath = Join-Path $USBPath $folder.Name
                Sync-Folder -source $sourcePath -target $targetPath -folderName $folder.Name
            }
        }
    }
    
    "3" {
        # Kiểm tra trước
        Write-Host "Đang kiểm tra các file còn thiếu..." -ForegroundColor Yellow
        
        $totalMissingSize = 0
        $totalMissingFiles = 0
        
        $folders = Get-ChildItem -Path $SourcePath -Directory
        foreach ($folder in $folders) {
            $sourcePath = $folder.FullName
            $targetPath = Join-Path $USBPath $folder.Name
            
            if (Test-Path $targetPath) {
                $sourceFiles = Get-ChildItem -Path $sourcePath -Recurse -File -ErrorAction SilentlyContinue
                foreach ($file in $sourceFiles) {
                    $relativePath = $file.FullName.Replace($sourcePath, "").TrimStart("\")
                    $targetFile = Join-Path $targetPath $relativePath
                    
                    if (-not (Test-Path $targetFile)) {
                        $totalMissingFiles++
                        $totalMissingSize += $file.Length
                    }
                }
            } else {
                # Toàn bộ thư mục còn thiếu
                $size = (Get-ChildItem $sourcePath -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
                $files = (Get-ChildItem $sourcePath -Recurse -File -ErrorAction SilentlyContinue).Count
                $totalMissingFiles += $files
                $totalMissingSize += $size
            }
        }
        
        Write-Host "Tổng số file còn thiếu: $totalMissingFiles" -ForegroundColor Yellow
        Write-Host "Tổng dung lượng cần copy: $([math]::Round($totalMissingSize/1GB,2)) GB" -ForegroundColor Yellow
        
        if ($totalMissingSize -gt $usbFree) {
            Write-Host "❌ Không đủ dung lượng USB!" -ForegroundColor Red
        } else {
            Write-Host "✅ Đủ dung lượng để đồng bộ!" -ForegroundColor Green
            $continue = Read-Host "Bạn có muốn tiếp tục đồng bộ không? (y/n)"
            if ($continue -eq 'y' -or $continue -eq 'Y') {
                # Đồng bộ tất cả
                foreach ($folder in $folders) {
                    $sourcePath = $folder.FullName
                    $targetPath = Join-Path $USBPath $folder.Name
                    Sync-Folder -source $sourcePath -target $targetPath -folderName $folder.Name
                }
            }
        }
    }
    
    default {
        Write-Host "Lựa chọn không hợp lệ!" -ForegroundColor Red
    }
}

Write-Host "`nĐồng bộ hóa hoàn thành!" -ForegroundColor Green
