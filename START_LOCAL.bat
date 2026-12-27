@echo off
title COMMUTE IQ (Axiom) - Localhost Server
echo ============================================
echo   COMMUTE IQ - Flutter + Pure Dart Backend
echo ============================================
echo.
if not exist "%~dp0frontend\build\web\index.html" (
  echo Building Flutter web frontend for the first time...
  pushd "%~dp0frontend"
  call flutter build web --base-href /
  popd
)
echo Starting Dart backend on http://localhost:8080 ...
start "" "http://localhost:8080"
pushd "%~dp0backend"
call dart run bin/server.dart
popd
pause
