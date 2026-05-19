# Script chia nhỏ file bằng PowerShell
param(
    [Parameter(Mandatory=$true)]
    [string]$FilePath,
    
    [Parameter(Mandatory=$true)]
    [string]$ChunkSizeMB
)

$chunkSize = $ChunkSizeMB * 1MB
$fileName = [System.IO.Path]::GetFileNameWithoutExtension($FilePath)
$extension = [System.IO.Path]::GetExtension($FilePath)
$outputDir = [System.IO.Path]::GetDirectoryName($FilePath)

$fileInfo = Get-Item $FilePath
$fileSize = $fileInfo.Length
$chunkCount = [Math]::Ceiling($fileSize / $chunkSize)

Write-Host "Đang chia file: $FilePath"
Write-Host "Kích thước: $([math]::Round($fileSize/1MB, 2)) MB"
Write-Host "Số phần: $chunkCount"

$fileStream = [System.IO.File]::OpenRead($FilePath)
$buffer = New-Object byte[] $chunkSize
$partNumber = 1

while ($fileStream.Position -lt $fileStream.Length) {
    $bytesRead = $fileStream.Read($buffer, 0, $chunkSize)
    $outputFile = "$outputDir\$fileName.part$partNumber$extension"
    
    [System.IO.File]::WriteAllBytes($outputFile, $buffer[0..($bytesRead-1)])
    Write-Host "Đã tạo: $outputFile"
    
    $partNumber++
}

$fileStream.Close()
Write-Host "Hoàn thành! Đã chia thành $($partNumber-1) phần"

# Script ghép file
param(
    [Parameter(Mandatory=$true)]
    [string]$BasePath
)

$files = Get-ChildItem $BasePath*.part* | Sort-Object Name
if ($files.Count -eq 0) {
    Write-Host "Không tìm thấy file đã chia"
    return
}

$firstFile = $files[0]
$baseName = [System.IO.Path]::GetFileNameWithoutExtension($firstFile.Name) -replace '\.part\d+$'
$extension = [System.IO.Path]::GetExtension($firstFile.Name)
$outputFile = "$($firstFile.DirectoryName)\$baseName$extension"

Write-Host "Đang ghép file thành: $outputFile"

$outputStream = [System.IO.File]::Create($outputFile)
foreach ($file in $files) {
    $bytes = [System.IO.File]::ReadAllBytes($file.FullName)
    $outputStream.Write($bytes, 0, $bytes.Length)
    Write-Host "Đã ghép: $($file.Name)"
}

$outputStream.Close()
Write-Host "Hoàn thành!"
