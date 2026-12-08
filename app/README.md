# REALWORLD

**Juego nativo para iPad · SwiftUI + SceneKit**

El proyecto de aplicación está en [ios/](ios/). No es una web empaquetada: se compila como aplicación iOS nativa.

## Sistemas del juego
- Nueva partida con nombre de nación, capital y forma de gobierno.
- Mundo de 100 regiones, biomas, territorios ocultos, reclamaciones y colonización.
- Cartografía 2D seleccionable y globo 3D táctil con continentes estilizados.
- Economía anual: tesoro, alimentos, población, impuestos, estabilidad e ingresos.
- Consejo de Estado con presupuesto por áreas y reformas.
- Árbol tecnológico con siete proyectos y desbloqueos progresivos.
- Cuatro potencias rivales que desarrollan población, economía, tecnología, ejército y territorios.
- Diplomacia, embajadas, pactos comerciales, alianzas, reconocimiento de fronteras, ruptura de tratados y guerra abstracta por turnos.
- Rutas de comercio internacionales.
- Ejército, reclutamiento, infraestructura, agricultura y exploración.
- Objetivos nacionales, recompensas y crónica mundial.
- Guardado y recuperación local.

## Compilación
GitHub Actions genera el paquete IPA para iPadOS. El archivo se publica como artefacto de la ejecución **Build REALWORLD iPad IPA**.

La compilación automática es **sin firma**. Para instalarla en un iPad hace falta firmarla con una identidad y un perfil de aprovisionamiento válidos de Apple. El proyecto no intenta eludir la gestión MDM de dispositivos escolares.
