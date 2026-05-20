@echo off
REM ============================================================================
REM Stock Insight - 一键安装脚本 (Windows CMD)
REM 用法：scripts\setup.bat
REM ============================================================================
setlocal enabledelayedexpansion

set "ROOT=%~dp0.."
pushd "%ROOT%"

echo ==^> 检查 Python ...
where python >nul 2>nul
if errorlevel 1 (
  echo [ERROR] 未找到 python，请安装 Python ^>= 3.11
  exit /b 1
)
for /f "delims=" %%V in ('python -c "import sys;print(\"%%d.%%d\"%%sys.version_info[:2])"') do set PYV=%%V
echo     Python !PYV!

echo ==^> 检查 Node ...
where node >nul 2>nul
if errorlevel 1 (
  echo [ERROR] 未找到 node，请安装 Node ^>= 18
  exit /b 1
)
for /f "delims=" %%V in ('node -v') do set NODEV=%%V
echo     Node !NODEV!

echo ==^> 创建后端虚拟环境 backend\.venv ...
pushd backend
if not exist ".venv" (
  python -m venv .venv
)
call .venv\Scripts\activate.bat

echo ==^> 安装后端依赖 ...
python -m pip install --upgrade pip --quiet
pip install -r requirements.txt --quiet
call deactivate
popd

echo ==^> 安装前端依赖 ...
pushd frontend
if exist "package-lock.json" (
  call npm ci
) else (
  call npm install
)
popd

if not exist "backend\.env" (
  echo ==^> 复制 .env.example -^> backend\.env
  copy /Y ".env.example" "backend\.env" >nul
  echo !! 请编辑 backend\.env 填入真实密钥后再启动!
) else (
  echo ==^> backend\.env 已存在，跳过
)

if not exist "frontend\.env" (
  copy /Y "frontend\.env.example" "frontend\.env" >nul
)

echo.
echo ==^> 安装完成
echo.
echo 下一步:
echo   1. 编辑 backend\.env 填入 Finnhub / DeepSeek / Supabase 密钥
echo   2. 在 Supabase SQL Editor 执行 supabase\schema.sql
echo   3. 运行 scripts\dev.bat 启动前后端

popd
endlocal
