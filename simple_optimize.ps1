# Script đơn giản để tối ưu USB
param(
    [string]$USBPath = "F:\CascadeProjects_Backup"
)

Write-Host "=== TỐI ƯU USB ĐƠN GIẢN ===" -ForegroundColor Green

function Get-FolderSize {
    param($Path)
    
    if (-not (Test-Path $Path)) {
        return 0
    }
    
    $size = (Get-ChildItem $Path -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    return $size
}

# Hiển thị trạng thái USB
$usbDrive = Get-Volume -DriveLetter 'F'
$usbFree = $usbDrive.SizeRemaining
Write-Host "USB còn trống: $([math]::Round($usbFree/1GB,2)) GB" -ForegroundColor Cyan

# Kiểm tra AmazeBid node_modules
$amazeBidNodeModules = Join-Path $USBPath "AmazeBid\node_modules"
if (Test-Path $amazeBidNodeModules) {
    $nodeSize = Get-FolderSize -Path $amazeBidNodeModules
    Write-Host "AmazeBid node_modules: $([math]::Round($nodeSize/1GB,2)) GB" -ForegroundColor Yellow
    
    $choice = Read-Host "Xóa AmazeBid node_modules? (có thể cài lại bằng npm install) (y/n)"
    if ($choice -eq 'y' -or $choice -eq 'Y') {
        Remove-Item -Path $amazeBidNodeModules -Recurse -Force
        Write-Host "✅ Đã xóa, giải phóng $([math]::Round($nodeSize/1GB,2)) GB" -ForegroundColor Green
    }
}

# Kiểm tra các thư mục cache
$cacheFolders = @(
    "AmazeBid\dist",
    "AmazeBid\__pycache__",
    "AmazeBid\cache",
    "AmazeBid\.cache"
)

foreach ($cacheFolder in $cacheFolders) {
    $cachePath = Join-Path $USBPath $cacheFolder
    if (Test-Path $cachePath) {
        $cacheSize = Get-FolderSize -Path $cachePath
        Write-Host "Cache ${cacheFolder}: $([math]::Round($cacheSize/1MB,2)) MB" -ForegroundColor Yellow
        
        $choice = Read-Host "Xóa cache này? (y/n)"
        if ($choice -eq 'y' -or $choice -eq 'Y') {
            Remove-Item -Path $cachePath -Recurse -Force
            Write-Host "✅ Đã xóa, giải phóng $([math]::Round($cacheSize/1MB,2)) MB" -ForegroundColor Green
        }
    }
}

# Kiểm tra models có thể xóa
$amazeBidModels = Join-Path $USBPath "AmazeBid\models"
if (Test-Path $amazeBidModels) {
    $modelsSize = Get-FolderSize -Path $amazeBidModels
    Write-Host "AmazeBid models: $([math]::Round($modelsSize/1GB,2)) GB" -ForegroundColor Yellow
    
    if ($modelsSize -gt 5GB) {
        $choice = Read-Host "Models rất lớn ($([math]::Round($modelsSize/1GB,2)) GB). Xóa để giải phóng dung lượng? (y/n)"
        if ($choice -eq 'y' -or $choice -eq 'Y') {
            Remove-Item -Path $amazeBidModels -Recurse -Force
            Write-Host "✅ Đã xóa models, giải phóng $([math]::Round($modelsSize/1GB,2)) GB" -ForegroundColor Green
        }
    }
}

# Hiển thị kết quả
$usbDrive = Get-Volume -DriveLetter 'F'
$usbFreeAfter = $usbDrive.SizeRemaining
$spaceFreed = $usbFreeAfter - $usbFree

Write-Host "`n=== KẾT QUẢ ===" -ForegroundColor Green
Write-Host "Dung lượng giải phóng: $([math]::Round($spaceFreed/1GB,2)) GB"
Write-Host "USB còn trống: $([math]::Round($usbFreeAfter/1GB,2)) GB"

Write-Host "`nBây giờ bạn có thể chạy smart_sync.ps1 để đồng bộ các phần còn thiếu!" -ForegroundColor Yellow
