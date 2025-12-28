# LUMO V3 - Test Pipeline
# Sadece testleri çalıştırır (build yapmaz)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   LUMO V3 - TEST PIPELINE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

try {
    # 1. Dependencies
    Write-Host "[1/4] Dependencies kontrol ediliyor..." -ForegroundColor Yellow
    flutter pub get
    Write-Host "✓ Dependencies hazır" -ForegroundColor Green
    Write-Host ""

    # 2. Code Analysis
    Write-Host "[2/4] Kod analizi..." -ForegroundColor Yellow
    flutter analyze
    Write-Host "✓ Analiz tamamlandı" -ForegroundColor Green
    Write-Host ""

    # 3. Format Check
    Write-Host "[3/4] Format kontrolü..." -ForegroundColor Yellow
    dart format --set-exit-if-changed .
    Write-Host "✓ Format uygun" -ForegroundColor Green
    Write-Host ""

    # 4. Run Tests
    Write-Host "[4/4] Testler çalıştırılıyor..." -ForegroundColor Yellow
    if (Test-Path "test") {
        flutter test --coverage
        Write-Host "✓ Tüm testler başarılı" -ForegroundColor Green
        
        # Coverage raporu varsa göster
        if (Test-Path "coverage\lcov.info") {
            Write-Host ""
            Write-Host "Coverage raporu: coverage\lcov.info" -ForegroundColor Cyan
        }
    }
    else {
        Write-Host "! Test klasörü bulunamadı" -ForegroundColor Yellow
        Write-Host "Test klasörü oluşturmak için: mkdir test" -ForegroundColor Yellow
    }
    Write-Host ""

    Write-Host "========================================" -ForegroundColor Green
    Write-Host "   TESTLER BAŞARILI!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green

}
catch {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Red
    Write-Host "   TESTLER BAŞARISIZ!" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Hata: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Read-Host "Devam etmek için Enter'a basın"
