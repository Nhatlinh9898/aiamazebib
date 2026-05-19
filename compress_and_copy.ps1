# Script nén và copy CascadeProjects theo từng phần
param(
    [string]$SourcePath = "d:\User_Data_Backup\CascadeProjects",
    [string]$USBPath = "F:\CascadeProjects_Compressed",
    [int]$ChunkSizeGB = 4
)

# Tạo thư mục trên USB
if (-not (Test-Path $USBPath)) {
    New-Item -ItemType Directory -Path $USBPath -Force
}

# Lấy danh sách thư mục và sắp xếp theo kích thước
$folders = Get-ChildItem -Path $SourcePath -Directory | ForEach-Object {
    $size = (Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    [PSCustomObject]@{
        Name = $_.Name
        FullName = $_.FullName
        SizeGB = [math]::Round($size/1GB,2)
        SizeBytes = $size
    }
} | Sort-Object SizeGB -Descending

Write-Host "PHÂN TÍCH THƯ MỤC:" -ForegroundColor Green
foreach ($folder in $folders) {
    Write-Host "$($folder.Name): $($folder.SizeGB) GB"
}

# Kiểm tra dung lượng USB
$usbDrive = Get-Volume -DriveLetter 'F'
$usbFree = $usbDrive.SizeRemaining
Write-Host "USB trống: $([math]::Round($usbFree/1GB,2)) GB" -ForegroundColor Cyan

# Nén từng thư mục thành file .zip
Write-Host "`nBẮT ĐẦU NÉN CÁC THƯ MỤC..." -ForegroundColor Green

foreach ($folder in $folders) {
    $zipFile = "$USBPath\$($folder.Name).zip"
    
    if (Test-Path $zipFile) {
        Write-Host "File $zipFile đã tồn tại, bỏ qua..." -ForegroundColor Yellow
        continue
    }
    
    Write-Host "Đang nén $($folder.Name) ($($folder.SizeGB) GB)..." -ForegroundColor Yellow
    
    try {
        # Sử dụng .NET để nén
        Add-Type -AssemblyName "System.IO.Compression.FileSystem"
        [System.IO.Compression.ZipFile]::CreateFromDirectory($folder.FullName, $zipFile)
        
        $zipSize = (Get-Item $zipFile).Length
        $compressionRatio = [math]::Round((1 - $zipSize/$folder.SizeBytes) * 100, 1)
        
        Write-Host "Đã nén xong: $($folder.Name) -> $([math]::Round($zipSize/1GB,2)) GB (Tiết kiệm $compressionRatio%)" -ForegroundColor Green
        
    } catch {
        Write-Host "Lỗi khi nén $($folder.Name): $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Chia các file zip lớn thành các phần nhỏ
Write-Host "`nKIỂM TRA VÀ CHIA NHỎ CÁC FILE ZIP..." -ForegroundColor Green

$chunkSizeBytes = $ChunkSizeGB * 1GB

Get-ChildItem -Path $USBPath -Filter "*.zip" | ForEach-Object {
    $fileSize = $_.Length
    
    if ($fileSize -gt $chunkSizeBytes) {
        Write-Host "File $($_.Name) quá lớn ($([math]::Round($fileSize/1GB,2)) GB), đang chia nhỏ..." -ForegroundColor Yellow
        
        # Sử dụng 7-Zip nếu có, nếu không thì dùng PowerShell
        $baseName = $_.BaseName
        $partNumber = 1
        $fileStream = [System.IO.File]::OpenRead($_.FullName)
        $buffer = New-Object byte[] $chunkSizeBytes
        
        while ($fileStream.Position -lt $fileStream.Length) {
            $bytesRead = $fileStream.Read($buffer, 0, $chunkSizeBytes)
            $partFile = "$USBPath\$baseName.part$partNumber.zip"
            
            [System.IO.File]::WriteAllBytes($partFile, $buffer[0..($bytesRead-1)])
            Write-Host "Đã tạo: $partFile"
            
            $partNumber++
        }
        
        $fileStream.Close()
        
        # Xóa file zip gốc sau khi chia xong
        Remove-Item $_.FullName -Force
        Write-Host "Đã xóa file gốc: $($_.Name)" -ForegroundColor Green
    }
}

Write-Host "`nHOÀN THÀNH!" -ForegroundColor Green
Write-Host "Kiểm tra thư mục $USBPath để xem các file đã nén và chia nhỏ"
