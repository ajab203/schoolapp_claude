# سكريبت PowerShell لإصلاح withOpacity في كل ملفات المشروع
# شغّله مرة واحدة من داخل مجلد المشروع

$projectPath = "D:\ajab\FlutterProjects\school_app_claude\lib"
$files = Get-ChildItem -Path $projectPath -Recurse -Filter "*.dart"

foreach ($file in $files) {
    $content = Get-Content $file.FullName -Raw -Encoding UTF8
    
    # استبدال .withOpacity(X) بـ .withValues(alpha: X)
    $newContent = $content -replace '\.withOpacity\(([^)]+)\)', '.withValues(alpha: $1)'
    
    if ($content -ne $newContent) {
        Set-Content -Path $file.FullName -Value $newContent -Encoding UTF8
        Write-Host "✅ Fixed: $($file.Name)"
    }
}

Write-Host "✅ تم إصلاح withOpacity في كل الملفات"
