# Script copy CascadeProjects theo từng phần vào USB
param(
    [string]$SourcePath = "d:\User_Data_Backup\CascadeProjects",
    [string]$USBPath = "F:\CascadeProjects_Backup"
)

# Tạo thư mục backup trên USB
if (-not (Test-Path $USBPath)) {
    New-Item -ItemType Directory -Path $USBPath -Force
}

# Lấy danh sách các thư mục con và sắp xếp theo kích thước
$folders = Get-ChildItem -Path $SourcePath -Directory | ForEach-Object {
    $size = (Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    [PSCustomObject]@{
        Name = $_.Name
        FullName = $_.FullName
        SizeGB = [math]::Round($size/1GB,2)
        SizeBytes = $size
    }
} | Sort-Object SizeGB -Descending

# Hiển thị thông tin
Write-Host "DANH SÁCH THƯ MỤC CẦN COPY:" -ForegroundColor Green
$totalSize = 0
foreach ($folder in $folders) {
    Write-Host "$($folder.Name): $($folder.SizeGB) GB"
    $totalSize += $folder.SizeBytes
}
Write-Host "Tổng cộng: $([math]::Round($totalSize/1GB,2)) GB" -ForegroundColor Yellow

# Kiểm tra dung lượng USB
$usbDrive = Get-Volume -DriveLetter 'F'
$usbFree = $usbDrive.SizeRemaining
Write-Host "USB trống: $([math]::Round($usbFree/1GB,2)) GB" -ForegroundColor Cyan

# Gợi ý các thư mục có thể copy trong một lần
Write-Host "`nGỢI Ý CÁC LẦN COPY:" -ForegroundColor Green

$copiedSize = 0
$batchNumber = 1
$currentBatch = @()

foreach ($folder in $folders) {
    if ($copiedSize + $folder.SizeBytes -le $usbFree) {
        $currentBatch += $folder
        $copiedSize += $folder.SizeBytes
    } else {
        if ($currentBatch.Count -gt 0) {
            Write-Host "`nLần $batchNumber (Tổng: $([math]::Round($copiedSize/1GB,2)) GB):" -ForegroundColor Yellow
            $currentBatch | ForEach-Object { Write-Host "  - $($_.Name) ($($_.SizeGB) GB)" }
            $batchNumber++
            $currentBatch = @($folder)
            $copiedSize = $folder.SizeBytes
        } else {
            Write-Host "`nLần $batchNumber (Tổng: $($folder.SizeGB) GB):" -ForegroundColor Yellow
            Write-Host "  - $($folder.Name) ($($folder.SizeGB) GB)"
            $batchNumber++
            $currentBatch = @()
            $copiedSize = 0
        }
    }
}

if ($currentBatch.Count -gt 0) {
    Write-Host "`nLần $batchNumber (Tổng: $([math]::Round($copiedSize/1GB,2)) GB):" -ForegroundColor Yellow
    $currentBatch | ForEach-Object { Write-Host "  - $($_.Name) ($($_.SizeGB) GB)" }
}

# Hỏi người dùng muốn copy lần nào
Write-Host "`nBạn muốn copy lần nào? (Nhập số lần, ví dụ: 1, 2, 3...)" -ForegroundColor Cyan
$choice = Read-Host "Lựa chọn của bạn"

# Thực hiện copy theo lựa chọn
if ($choice -match '^\d+$') {
    Write-Host "Đang thực hiện copy lần $choice..." -ForegroundColor Green
    
    # Tạo thư mục cho lần copy này
    $batchFolder = "$USBPath\Batch_$choice"
    if (-not (Test-Path $batchFolder)) {
        New-Item -ItemType Directory -Path $batchFolder -Force
    }
    
    # Copy các thư mục trong batch được chọn
    # (Đây là phần code mẫu, bạn cần chọn batch tương ứng)
    Write-Host "Vui lòng chọn các thư mục cần copy lần ${choice}:"
    $folders | ForEach-Object { Write-Host "$($_.Name) ($($_.SizeGB) GB)" }
    
    $selectedFolders = Read-Host "Nhập tên thư mục, cách nhau bằng dấu phẩy"
    $selected = $selectedFolders.Split(',').Trim()
    
    foreach ($folderName in $selected) {
        $folder = $folders | Where-Object { $_.Name -eq $folderName }
        if ($folder) {
            Write-Host "Đang copy $($folder.Name)..." -ForegroundColor Yellow
            Copy-Item -Path $folder.FullName -Destination "$batchFolder\$($folder.Name)" -Recurse -Force
            Write-Host "Đã copy xong $($folder.Name)" -ForegroundColor Green
        } else {
            Write-Host "Không tìm thấy thư mục: $folderName" -ForegroundColor Red
        }
    }
    
    Write-Host "Copy hoàn thành!" -ForegroundColor Green
} else {
    Write-Host "Lựa chọn không hợp lệ!" -ForegroundColor Red
}
