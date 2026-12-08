# REALWORLD para iPad (iOS nativo)

Proyecto SwiftUI nativo con:
- Mapa táctil 2D de regiones explorables.
- Globo 3D nativo mediante SceneKit, con rotación y control de cámara.
- Economía por turnos, población, expediciones, construcción, investigación y diplomacia inicial.
- Interfaz adaptada a iPad.

## Generar el IPA en GitHub

El workflow `.github/workflows/ios-ipa.yml` usa un runner **macOS** de GitHub Actions, instala XcodeGen, genera el proyecto Xcode, compila para iOS y publica `REALWORLD-unsigned.ipa` como artifact.

1. Abre Actions en GitHub.
2. Ejecuta **Build REALWORLD iOS IPA** con Run workflow o espera a que se ejecute al subir cambios.
3. Descarga el artifact `REALWORLD-unsigned-IPA`.

**Firma:** este workflow genera un IPA sin firmar. Sirve como paquete de compilación, pero iPadOS no permitirá instalarlo directamente. Para un IPA instalable en un iPad real hace falta firma de distribución/desarrollo de Apple y perfil de aprovisionamiento asociado al dispositivo. Esos secretos se pueden añadir después sin publicar certificados en el repositorio.

## Abrir en Xcode localmente

Instala XcodeGen y ejecuta:
```sh
cd app-ios
xcodegen generate
open REALWORLD.xcodeproj
```
