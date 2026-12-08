# REALWORLD · juego nativo para iPad

El proyecto iOS nativo está en `app/ios`. La carpeta `app/` también conserva los antiguos recursos web, pero **el IPA se construye desde el código Swift nativo**, no desde la PWA.

## Contenido jugable
- Configuración inicial de país, capital y gobierno.
- Mapa 2D interactivo con 25 regiones, niebla de exploración, biomas, control territorial y reclamaciones.
- Vista de globo 3D SceneKit con regiones conocidas y cámara táctil.
- Economía anual: tesoro, alimentos, población, ingresos, estabilidad e inversión.
- Construcción, agricultura, exploración, colonización e investigación.
- Cuatro países rivales con decisiones autónomas por turnos.
- Diplomacia: embajadas, pactos comerciales, no agresión y guerra.
- Ejército, reclutamiento, consecuencias y crónica de acontecimientos.
- Guardado y carga local.

## Compilar
GitHub Actions compila el proyecto en un runner macOS:
1. Abre la pestaña Actions.
2. Selecciona **Build REALWORLD iPad IPA**.
3. Descarga el artifact `REALWORLD-iPad-unsigned-IPA`.

El workflow produce un IPA **sin firma**. Es un paquete IPA real generado desde una app iOS nativa, pero no se puede instalar directamente en un iPad hasta firmarlo con un certificado y perfil de aprovisionamiento válidos de Apple. No se incluyen credenciales ni se intenta eludir la gestión MDM del dispositivo.
