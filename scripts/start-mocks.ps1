# scripts/start-mocks.ps1 - VERSION CORREGIDA
Write-Host "Starting mock services..." -ForegroundColor Green

# Check if Node.js is installed
try {
    $nodeVersion = node --version
    Write-Host "Node.js found: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "Node.js not installed. Please install Node.js first." -ForegroundColor Red
    exit 1
}

# Install json-server if not present
try {
    $jsonServerVersion = json-server --version
    Write-Host "json-server found: $jsonServerVersion" -ForegroundColor Green
} catch {
    Write-Host "Installing json-server..." -ForegroundColor Yellow
    npm install -g json-server
}

# Create mock directory
New-Item -ItemType Directory -Force -Path "mock-services" | Out-Null

# Create mock data for Auth Service (port 8081)
$authData = @'
{
  "token": "mock-jwt-token-123",
  "user_id": "user-12345", 
  "expires": 3600,
  "role": "standard"
}
'@
$authData | Out-File -FilePath "mock-services/auth-db.json" -Encoding UTF8

# Create mock data for User Service (port 8082)
$userData = @'
{
  "user_id": "user-12345",
  "username": "testuser",
  "email": "test@test.com",
  "profile": {
    "first_name": "Test",
    "last_name": "User"
  }
}
'@
$userData | Out-File -FilePath "mock-services/user-db.json" -Encoding UTF8

Write-Host "Mock data created" -ForegroundColor Green

# Start services
Write-Host "Starting Auth Service on port 8081..." -ForegroundColor Yellow
Start-Process -NoNewWindow -FilePath "json-server" -ArgumentList "--port 8081 --host 0.0.0.0 mock-services/auth-db.json"

Write-Host "Starting User Service on port 8082..." -ForegroundColor Yellow  
Start-Process -NoNewWindow -FilePath "json-server" -ArgumentList "--port 8082 --host 0.0.0.0 mock-services/user-db.json"

Write-Host ""
Write-Host "Mock services started!" -ForegroundColor Green
Write-Host "Auth Service: http://localhost:8081/auth" -ForegroundColor Cyan
Write-Host "User Service: http://localhost:8082/profile" -ForegroundColor Cyan
Write-Host ""
Write-Host "Press Ctrl+C to stop services" -ForegroundColor Yellow