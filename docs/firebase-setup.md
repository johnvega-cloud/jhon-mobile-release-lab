# Firebase App Distribution (paso 4 del pipeline)

Es opcional: sin estos secrets el pipeline completo funciona y el paso 4 solo
avisa con un *warning* que la distribución se saltó. Con ellos, cada release
aprobado llega como notificación a tu email y lo instalas en el teléfono o en
el emulador. Tarda unos 10 minutos y es gratis.

Necesitas tu cuenta de Google en el navegador. Claude Code no puede iniciar
sesión por ti.

## 1. Proyecto y app
1. Ve a https://console.firebase.google.com → **Create a project** → nombre `jhon-mobile-release-lab` (puedes desactivar Google Analytics).
2. En el proyecto: **Add app → Android** → package name: `com.johnvega.therapylab` → **Register app**. Salta la descarga de `google-services.json`, el lab no la usa.
3. Copia el **App ID** (formato `1:1234567890:android:abc123...`): está en Project settings → General → Your apps.

## 2. Testers
4. Menú **Release & Monitor → App Distribution → Get started**.
5. Pestaña **Testers & Groups → Add group** → alias exacto: `testers` → añade tu email.

## 3. Cuenta de servicio (la credencial del pipeline)
6. Project settings → **Service accounts** → **Manage service account permissions** (abre Google Cloud).
7. **Create service account** → nombre `github-app-distribution` → rol **Firebase App Distribution Admin** → Done.
8. Entra a la cuenta → **Keys → Add key → JSON**. Se descarga un archivo `.json`. Es un secreto: no lo subas al repo.

## 4. Secrets en GitHub (desde la carpeta del repo)
```bash
source scripts/lib.sh && load_token
gh secret set FIREBASE_APP_ID --repo "$REPO" --body "1:XXXXXXXX:android:XXXXXXXX"
gh secret set FIREBASE_SA_JSON --repo "$REPO" < ~/Downloads/<archivo-descargado>.json
rm ~/Downloads/<archivo-descargado>.json     # ya está en GitHub Secrets
```

## 5. Probar
```bash
gh workflow run mobile-release.yml --repo "$REPO" --ref main
```
Aprueba el despliegue en la pestaña Actions (botón **Review deployments**).
Te llega un email de Firebase → instala la app *Firebase App Tester* → instala
Therapy Lab. Si tu teléfono es iPhone, hazlo en el emulador de Android Studio.
