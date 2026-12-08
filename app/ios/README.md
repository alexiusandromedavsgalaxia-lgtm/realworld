# REALWORLD · juego nativo para iPad

Aplicación iPadOS nativa construida con SwiftUI y SceneKit. El código de la app está en `Sources/`; el IPA se genera desde ese proyecto.

## Sistemas de juego
- Nueva partida con país, capital y forma de gobierno configurables.
- Mundo de 100 regiones, biomas, niebla de exploración y cuatro potencias rivales.
- Mapa 2D desplazable con selección de territorios.
- Globo 3D táctil con continentes estilizados y selección de regiones.
- Economía anual: tesoro, alimentos, población, impuestos, estabilidad e ingresos.
- Consejo de Estado, presupuesto nacional y reformas.
- Árbol tecnológico de siete proyectos con requisitos y desbloqueos.
- Exploración, reclamaciones, colonización, construcción y agricultura.
- Diplomacia: embajadas, pactos comerciales, no agresión, alianzas y ruptura de tratados.
- Reconocimiento internacional de fronteras y soberanía.
- Naciones rivales con decisiones autónomas de exploración, colonización, investigación, ejército y diplomacia.
- Comercio internacional, objetivos nacionales, recompensas y crónica.
- Guardado y recuperación local.

## Compilación
El workflow **Build REALWORLD iPad IPA** compila el proyecto con Xcode en GitHub Actions y publica el archivo `app/REALWORLD.ipa`, además del artefacto descargable.

El IPA automático es **sin firma**. Para instalarlo directamente en un iPad hace falta una firma y un perfil de aprovisionamiento válidos de Apple. No se incluyen credenciales ni se intenta eludir la gestión MDM de dispositivos escolares.
