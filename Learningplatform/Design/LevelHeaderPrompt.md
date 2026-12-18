# Prompt para el agente de diseño — niveles y cabecera

Dibuja piezas nuevas para una app de aprender Swift. El estilo ya existe: los ocho avatares de lobo y gato en `Assets.xcassets`. Copia ese lenguaje, no inventes otro.

## Estilo que hay que repetir

- Ilustración plana, tipo sticker. Trazo grueso azul marino, casi negro azulado. Rellenos sólidos, sin degradado, sin sombra suave, sin textura, sin brillo.
- Hocico y papeles en crema. Ojos de punto. Formas redondas y pocas.
- Paleta cerrada, la de la app: lienzo `#10171B`, rosa `#F92672`, oro `#EECA4E`, lima `#A3D53E`, cian `#6DCEE0`, lavanda `#A6A9EE`, crema `#F4F7F8`.
- Fondo transparente. Sin texto, sin números, sin letras, sin marco circular: el círculo lo pone la app.
- Una sola luz, sin volumen. Si un detalle no se lee a 28 pt, quítalo.

Pasa como referencia `lobo_01_cachorro` y `gato_04_sabio`. El primero fija el trazo y la cara. El segundo fija cuánta ropa y detalle caben en la etapa más vestida. No copies la pose si la pieza no es un retrato.

## 1. Insignias de nivel

Siete cuadrados, 512×512, personaje u objeto centrado, con aire para recortarlas en un círculo de unos 28–36 pt junto a «Nv N» y el nombre del rango. Una insignia por rango. Sirven para el lobo y para el gato, así que no dibujes una especie: dibuja un emblema.

El rango sube cada 150 XP. De nivel 8 en adelante se queda en Maestro, no hace falta una octava imagen.

1. `nivel_01_aprendiz` — 0 XP, nivel 1. Una semilla o un cuaderno cerrado, pequeño, sin adornos. Lima suave.
2. `nivel_02_explorador` — 150 XP, nivel 2. Una brújula sencilla. Acento cian.
3. `nivel_03_programador` — 300 XP, nivel 3. Un par de llaves `{ }` como objeto, no como tipografía. Oro pequeño en el centro.
4. `nivel_04_dev` — 450 XP, nivel 4. Una terminal: rectángulo oscuro con tres puntos (rosa, oro, lima) y una línea crema.
5. `nivel_05_arquitecto` — 600 XP, nivel 5. Un plano doblado con una escuadra. Lavanda.
6. `nivel_06_senior` — 750 XP, nivel 6. Una insignia con un broche de oro, más presencia, mismos trazos.
7. `nivel_07_maestro` — 900 XP, nivel 7. Una capa corta rosa y un broche de oro sobre un libro abierto. Es la más vestida. Las seis anteriores tienen que leerse como el camino hasta aquí.

Al regenerar una, pasa la anterior y describe solo lo que se añade. El grosor del trazo no cambia.

## 2. Cabeceras ilustradas

Tres bandas apaisadas, 1200×480 px. Sustituyen el título con emoji que hoy abre cada mundo. Misma línea, mismos colores, mucho aire. El tercio inferior se queda tranquilo: ahí va el título en texto, no lo dibujes.

En cada banda, un paisaje de pocas formas y, a un lado, sitio libre del tamaño de un círculo para apoyar el avatar. No dibujes al lobo ni al gato: el avatar ya es el personaje y se coloca encima.

1. `header_fundamentos` — Isla Fundamentos, nivel Básico, acento lima `#A3D53E`. Una isla pequeña, una palmera de tres hojas, agua en dos franjas cian. Cálida y fácil.
2. `header_tipos` — Valle de los Tipos, nivel Intermedio, acento cian `#6DCEE0`. Dos colinas, un río, una piedra con una forma geométrica simple (cuadrado y círculo). Más orden que la isla.
3. `header_avanzado` — Bosque Avanzado, acento lavanda `#A6A9EE`. Tres abetos de silueta, un sendero crema y una luciérnaga rosa. Más denso, sin volverse oscuro ni realista.

También una cabecera de curso, más baja, 1200×280 px:

4. `header_curso` — Swift & iOS. Una franja de lienzo con una constelación mínima: un pájaro de sticker, de perfil, trazo marino, pecho crema, ala con una mancha rosa. A la derecha, aire para el título «Swift & iOS». Sin logos reales de Apple.

Exporta PNG con transparencia. Nombres de archivo exactos, en minúsculas y con guion bajo. No añadas variantes, fondos de color ni versiones con texto.
