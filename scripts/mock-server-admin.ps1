# scripts/mock-server-admin.ps1
Write-Host "=== MOCK SERVER (ADMIN MODE) ===" -ForegroundColor Green

# Check if running as administrator
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "❌ ERROR: This script must be run as Administrator!" -ForegroundColor Red
    Write-Host "   Please run VSCode as Administrator" -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ Running as Administrator" -ForegroundColor Green

# Add firewall rule for port 8081
Write-Host "Configuring firewall for port 8081..." -ForegroundColor Yellow
try {
    netsh advfirewall firewall show rule name="JMeterMock8081" > $null 2>&1
    if ($LASTEXITCODE -ne 0) {
        netsh advfirewall firewall add rule name="JMeterMock8081" dir=in action=allow protocol=TCP localport=8081
        Write-Host "✅ Firewall rule added for port 8081" -ForegroundColor Green
    } else {
        Write-Host "✅ Firewall rule already exists" -ForegroundColor Green
    }
} catch {
    Write-Host "⚠️  Firewall configuration skipped: $_" -ForegroundColor Yellow
}

# Create HTTP listener
Write-Host "Starting HTTP listener on port 8081..." -ForegroundColor Yellow
$listener = New-Object System.Net.HttpListener

# Try different URL formats
$prefixes = @(
    "http://localhost:8081/",
    "http://127.0.0.1:8081/", 
    "http://+:8081/"
)

foreach ($prefix in $prefixes) {
    try {
        $listener.Prefixes.Add($prefix)
        Write-Host "✅ Added prefix: $prefix" -ForegroundColor Green
    } catch {
        Write-Host "❌ Failed to add prefix: $prefix" -ForegroundColor Red
    }
}

try {
    $listener.Start()
    Write-Host "✅ HTTP Listener started successfully!" -ForegroundColor Green
    Write-Host "🎯 Server running at: http://localhost:8081/" -ForegroundColor Cyan
} catch {
    Write-Host "❌ Failed to start listener: $_" -ForegroundColor Red
    Write-Host "💡 Try this command in Admin PowerShell: 'netsh http add urlacl url=http://+:8081/ user=Everyone'" -ForegroundColor Yellow
    exit 1
}

Write-Host "`nAvailable endpoints:" -ForegroundColor Cyan
Write-Host "• GET/POST http://localhost:8081/api/v1/auth/login" -ForegroundColor White
Write-Host "• GET http://localhost:8081/api/v1/users/123/profile" -ForegroundColor White
Write-Host "• GET http://localhost:8081/api/v1/products" -ForegroundColor White
Write-Host "`nPress Ctrl+C to stop the server" -ForegroundColor Red

# Request counter
$requestCount = 0

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        $requestCount++
        
        # Log request
        Write-Host "[#$requestCount] $($request.HttpMethod) $($request.Url.PathAndQuery)" -ForegroundColor Gray
        
        # Set CORS headers
        $response.AddHeader("Access-Control-Allow-Origin", "*")
        $response.AddHeader("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
        $response.AddHeader("Access-Control-Allow-Headers", "Content-Type, Authorization, X-Correlation-ID")
        $response.ContentType = "application/json; charset=utf-8"
        
        # Handle OPTIONS (CORS preflight)
        if ($request.HttpMethod -eq "OPTIONS") {
            $response.StatusCode = 200
            $response.Close()
            continue
        }
        
        # Mock responses
        $responseData = @{}
        
        switch -Wildcard ($request.Url.PathAndQuery) {
            "/api/v1/auth/login" {
                $responseData = @{
                    token = "mock-jwt-token-$requestCount"
                    user_id = "user-$requestCount"
                    expires = 3600
                    role = "standard"
                }
                break
            }
            "/api/v1/users/*/profile" {
                $responseData = @{
                    user_id = "user-$requestCount" 
                    username = "testuser$requestCount"
                    email = "test$requestCount@example.com"
                    profile = @{
                        first_name = "Test"
                        last_name = "User$requestCount"
                    }
                }
                break
            }
            "/api/v1/products" {
                $responseData = @{
                    products = @(
                        @{
                            product_id = "prod-$requestCount-1"
                            name = "Product $requestCount A"
                            price = 29.99
                        },
                        @{
                            product_id = "prod-$requestCount-2"
                            name = "Product $requestCount B" 
                            price = 39.99
                        }
                    )
                }
                break
            }
            default {
                $responseData = @{
                    message = "Mock server is working!"
                    request_number = $requestCount
                    endpoint = $request.Url.PathAndQuery
                    method = $request.HttpMethod
                    timestamp = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ss")
                }
                break
            }
        }
        
        # Send response
        $jsonResponse = ConvertTo-Json -InputObject $responseData -Depth 5
        $buffer = [System.Text.Encoding]::UTF8.GetBytes($jsonResponse)
        $response.ContentLength64 = $buffer.Length
        $response.StatusCode = 200
        
        $output = $response.OutputStream
        $output.Write($buffer, 0, $buffer.Length)
        $output.Close()
        
        Write-Host "   ↳ Response: 200 OK ($($jsonResponse.Length) bytes)" -ForegroundColor Green
    }
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
}
finally {
    $listener.Stop()
    Write-Host "`nServer stopped. Total requests: $requestCount" -ForegroundColor Yellow
}