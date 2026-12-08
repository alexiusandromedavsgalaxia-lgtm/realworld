# REALWORLD · Dawn of Nations

Simulador de civilizaciones diseñado con una interfaz adaptable a iPad y escritorio.

## Estado actual

Esta carpeta contiene una primera versión jugable del prototipo:

- Fundación de un Estado en el año 1.
- Mapa 2D interactivo con territorio propio, vecino, terreno conocido y niebla de exploración.
- Globo 3D navegable (motor Three.js cargado desde CDN).
- Selección de parcelas, expediciones y reclamación de territorios contiguos.
- Construcción manual de edificios con coste y duración.
- Investigación tecnológica por turnos.
- Economía anual: impuestos, gastos, producción y consumo de alimentos.
- Población, estabilidad, políticas y crónica de acontecimientos.
- Diplomacia inicial con el Principado de Neravia, incluyendo negociación de reconocimiento fronterizo y comercio.
- Guardado local de la partida en el navegador.

## Ejecutar en iPad

1. Publica el contenido de `app/` mediante GitHub Pages o cualquier servidor estático.
2. Abre la URL en Safari en el iPad.
3. Usa Compartir → Añadir a pantalla de inicio para instalar el acceso tipo aplicación.

El mapa 2D funciona sin librerías externas. El globo 3D carga Three.js desde jsDelivr, por lo que requiere conexión a Internet.

## Sobre el archivo IPA

Este repositorio contiene una aplicación web instalable (PWA), no un binario IPA firmado. Generar un IPA nativo requiere un proyecto iOS compilado con Xcode en macOS y firmado con un certificado/perfil de Apple. No se debe presentar una web como si fuera un IPA nativo.

## Estructura

- `index.html`: interfaz y estructura principal.
- `styles.css`: diseño adaptable y estilos.
- `app.js`: simulación, mapa 2D/3D, economía y diplomacia.
- `manifest.webmanifest`: metadatos de instalación PWA.
