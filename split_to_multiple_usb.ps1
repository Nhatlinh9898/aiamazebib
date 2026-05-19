# Script chia nhỏ data để copy sang nhiều USB
param(
    [string]$SourcePath = "d:\User_Data_Backup\CascadeProjects",
    [string]$USBPath = "F:\CascadeProjects_Backup"
)

Write-Host "=== CHIA NHỎ DATA CHO NHIỀU USB ===" -ForegroundColor Green

function Get-FolderSize {
    param($Path)
    
    if (-not (Test-Path $Path)) {
        return 0
    }
    
    $size = (Get-ChildItem $Path -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    return $size
}

# Phân tích các thư mục còn thiếu
Write-Host "PHÂN TÍCH CÁC THƯ MỤC CÒN THIẾU:" -ForegroundColor Yellow

$sourceFolders = Get-ChildItem -Path $SourcePath -Directory
$usbFolders = Get-ChildItem -Path $USBPath -Directory | Select-Object -ExpandProperty Name

$missingAnalysis = @()

foreach ($sourceFolder in $sourceFolders) {
    if ($sourceFolder.Name -notin $usbFolders) {
        $size = Get-FolderSize -Path $sourceFolder.FullName
        $missingAnalysis += [PSCustomObject]@{
            Name = $sourceFolder.Name
            SizeGB = [math]::Round($size/1GB,2)
            SizeBytes = $size
            Path = $sourceFolder.FullName
        }
    }
}

# Sắp xếp theo kích thước
$missingAnalysis = $missingAnalysis | Sort-Object SizeGB -Descending

Write-Host "Các thư mục còn thiếu hoàn toàn:" -ForegroundColor Red
foreach ($item in $missingAnalysis) {
    Write-Host "- $($item.Name): $($item.SizeGB) GB"
}

# Tạo các gói cho USB
Write-Host "`nTẠO CÁC GÓI COPY:" -ForegroundColor Green

$packages = @()
$currentPackageSize = 0
$currentPackage = @()
$usbCapacity = 25GB # Để lại 3GB trống

foreach ($item in $missingAnalysis) {
    if ($currentPackageSize + $item.SizeBytes -le $usbCapacity) {
        $currentPackage += $item
        $currentPackageSize += $item.SizeBytes
    } else {
        if ($currentPackage.Count -gt 0) {
            $packages += $currentPackage
        }
        $currentPackage = @($item)
        $currentPackageSize = $item.SizeBytes
    }
}

if ($currentPackage.Count -gt 0) {
    $packages += $currentPackage
}

Write-Host "Cần $($packages.Count) USB để copy các thư mục còn thiếu:" -ForegroundColor Yellow

for ($i = 0; $i -lt $packages.Count; $i++) {
    $package = $packages[$i]
    $packageSize = ($package | Measure-Object -Property SizeBytes -Sum).Sum
    Write-Host "`nUSB $($i+1):" -ForegroundColor Cyan
    foreach ($item in $package) {
        Write-Host "  - $($item.Name): $($item.SizeGB) GB"
    }
    Write-Host "  Tổng: $([math]::Round($packageSize/1GB,2)) GB"
}

# Tạo script copy cho từng gói
Write-Host "`nĐang tạo script copy cho từng gói..." -ForegroundColor Yellow

for ($i = 0; $i -lt $packages.Count; $i++) {
    $package = $packages[$i]
    $scriptContent = @"
# Script copy USB $($i+1)
param(
    [string]`$SourcePath = "$SourcePath",
    [string]`$USBPath = "USB_DRIVE_LETTER`:\CascadeProjects_Backup"
)

Write-Host "=== COPY USB $($i+1) ===" -ForegroundColor Green

# Tạo thư mục đích
if (-not (Test-Path `$USBPath)) {
    New-Item -ItemType Directory -Path `$USBPath -Force
}

# Copy các thư mục trong gói này
"@ 

    foreach ($item in $package) {
        $scriptContent += @"
Write-Host "Đang copy $($item.Name)..." -ForegroundColor Yellow
Copy-Item -Path "`$SourcePath\$($item.Name)" -Destination "`$USBPath\$($item.Name)" -Recurse -Force
Write-Host "✅ Đã copy xong $($item.Name)" -ForegroundColor Green
"@
    }

    $scriptContent += @"
Write-Host "Copy USB $($i+1) hoàn thành!" -ForegroundColor Green
"@

    $scriptFile = "copy_usb_$($i+1).ps1"
    $scriptContent | Out-File -FilePath $scriptFile -Encoding UTF8
    Write-Host "Đã tạo script: $scriptFile" -ForegroundColor Green
}

Write-Host "`n=== HƯỚNG DẪN SỬ DỤNG ===" -ForegroundColor Cyan
Write-Host "1. Chuẩn bị $($packages.Count) USB trống"
Write-Host "2. Với mỗi USB:"
Write-Host "   - Cắm USB vào máy"
Write-Host "   - Chạy script tương ứng (copy_usb_1.ps1, copy_usb_2.ps1, ...)"
Write-Host "   - Script sẽ tự động copy các thư mục được phân công"
Write-Host "3. Sau khi copy xong, USB sẽ chứa đầy đủ data"
