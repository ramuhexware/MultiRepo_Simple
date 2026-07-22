# Orchestration Script to Launch Loan Application Services
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "RapidX Finance - Multi-Repository System" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

# 1. Build Spring Boot Java Services
Write-Host "`n[1/3] Compiling Credit Evaluation Service..." -ForegroundColor Yellow
mvn -f credit-evaluation-service/pom.xml clean package -DskipTests

Write-Host "`n[2/3] Compiling Core Loan Backend Service..." -ForegroundColor Yellow
mvn -f loan-backend-service/pom.xml clean package -DskipTests

# 2. Start Services Concurrently
Write-Host "`n[3/3] Starting Services..." -ForegroundColor Green

# Start Credit Service (Port 8081)
Write-Host "-> Launching Credit Evaluation Service (Port 8081)..." -ForegroundColor Green
$creditProc = Start-Process -NoNewWindow -FilePath "java" -ArgumentList "-jar", "credit-evaluation-service/target/credit-evaluation-service-0.0.1-SNAPSHOT.jar" -PassThru

# Start Backend Service (Port 8080)
Write-Host "-> Launching Loan Core Backend Service (Port 8080)..." -ForegroundColor Green
$backendProc = Start-Process -NoNewWindow -FilePath "java" -ArgumentList "-jar", "loan-backend-service/target/loan-backend-service-0.0.1-SNAPSHOT.jar" -PassThru

# Start Angular Frontend (Port 4200)
Write-Host "-> Launching Angular Frontend (Port 4200)..." -ForegroundColor Green
$frontendProc = Start-Process -NoNewWindow -FilePath "cmd.exe" -ArgumentList "/c", "npm --prefix loan-frontend start" -PassThru

# Write Shutdown Instructions
Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "All services launched successfully!" -ForegroundColor Green
Write-Host "  - Angular Frontend: http://localhost:4200" -ForegroundColor White
Write-Host "  - Core Backend:     http://localhost:8080" -ForegroundColor White
Write-Host "  - Credit Service:   http://localhost:8081" -ForegroundColor White
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Press Ctrl+C in this console or run the following command to stop the backend processes:" -ForegroundColor Yellow
Write-Host "Stop-Process -Id $($creditProc.Id), $($backendProc.Id), $($frontendProc.Id)" -ForegroundColor Magenta
Write-Host "==========================================" -ForegroundColor Cyan

# Wait for Ctrl+C or manual close (blocking loop so it keeps stdout active)
try {
    while ($true) {
        Start-Sleep -Seconds 2
    }
}
finally {
    Write-Host "`nStopping services..." -ForegroundColor Red
    Stop-Process -Id $creditProc.Id -ErrorAction SilentlyContinue
    Stop-Process -Id $backendProc.Id -ErrorAction SilentlyContinue
    Stop-Process -Id $frontendProc.Id -ErrorAction SilentlyContinue
    Write-Host "Shutdown complete." -ForegroundColor Red
}
