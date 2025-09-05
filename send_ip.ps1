# اسکریپت تولید شناسه یکتا برای کامپیوتر
function Get-HardwareID {
    # جمع‌آوری اطلاعات سخت‌افزاری مختلف
    $motherboard = Get-CimInstance -ClassName Win32_BaseBoard | Select-Object SerialNumber, Manufacturer, Product
    $bios = Get-CimInstance -ClassName Win32_BIOS | Select-Object SerialNumber, Manufacturer
    $processor = Get-CimInstance -ClassName Win32_Processor | Select-Object ProcessorId, Manufacturer
    $disk = Get-CimInstance -ClassName Win32_DiskDrive | Where-Object {$_.DeviceID -like "*0*"} | Select-Object SerialNumber, Model
    
    # ایجاد یک رشته ترکیبی از اطلاعات سخت‌افزاری
    $hardwareString = @(
        $motherboard.SerialNumber,
        $motherboard.Manufacturer,
        $bios.SerialNumber,
        $processor.ProcessorId,
        $disk.SerialNumber
    ) -join "|"
    
    # تولید هش SHA256 از رشته ترکیبی
    $hasher = [System.Security.Cryptography.SHA256]::Create()
    $hashBytes = $hasher.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($hardwareString))
    $hardwareId = [BitConverter]::ToString($hashBytes).Replace("-", "").Substring(0, 24)
    
    return $hardwareId
}

# دریافت شناسه یکتا
$computerId = Get-HardwareID

# نمایش شناسه
Write-Output "Computer Hardware ID: $computerId"

# ارسال به وب‌هوک (اختیاری)
$webhookUrl = "https://webhook-test.com/1c01d996a4ae2f9d043ff778346a6a66"
$body = @{ hardware_id = $computerId } | ConvertTo-Json

try {
    Invoke-RestMethod -Uri $webhookUrl -Method Post -Body $body -ContentType "application/json"
    Write-Output "Hardware ID sent successfully to webhook"
} catch {
    Write-Output "Failed to send hardware ID to webhook: $($_.Exception.Message)"
}