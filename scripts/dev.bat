@echo off
REM ============================================================================
REM Stock Insight - 一键并行启动前后端 (Windows CMD)
REM 用法：scripts\dev.bat
REM 会打开两个新的 cmd 窗口分别运行前后端
REM ============================================================================
setlocal

set "ROOT=%~dp0.."
pushd "%ROOT%"

if not exist "backend\.venv" (
  echo [ERROR] 未找到 backend\.venv，请先运行 scripts\setup.bat
  exit /b 1
)
if not exist "frontend\node_modules" (
  echo [ERROR] 未找到 frontend\node_modules，请先运行 scripts\setup.bat
  exit /b 1
)
if not exist "backend\.env" (
  echo [ERROR] 未找到 backend\.env，请先复制 .env.example 并填入密钥
  exit /b 1
)

echo ==^> 启动后端窗口 (FastAPI on :8000) ...
start "stock-insight-backend" cmd /k "cd /d %ROOT%\backend && call .venv\Scripts\activate.bat && uvicorn app.main:app --reload --port 8000"

echo ==^> 启动前端窗口 (Vite on :5173) ...
start "stock-insight-frontend" cmd /k "cd /d %ROOT%\frontend && npm run dev"

echo.
echo ==^> 已启动
echo     后端: http://localhost:8000  (Swagger: /docs)
echo     前端: http://localhost:5173
echo   关闭对应窗口即可停止进程

popd
endlocal
