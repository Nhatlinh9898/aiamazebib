# Script tối ưu cực đoan để giải phóng thêm dung lượng
param(
    [string]$USBPath = "F:\CascadeProjects_Backup"
)

Write-Host "=== TỐI ƯU CỰC ĐOAN ===" -ForegroundColor Green

function Get-FolderSize {
    param($Path)
    
    if (-not (Test-Path $Path)) {
        return 0
    }
    
    $size = (Get-ChildItem $Path -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    return $size
}

# Hiển thị trạng thái hiện tại
$usbDrive = Get-Volume -DriveLetter 'F'
$usbFree = $usbDrive.SizeRemaining
Write-Host "USB còn trống: $([math]::Round($usbFree/1GB,2)) GB" -ForegroundColor Cyan

# Tìm các thư mục .git lớn
Write-Host "`nKIỂM TRA CÁC THƯ MỤC .GIT LỚN:" -ForegroundColor Yellow
$usbFolders = Get-ChildItem -Path $USBPath -Directory

foreach ($folder in $usbFolders) {
    $gitFolder = Join-Path $folder.FullName ".git"
    if (Test-Path $gitFolder) {
        $gitSize = Get-FolderSize -Path $gitFolder
        Write-Host "$($folder.Name)\.git: $([math]::Round($gitSize/1GB,2)) GB" -ForegroundColor Red
        
        if ($gitSize -gt 500MB) {
            $choice = Read-Host "Xóa .git của $($folder.Name) để giải phóng $([math]::Round($gitSize/1GB,2)) GB? (y/n)"
            if ($choice -eq 'y' -or $choice -eq 'Y') {
                Remove-Item -Path $gitFolder -Recurse -Force
                Write-Host "✅ Đã xóa .git của $($folder.Name)" -ForegroundColor Green
            }
        }
    }
}

# Tìm các file lớn không cần thiết
Write-Host "`nKIỂM TRA FILE LỚN:" -ForegroundColor Yellow
$largeFiles = Get-ChildItem -Path $USBPath -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.Length -gt 100MB }

if ($largeFiles.Count -gt 0) {
    Write-Host "Các file lớn hơn 100MB:" -ForegroundColor Yellow
    foreach ($file in $largeFiles) {
        $sizeMB = [math]::Round($file.Length/1MB,2)
        Write-Host "$($file.FullName): ${sizeMB} MB" -ForegroundColor Cyan
        
        if ($file.Name -match "\.(log|tmp|cache|bak|old|backup)$") {
            $choice = Read-Host "Xóa file $($file.Name)? (y/n)"
            if ($choice -eq 'y' -or $choice -eq 'Y') {
                Remove-Item -Path $file.FullName -Force
                Write-Host "✅ Đã xóa $($file.Name)" -ForegroundColor Green
            }
        }
    }
}

# Tìm các thư mục test có thể xóa
Write-Host "`nKIỂM TRA THƯ MỤC TEST:" -ForegroundColor Yellow
$testFolders = @("test", "tests", "__tests__", "spec", "specs")

foreach ($folder in $usbFolders) {
    foreach ($testFolder in $testFolders) {
        $testPath = Join-Path $folder.FullName $testFolder
        if (Test-Path $testPath) {
            $testSize = Get-FolderSize -Path $testPath
            Write-Host "$($folder.Name)\${testFolder}: $([math]::Round($testSize/1MB,2)) MB" -ForegroundColor Cyan
            
            $choice = Read-Host "Xóa thư mục test ${testFolder}? (y/n)"
            if ($choice -eq 'y' -or $choice -eq 'Y') {
                Remove-Item -Path $testPath -Recurse -Force
                Write-Host "✅ Đã xóa ${testFolder}" -ForegroundColor Green
            }
        }
    }
}

# Kiểm tra các thư mục docs/documentation
Write-Host "`nKIỂM TRA THƯ MỤC DOCS:" -ForegroundColor Yellow
$docFolders = @("docs", "documentation", "doc")

foreach ($folder in $usbFolders) {
    foreach ($docFolder in $docFolders) {
        $docPath = Join-Path $folder.FullName $docFolder
        if (Test-Path $docPath) {
            $docSize = Get-FolderSize -Path $docPath
            Write-Host "$($folder.Name)\${docFolder}: $([math]::Round($docSize/1MB,2)) MB" -ForegroundColor Cyan
            
            if ($docSize -gt 50MB) {
                $choice = Read-Host "Xóa thư mục docs ${docFolder}? (y/n)"
                if ($choice -eq 'y' -or $choice -eq 'Y') {
                    Remove-Item -Path $docPath -Recurse -Force
                    Write-Host "✅ Đã xóa ${docFolder}" -ForegroundColor Green
                }
            }
        }
    }
}

# Hiển thị kết quả
$usbDrive = Get-Volume -DriveLetter 'F'
$usbFreeAfter = $usbDrive.SizeRemaining
$spaceFreed = $usbFreeAfter - $usbFree

Write-Host "`n=== KẾT QUẢ TỐI ƯU CỰC ĐOAN ===" -ForegroundColor Green
Write-Host "Dung lượng giải phóng: $([math]::Round($spaceFreed/1GB,2)) GB"
Write-Host "USB còn trống: $([math]::Round($usbFreeAfter/1GB,2)) GB"

if ($usbFreeAfter -gt 5GB) {
    Write-Host "\n✅ Đủ dung lượng để đồng bộ thêm! Chạy smart_sync.ps1 ngay bây giờ." -ForegroundColor Green
} else {
    Write-Host "\n⚠️ Vẫn chưa đủ dung lượng. Cần USB khác hoặc xóa thêm data." -ForegroundColor Yellow
}
