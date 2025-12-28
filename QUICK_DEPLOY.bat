@echo off
echo =====================================================
echo    LUMO - QUICK BACKEND DEPLOY
echo =====================================================
echo.

echo Bu script backend kurulumunda size yardimci olacak.
echo.
echo GEREKSINIMLER:
echo - Node.js yuklu olmali
echo - Git yuklu olmali
echo - Appwrite hesabi (cloud.appwrite.io)
echo - Railway hesabi (railway.app)
echo.
pause

echo.
echo [1/4] Appwrite SDK yukleniyor...
cd scripts
call npm install node-appwrite
cd ..

echo.
echo [2/4] Signaling server bagimliliklari yukleniyor...
cd signaling_server
call npm install
cd ..

echo.
echo =====================================================
echo    MANUEL ADIMLAR
echo =====================================================
echo.
echo 1. https://cloud.appwrite.io adresine git
echo 2. Yeni proje olustur: "Lumo"
echo 3. Project ID'yi kopyala
echo 4. API Key olustur (tum izinler)
echo.
echo 5. scripts/setup_appwrite.js dosyasini ac
echo 6. PROJECT_ID ve API_KEY degerlerini gir
echo 7. Kaydet ve calistir: node scripts/setup_appwrite.js
echo.
echo 8. https://railway.app adresine git
echo 9. signaling_server klasorunu deploy et
echo 10. URL'i kopyala
echo.
echo 11. .env dosyasini guncelle
echo 12. flutter build appbundle --release
echo.
echo Detayli rehber: BACKEND_DEPLOY.md
echo.
pause
