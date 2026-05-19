# Script đơn giản để copy lựa chọn
param(
    [string]$SourcePath = "d:\User_Data_Backup\CascadeProjects",
    [string]$USBPath = "F:\CascadeProjects_Backup"
)

Write-Host "=== COPY LỰA CHỌN ĐƠN GIẢN ===" -ForegroundColor Green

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

# Lấy danh sách các thư mục còn thiếu
$sourceFolders = Get-ChildItem -Path $SourcePath -Directory
$usbFolders = Get-ChildItem -Path $USBPath -Directory | Select-Object -ExpandProperty Name

$missingFolders = @()
foreach ($sourceFolder in $sourceFolders) {
    if ($sourceFolder.Name -notin $usbFolders) {
        $size = Get-FolderSize -Path $sourceFolder.FullName
        $missingFolders += [PSCustomObject]@{
            Name = $sourceFolder.Name
            SizeGB = [math]::Round($size/1GB,2)
            SizeBytes = $size
            Path = $sourceFolder.FullName
        }
    }
}

# Sắp xếp theo kích thước
$missingFolders = $missingFolders | Sort-Object SizeGB -Descending

Write-Host "`nCÁC THƯ MỤC CÒN THIẾU:" -ForegroundColor Yellow
for ($i = 0; $i -lt $missingFolders.Count; $i++) {
    $folder = $missingFolders[$i]
    Write-Host "$($i+1). $($folder.Name): $($folder.SizeGB) GB"
}

# Gợi ý các thư mục có thể copy
Write-Host "`nGỢI Ý CÁC THƯ MỤC CÓ THỂ COPY:" -ForegroundColor Green

$suggestedSize = 0
$suggestedFolders = @()

foreach ($folder in $missingFolders) {
    if ($suggestedSize + $folder.SizeBytes -le $usbFree) {
        $suggestedFolders += $folder
        $suggestedSize += $folder.SizeBytes
    }
}

if ($suggestedFolders.Count -gt 0) {
    Write-Host "Có thể copy các thư mục sau (tổng: $([math]::Round($suggestedSize/1GB,2)) GB):" -ForegroundColor Cyan
    foreach ($folder in $suggestedFolders) {
        Write-Host "  - $($folder.Name): $($folder.SizeGB) GB" -ForegroundColor Green
    }
    
    $choice = Read-Host "`nBạn có muốn copy các thư mục được gợi ý không? (y/n)"
    
    if ($choice -eq 'y' -or $choice -eq 'Y') {
        foreach ($folder in $suggestedFolders) {
            Write-Host "Đang copy $($folder.Name)..." -ForegroundColor Yellow
            try {
                Copy-Item -Path $folder.Path -Destination "$USBPath\$($folder.Name)" -Recurse -Force
                Write-Host "✅ Đã copy xong $($folder.Name)" -ForegroundColor Green
            } catch {
                Write-Host "❌ Lỗi khi copy $($folder.Name): $($_.Exception.Message)" -ForegroundColor Red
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

Write-Host "`n=== KẾT QUẢ ===" -ForegroundColor Green
Write-Host "USB còn trống: $([math]::Round($usbFreeAfter/1GB,2)) GB"
