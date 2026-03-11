@echo off
echo [1/3] Building Flutter Web...
call flutter build web --base-href "/app/"

echo [2/3] Cleaning up public/app...
if exist public\app rmdir /s /q public\app
mkdir public\app

echo [3/3] Copying files to public/app...
xcopy /e /y /i build\web public\app

echo Done! Ready for Firebase Deploy.