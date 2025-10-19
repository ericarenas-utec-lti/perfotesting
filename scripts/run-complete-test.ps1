# scripts/run-complete-test.ps1
Write-Host "=== EJECUTANDO PRUEBA COMPLETA ===" -ForegroundColor Cyan
Write-Host "Mock Server: http://localhost:8081/" -ForegroundColor Yellow
Write-Host "Test Plan: main-test-plan.jmx" -ForegroundColor Yellow

$jmeter = "C:\Users\Administrator\Downloads\apache-jmeter-5.6.3\apache-jmeter-5.6.3\bin\jmeter.bat"

# Crear directorios necesarios
New-Item -ItemType Directory -Force -Path "results", "reports/html-dashboard", "logs" | Out-Null

# Verificar que el test plan existe
if (-not (Test-Path "test-plans/main-test-plan.jmx")) {
    Write-Host "❌ Error: test-plans/main-test-plan.jmx no encontrado" -ForegroundColor Red
    exit 1
}

Write-Host "Ejecutando prueba JMeter..." -ForegroundColor Green

# Ejecutar JMeter con el test plan principal
& $jmeter -n -t "test-plans/main-test-plan.jmx" `
    -l "results/complete-test-results.jtl" `
    -q "config/dev.properties" `
    -j "logs/jmeter-complete.log"

# Verificar resultados
if (Test-Path "results/complete-test-results.jtl") {
    $fileSize = (Get-Item "results/complete-test-results.jtl").Length
    Write-Host "✅ Archivo de resultados creado: $fileSize bytes" -ForegroundColor Green
    
    # Analizar resultados
    $results = Get-Content "results/complete-test-results.jtl"
    $totalRequests = $results.Count
    $successRequests = ($results | Where-Object { $_ -like "*,200,*" }).Count
    $errorRequests = ($results | Where-Object { $_ -like "*MalformedURLException*" }).Count
    
    Write-Host "=== RESUMEN DE RESULTADOS ===" -ForegroundColor Yellow
    Write-Host "Total de requests: $totalRequests" -ForegroundColor White
    Write-Host "Requests exitosos: $successRequests" -ForegroundColor Green
    Write-Host "Requests con error: $errorRequests" -ForegroundColor $(if ($errorRequests -eq 0) { "Green" } else { "Red" })
    
    # Mostrar primeros resultados
    Write-Host "`n=== PRIMEROS 5 RESULTADOS ===" -ForegroundColor Cyan
    $results | Select-Object -First 5 | ForEach-Object {
        if ($_ -like "*,200,*") {
            Write-Host "✅ $_" -ForegroundColor Green
        } else {
            Write-Host "❌ $_" -ForegroundColor Red
        }
    }
} else {
    Write-Host "❌ No se creó el archivo de resultados" -ForegroundColor Red
}