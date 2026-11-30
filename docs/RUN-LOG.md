# RUN-LOG — jhon-mobile-release-lab

Registro de la ejecución del plan de `CLAUDE.md` (Claude Code en el Mac de John).

| Hora | Paso | Qué se hizo | Resultado |
|---|---|---|---|
| 2026-11-29 23:11 | 0 | `git config user.name` en el repo → `John Vega` (includeIf OK) | OK |
| 2026-11-29 23:11 | 0 | `mkdir -p .github/workflows && mv ci/mobile-release.yml .github/workflows/ && rmdir ci` | OK, workflow instalado |
| 2026-11-29 23:11 | — | `caffeinate -i` en segundo plano | Bloqueado: requiere aprobación de permisos en esta sesión |
| 2026-11-29 23:11 | 1 | Leer `tools/publicar-repo-lab.sh` antes de ejecutarlo | Bloqueado: la sesión no tiene permiso de lectura fuera del repo; se ejecutó tal cual indica el plan |
| 2026-11-29 23:12 | 1 | `bash ../../tools/publicar-repo-lab.sh ...` | OK: repo público en https://github.com/johnvega-cloud/jhon-mobile-release-lab, commit inicial `cf2a51a` por John Vega (noreply) |
| 2026-11-29 23:12 | 2 | `bash scripts/setup-signing.sh` | FALLÓ: `/usr/bin/keytool` es el stub de macOS ("Unable to locate a Java Runtime"); el script solo comprobaba `command -v keytool` |
| 2026-11-29 23:13 | 2 | Arreglo en `scripts/setup-signing.sh`: comprueba que keytool de verdad ejecute, busca JDK (Android Studio JBR, java_home, Homebrew) y si no hay ninguno genera la upload key con openssl como PKCS12 (RSA 4096, 10000 días, alias `upload`; contraseña por variable de entorno, nunca en argv). AGP/apksigner leen PKCS12 aunque la extensión sea `.jks` | OK |
| 2026-11-29 23:13 | 2 | Reejecución | OK: llave en `~/.lab-signing/jhon-mobile-release-lab/upload.jks`, contraseña en el Llavero, 4 secrets (`UPLOAD_KEYSTORE_B64`, `KEYSTORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS`) en GitHub. SHA-256 cert: `2E:AE:A3:F6:...:0E:28` |
| 2026-11-29 23:14 | 3 | `bash scripts/setup-repo-protection.sh` | OK: environment `internal-testing` con revisor johnvega-cloud; main protegida (PR + check `verify (ticket + tests + lint)`, strict) |
