# scripts/run.ps1 - VERSION CORREGIDA
Write-Host "Starting local performance tests..." -ForegroundColor Green
Write-Host "Current directory: $PWD" -ForegroundColor Yellow

# JMeter path - USANDO TU RUTA ESPECÍFICA
$jmeterPath = "C:\Users\Administrator\Downloads\apache-jmeter-5.6.3\apache-jmeter-5.6.3\bin\jmeter.bat"

# Check if JMeter exists
if (-not (Test-Path $jmeterPath)) {
    Write-Host "JMeter not found at: $jmeterPath" -ForegroundColor Red
    exit 1
}

# Check if test plan exists
if (-not (Test-Path "test-plans/main-test-plan.jmx")) {
    Write-Host "Test plan not found: test-plans/main-test-plan.jmx" -ForegroundColor Red
    Write-Host "Available files in test-plans:" -ForegroundColor Yellow
    Get-ChildItem "test-plans" -ErrorAction SilentlyContinue
    exit 1
}

# Create directories
New-Item -ItemType Directory -Force -Path "results", "logs", "reports/html-dashboard" | Out-Null

Write-Host "JMeter found: $jmeterPath" -ForegroundColor Green
Write-Host "Test plan found: test-plans/main-test-plan.jmx" -ForegroundColor Green
Write-Host "Running JMeter test..." -ForegroundColor Green

# Run JMeter with your specific path
& $jmeterPath -n -t "test-plans/main-test-plan.jmx" -l "results/local-results.jtl" -e -o "reports/html-dashboard" -q "config/dev.properties"

# Check results
if (Test-Path "results/local-results.jtl") {
    Write-Host "Tests completed successfully!" -ForegroundColor Green
    Write-Host "Results file: results/local-results.jtl" -ForegroundColor Cyan
    Write-Host "HTML Report: reports/html-dashboard/index.html" -ForegroundColor Cyan
    
    # Open report in browser
    $reportPath = "$PWD\reports\html-dashboard\index.html"
    if (Test-Path $reportPath) {
        Write-Host "Opening report in browser..." -ForegroundColor Green
        Start-Process $reportPath
    }
} else {
    Write-Host "No results file generated!" -ForegroundColor Red
    Write-Host "Possible issues:" -ForegroundColor Yellow
    Write-Host "   - Services not running on ports 8081-8086" -ForegroundColor Yellow
    Write-Host "   - Test plan configuration errors" -ForegroundColor Yellow
    Write-Host "   - Check logs for details" -ForegroundColor Yellow
}