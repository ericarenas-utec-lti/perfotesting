# scripts/simple-mock-server.ps1
Write-Host "=== SIMPLE MOCK SERVER ===" -ForegroundColor Green
Write-Host "Starting on http://localhost:8081/" -ForegroundColor Yellow

# Create HTTP listener
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:8081/")
$listener.Start()

Write-Host "✅ Server started successfully!" -ForegroundColor Green
Write-Host "Available endpoints:" -ForegroundColor Cyan
Write-Host "  • GET/POST /api/v1/auth/login" -ForegroundColor White
Write-Host "  • GET /api/v1/users/{id}/profile" -ForegroundColor White
Write-Host "  • GET /api/v1/products" -ForegroundColor White
Write-Host "  • ANY /api/v1/cart/*" -ForegroundColor White
Write-Host "Press Ctrl + C to stop the server" -ForegroundColor Red

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        # Log the request
        Write-Host "[$((Get-Date).ToString('HH:mm:ss'))] $($request.HttpMethod) $($request.Url.PathAndQuery)" -ForegroundColor Gray
        
        # Set headers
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
        
        # Mock responses based on path
        $responseData = ""
        $statusCode = 200
        
        switch -Wildcard ($request.Url.PathAndQuery) {
            "/api/v1/auth/login" {
                $responseData = @{
                    token = "mock-jwt-token-12345"
                    user_id = "user-test-001"
                    expires = 3600
                    role = "standard"
                }
                break
            }
            "/api/v1/users/*/profile" {
                $responseData = @{
                    user_id = "user-test-001"
                    username = "testuser"
                    email = "test@example.com"
                    profile = @{
                        first_name = "Test"
                        last_name = "User"
                        preferences = @{}
                    }
                }
                break
            }
            "/api/v1/products" {
                $responseData = @{
                    products = @(
                        @{
                            product_id = "prod-001"
                            name = "Test Product 1"
                            price = 29.99
                            category = "Electronics"
                        },
                        @{
                            product_id = "prod-002" 
                            name = "Test Product 2"
                            price = 19.99
                            category = "Books"
                        }
                    )
                    pagination = @{
                        page = 1
                        limit = 20
                        total = 2
                        has_next = $false
                    }
                }
                break
            }
            "/api/v1/cart*" {
                $responseData = @{
                    cart_id = "cart-test-001"
                    user_id = "user-test-001"
                    items = @()
                    total = 0.00
                    created_at = "2024-01-15T10:00:00Z"
                }
                break
            }
            "/api/v1/orders*" {
                $responseData = @{
                    order_id = "order-test-001"
                    user_id = "user-test-001"
                    status = "pending_payment"
                    total = 59.98
                    created_at = "2024-01-15T10:00:00Z"
                }
                break
            }
            "/api/v1/payments*" {
                $responseData = @{
                    payment_id = "pay-test-001"
                    order_id = "order-test-001"
                    status = "completed"
                    amount = 59.98
                    currency = "USD"
                }
                break
            }
            default {
                $responseData = @{
                    message = "Mock endpoint working!"
                    endpoint = $request.Url.PathAndQuery
                    method = $request.HttpMethod
                    timestamp = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ssZ")
                }
                break
            }
        }
        
        # Convert to JSON and send response
        $jsonResponse = ConvertTo-Json -InputObject $responseData -Depth 10 -Compress
        $buffer = [System.Text.Encoding]::UTF8.GetBytes($jsonResponse)
        $response.ContentLength64 = $buffer.Length
        $response.StatusCode = $statusCode
        
        $output = $response.OutputStream
        $output.Write($buffer, 0, $buffer.Length)
        $output.Close()
        
        Write-Host "   ↳ Response: $statusCode $(($jsonResponse.Length) ) bytes" -ForegroundColor Green
    }
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
}
finally {
    $listener.Stop()
    Write-Host "`nServer stopped." -ForegroundColor Yellow
}