# scripts/generate-report.ps1 - VERSION CORREGIDA
Write-Host "=== GENERANDO REPORTE HTML ===" -ForegroundColor Cyan

$jmeter = "C:\Users\Administrator\Downloads\apache-jmeter-5.6.3\apache-jmeter-5.6.3\bin\jmeter.bat"

# Verificar que existe el archivo de resultados
if (-not (Test-Path "results/complete-test-results.jtl")) {
    Write-Host "ERROR: No hay archivo de resultados para generar reporte" -ForegroundColor Red
    Write-Host "Ejecuta primero: .\scripts\run-complete-test.ps1" -ForegroundColor Yellow
    exit 1
}

# Limpiar reporte anterior
if (Test-Path "reports/html-dashboard") {
    Remove-Item -Recurse -Force "reports/html-dashboard" 
    Write-Host "Reporte anterior eliminado" -ForegroundColor Yellow
}

Write-Host "Generando dashboard HTML..." -ForegroundColor Yellow

# Generar reporte HTML
& $jmeter -g "results/complete-test-results.jtl" -o "reports/html-dashboard"

# Verificar si se generó correctamente
if (Test-Path "reports/html-dashboard/index.html") {
    Write-Host "REPORTE HTML GENERADO EXITOSAMENTE!" -ForegroundColor Green
    Write-Host "Abriendo reporte en navegador..." -ForegroundColor Cyan
    
    # Abrir en navegador
    Start-Process "reports/html-dashboard/index.html"
    
    # Mostrar métricas
    $fileCount = (Get-ChildItem "reports/html-dashboard" -Recurse).Count
    $totalSize = (Get-ChildItem "reports/html-dashboard" -Recurse | Measure-Object -Property Length -Sum).Sum
    Write-Host "Archivos generados: $fileCount" -ForegroundColor White
    Write-Host "Tamaño total: $([math]::Round($totalSize/1KB, 2)) KB" -ForegroundColor White
    Write-Host "Ubicacion: reports/html-dashboard/index.html" -ForegroundColor White
    
} else {
    Write-Host "ERROR generando reporte HTML" -ForegroundColor Red
    Write-Host "Verifica el archivo results/complete-test-results.jtl" -ForegroundColor Yellow
}