@echo off
title CareMind Test Runner
cd /d %~dp0..
node tests/run_all.js
pause

