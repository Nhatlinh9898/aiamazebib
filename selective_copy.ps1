# Script copy lựa chọn các phần quan trọng nhất
param(
    [string]$SourcePath = "d:\User_Data_Backup\CascadeProjects",
    [string]$USBPath = "F:\CascadeProjects_Backup"
)

Write-Host "=== COPY LỰA CHỌN CÁC PHẦN QUAN TRỌNG NHẤT ===" -ForegroundColor Green

function Get-FolderSize {
    param($Path)
    
    if (-not (Test-Path $Path)) {
        return 0
    }
    
    $size = (Get-ChildItem $Path -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    return $size
}

# Kiểm tra dung lượng USB
$usbDrive = Get-Volume -DriveLetter 'F'
$usbFree = $usbDrive.SizeRemaining
Write-Host "USB còn trống: $([math]::Round($usbFree/1GB,2)) GB" -ForegroundColor Cyan

# Phân tích các thư mục còn thiếu
$sourceFolders = Get-ChildItem -Path $SourcePath -Directory
$usbFolders = Get-ChildItem -Path $USBPath -Directory | Select-Object -ExpandProperty Name

Write-Host "`nCÁC THƯ MỤC CÒN THIẾU (theo độ quan trọng):" -ForegroundColor Yellow

$priorityList = @()

# Thêm các thư mục quan trọng vào danh sách ưu tiên
foreach ($sourceFolder in $sourceFolders) {
    if ($sourceFolder.Name -notin $usbFolders) {
        $size = Get-FolderSize -Path $sourceFolder.FullName
        
        # Xác định độ quan trọng
        $priority = "Thấp"
        $importance = 1
        
        if ($sourceFolder.Name -match "AmazeBid|openclaw|OpenSpace") {
            $priority = "Cao"
            $importance = 3
        } elseif ($sourceFolder.Name -match "ai_system|claude") {
            $priority = "Trung bình"
            $importance = 2
        }
        
        $priorityList += [PSCustomObject]@{
            Name = $sourceFolder.Name
            SizeGB = [math]::Round($size/1GB,2)
            SizeBytes = $size
            Path = $sourceFolder.FullName
            Priority = $priority
            Importance = $importance
        }
    }
}

# Sắp xếp theo độ quan trọng rồi theo kích thước
$priorityList = $priorityList | Sort-Object Importance -Descending, SizeBytes

foreach ($item in $priorityList) {
    $color = switch($item.Priority) { 
        "Cao" {"Green"} 
        "Trung bình" {"Yellow"} 
        "Thấp" {"Gray"} 
    }
    Write-Host "$($item.Priority): $($item.Name) - $($item.SizeGB) GB" -ForegroundColor $color
}

# Gợi ý các thư mục có thể copy với dung lượng hiện tại
Write-Host "`nGỢI Ý CÁC THƯ MỤC CÓ THỂ COPY VỚI $([math]::Round($usbFree/1GB,2)) GB:" -ForegroundColor Green

$suggestedFolders = @()
$currentSize = 0

foreach ($item in $priorityList) {
    if ($currentSize + $item.SizeBytes -le $usbFree) {
        $suggestedFolders += $item
        $currentSize += $item.SizeBytes
    }
}

if ($suggestedFolders.Count -gt 0) {
    Write-Host "Có thể copy các thư mục sau:" -ForegroundColor Cyan
    foreach ($item in $suggestedFolders) {
        Write-Host "  - $($item.Name): $($item.SizeGB) GB ($($item.Priority))" -ForegroundColor $(switch($item.Priority) { "Cao" {"Green"} "Trung bình" {"Yellow"} "Thấp" {"Gray"} })
    }
    Write-Host "Tổng: $([math]::Round($currentSize/1GB,2)) GB" -ForegroundColor Green
    
    $choice = Read-Host "`nBạn có muốn copy các thư mục được gợi ý không? (y/n)"
    
    if ($choice -eq 'y' -or $choice -eq 'Y') {
        foreach ($item in $suggestedFolders) {
            Write-Host "Đang copy $($item.Name)..." -ForegroundColor Yellow
            try {
                Copy-Item -Path $item.Path -Destination "$USBPath\$($item.Name)" -Recurse -Force
                Write-Host "✅ Đã copy xong $($item.Name)" -ForegroundColor Green
            } catch {
                Write-Host "❌ Lỗi khi copy $($item.Name): $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        
        Write-Host "Copy hoàn thành!" -ForegroundColor Green
    }
} else {
    Write-Host "Không thể copy thêm thư mục nào với dung lượng còn lại" -ForegroundColor Red
}

# Hiển thị trạng thái cuối cùng
$usbDrive = Get-Volume -DriveLetter 'F'
$usbFreeAfter = $usbDrive.SizeRemaining
$spaceUsed = $usbFree - $usbFreeAfter

Write-Host "`n=== KẾT QUẢ ===" -ForegroundColor Green
Write-Host "Đã sử dụng thêm: $([math]::Round($spaceUsed/1GB,2)) GB"
Write-Host "USB còn trống: $([math]::Round($usbFreeAfter/1GB,2)) GB"

Write-Host "`nĐể copy thêm, bạn có thể:" -ForegroundColor Yellow
Write-Host "1. Tối ưu thêm nữa (xóa các file không cần thiết)"
Write-Host "2. Dùng USB khác"
Write-Host "3. Chấp nhận các thư mục đã copy (đã đủ quan trọng)"
