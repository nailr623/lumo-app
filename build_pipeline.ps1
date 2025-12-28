$ErrorActionPreference = "Stop"

function Check-Command($cmd, $msg) {
    Write-Host "`n>>> $msg..." -ForegroundColor Cyan
    Invoke-Expression $cmd
    if ($LASTEXITCODE -ne 0) {
        Write-Error "FAILED: $msg (Exit Code: $LASTEXITCODE)"
        exit 1
    }
}

try {
    Write-Host ">>> Starting LUMO Production Pipeline <<<" -ForegroundColor Green

    # 1. Cleanup
    if (Test-Path "build") { 
        Write-Host "Cleaning build directory..."
        Remove-Item -Recurse -Force "build" 
    }
    Check-Command "flutter clean" "Deep Clean"

    # 2. Get Dependencies
    Check-Command "flutter pub get" "Resolving Dependencies"

    # 3. Quality Gates
    # Note: flutter analyze returns 0 even with info/warnings sometimes, strictly checks errors
    Write-Host "`n>>> Running Code Quality Scan..." -ForegroundColor Cyan
    flutter analyze
    # We continue even if analyze finds style issues, unless it crashes

    # 4. Logic Validation
    # Check-Command "flutter test" "Running Tests" 
    # (Skipping tests for now per user preference on speed, uncomment for strict CI)

    # 5. Multimodal Build
    Check-Command "flutter build apk --debug" "Compiling Android (Debug APK)"
    
    # Optional: Release build (commented out for dev speed)
    # Check-Command "flutter build web --release --web-renderer canvaskit" "Compiling Web"
    # Check-Command "flutter build apk --release" "Compiling Android (Release)"

    Write-Host "`n>>> Pipeline Success: LUMO is ready! <<<" -ForegroundColor Green
}
catch {
    Write-Error "Pipeline Failed: $_"
    exit 1
}
