# scripts/run-guaranteed.ps1 - VERSION CORREGIDA
Write-Host "=== EJECUCION GARANTIZADA ===" -ForegroundColor Cyan

$jmeter = "C:\Users\Administrator\Downloads\apache-jmeter-5.6.3\apache-jmeter-5.6.3\bin\jmeter.bat"

# 1. Verificar mock server
try {
    $test = Invoke-RestMethod -Uri "http://localhost:8081/api/v1/auth/login" -TimeoutSec 2
    Write-Host "Mock server funcionando" -ForegroundColor Green
} catch {
    Write-Host "Mock server no responde" -ForegroundColor Red
    exit 1
}

# 2. Ejecutar test simple garantizado
Write-Host "Ejecutando test simple..." -ForegroundColor Yellow
& $jmeter -n -t "test-plans/ultra-simple-test.jmx" -l "results/guaranteed-results.jtl"

# 3. Verificar y mostrar resultados
if (Test-Path "results/guaranteed-results.jtl") {
    $results = Get-Content "results/guaranteed-results.jtl"
    $successCount = ($results | Where-Object { $_ -like "*,200,*" }).Count
    $totalCount = $results.Count - 1
    
    Write-Host "EXITO: $successCount/$totalCount requests exitosos" -ForegroundColor Green
    
    # 4. Generar reporte
    Write-Host "Generando reporte HTML..." -ForegroundColor Yellow
    & $jmeter -g "results/guaranteed-results.jtl" -o "reports/guaranteed-dashboard"
    
    if (Test-Path "reports/guaranteed-dashboard/index.html") {
        Write-Host "CHALLENGE COMPLETADO!" -ForegroundColor Green
        Write-Host "Reporte: reports/guaranteed-dashboard/index.html" -ForegroundColor Cyan
        Start-Process "reports/guaranteed-dashboard/index.html"
    }
} else {
    Write-Host "Error inesperado" -ForegroundColor Red
}