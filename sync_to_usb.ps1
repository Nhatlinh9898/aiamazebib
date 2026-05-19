# Script đồng bộ hóa data từ máy gốc vào USB
param(
    [string]$SourcePath = "d:\User_Data_Backup\CascadeProjects",
    [string]$USBPath = "F:\CascadeProjects_Backup"
)

Write-Host "=== ĐỒNG BỘ HÓA DATA TỪ MÁY GỐC VÀO USB ===" -ForegroundColor Green

# Lấy danh sách các thư mục trong máy gốc
$sourceFolders = Get-ChildItem -Path $SourcePath -Directory | ForEach-Object {
    $size = (Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    [PSCustomObject]@{
        Name = $_.Name
        SourcePath = $_.FullName
        USBPath = "$USBPath\$($_.Name)"
        SourceSizeGB = [math]::Round($size/1GB,2)
        ExistsInUSB = Test-Path "$USBPath\$($_.Name)"
    }
}

# Kiểm tra dung lượng USB
$usbDrive = Get-Volume -DriveLetter 'F'
$usbFree = $usbDrive.SizeRemaining
Write-Host "USB trống: $([math]::Round($usbFree/1GB,2)) GB" -ForegroundColor Cyan

Write-Host "`nPHÂN TÍCH TRẠNG THÁI:" -ForegroundColor Yellow
foreach ($folder in $sourceFolders) {
    $status = if ($folder.ExistsInUSB) { "✅ Đã có" } else { "❌ Thiếu" }
    Write-Host "$($folder.Name): $($folder.SourceSizeGB) GB - $status"
}

# Tìm các thư mục còn thiếu
$missingFolders = $sourceFolders | Where-Object { -not $_.ExistsInUSB }

if ($missingFolders.Count -eq 0) {
    Write-Host "`n✅ Tất cả thư mục đã có trong USB!" -ForegroundColor Green
    return
}

Write-Host "`nCÁC THƯ MỤC CÒN THIẾU:" -ForegroundColor Red
$totalMissingSize = 0
foreach ($folder in $missingFolders) {
    Write-Host "- $($folder.Name): $($folder.SourceSizeGB) GB"
    $totalMissingSize += $folder.SourceSizeGB * 1GB
}

Write-Host "Tổng dung lượng thiếu: $([math]::Round($totalMissingSize/1GB,2)) GB" -ForegroundColor Red

# Kiểm tra có đủ chỗ không
if ($totalMissingSize -gt $usbFree) {
    Write-Host "`n❌ USB không đủ dung lượng! Cần $([math]::Round($totalMissingSize/1GB,2)) GB nhưng chỉ còn $([math]::Round($usbFree/1GB,2)) GB" -ForegroundColor Red
    
    # Gợi ý các thư mục có thể copy
    Write-Host "`nGỢI Ý CÁC THƯ MỤC CÓ THỂ COPY:" -ForegroundColor Yellow
    $canCopy = $missingFolders | Where-Object { $_.SourceSizeGB * 1GB -le $usbFree }
    if ($canCopy.Count -gt 0) {
        foreach ($folder in $canCopy) {
            Write-Host "- $($folder.Name): $($folder.SourceSizeGB) GB"
        }
    } else {
        Write-Host "Không có thư mục nào phù hợp với dung lượng còn lại"
    }
} else {
    Write-Host "`n✅ USB đủ dung lượng để copy tất cả!" -ForegroundColor Green
    
    $choice = Read-Host "Bạn có muốn copy tất cả các thư mục còn thiếu không? (y/n)"
    
    if ($choice -eq 'y' -or $choice -eq 'Y') {
        foreach ($folder in $missingFolders) {
            Write-Host "Đang copy $($folder.Name)..." -ForegroundColor Yellow
            try {
                Copy-Item -Path $folder.SourcePath -Destination $folder.USBPath -Recurse -Force
                Write-Host "✅ Đã copy xong $($folder.Name)" -ForegroundColor Green
            } catch {
                Write-Host "❌ Lỗi khi copy $($folder.Name): $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        Write-Host "Đồng bộ hóa hoàn thành!" -ForegroundColor Green
    }
}
