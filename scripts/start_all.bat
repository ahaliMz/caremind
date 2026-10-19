@echo off
title CareMind All Services Launcher
echo ==============================================================================
echo                      CareMind AI Care Assistant Launcher                     
echo ==============================================================================
echo.

echo [1/3] Checking MySQL Database (Port 3306)...
powershell -Command "$c = Test-NetConnection -ComputerName 127.0.0.1 -Port 3306 -WarningAction SilentlyContinue; if ($c.TcpTestSucceeded) { Write-Host 'MySQL is running!' -ForegroundColor Green } else { Write-Host 'Starting XAMPP MySQL...' -ForegroundColor Yellow; Start-Process 'C:\xampp\mysql\bin\mysqld.exe' -ArgumentList '--defaults-file=C:\xampp\mysql\bin\my.ini','--console' -WindowStyle Hidden; Start-Sleep -Seconds 3 }"

echo [2/3] Starting Python AI Engine (Port 5050)...
start "CareMind AI Engine :5050" cmd /k "cd /d %~dp0..\ai_engine && py -u app.py"

echo [3/3] Starting Express API Server (Port 4000)...
start "CareMind API Server :4000" cmd /k "cd /d %~dp0..\server && npm run dev"

echo.
echo ==============================================================================
echo                       Demo Accounts for Defense / Testing                     
echo ==============================================================================
echo   Role       Email                    Password       Notes
echo  -----------------------------------------------------------------------------
echo   Elderly    rahim@caremind.app       password123    Voice/Text Q&A, Medicines, SOS
echo   Caregiver  nira@caremind.app        password123    Dashboard, Summary, Alerts
echo   Doctor     dr.kamal@caremind.app    password123    7-Day Adherence, Notes
echo   Admin      admin@caremind.app       password123    Users, Audit Logs, Templates
echo ==============================================================================
echo.
echo All services launched! You can now start the Flutter app or run tests.
echo.
pause
