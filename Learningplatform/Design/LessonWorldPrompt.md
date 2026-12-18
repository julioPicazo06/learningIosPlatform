# Prompt para el agente de diseño — iconos de lección y mundos nuevos

Dibuja piezas para una app de aprender Swift. El estilo ya existe: avatares `lobo_01_cachorro` y `gato_04_sabio`, insignias `nivel_01_aprendiz` … `nivel_07_maestro`, y cabeceras `header_fundamentos`, `header_tipos`, `header_avanzado`, `header_curso`. Copia ese lenguaje. No inventes otro.

Estas imágenes sustituyen el número del mapa de lecciones. Cada nodo es un círculo de unos 62–74 pt. El título va debajo, en texto de la app: no lo dibujes.

## Estilo

- Ilustración plana, tipo sticker. Trazo grueso azul marino, casi negro azulado. Rellenos sólidos. Sin degradado, sin sombra suave, sin textura, sin brillo, sin volumen.
- Paleta cerrada: lienzo `#10171B`, rosa `#F92672`, oro `#EECA4E`, lima `#A3D53E`, cian `#6DCEE0`, lavanda `#A6A9EE`, naranja `#EE7F17`, ladrillo `#D54A36`, crema `#F4F7F8`.
- Fondo transparente. Sin texto, sin números, sin letras, sin logo de Apple, sin marco circular: el círculo lo pone la app.
- No dibujes al lobo ni al gato. El avatar ya es el personaje.
- Una sola idea por pieza. Si no se lee a 28 pt, quítalo.
- Pasa como referencia `header_fundamentos` y `nivel_03_programador`. El primero fija el paisaje. El segundo fija un objeto suelto.

Exporta PNG con transparencia. Nombres exactos, en minúsculas y con guion bajo. No añadas variantes, fondos de color ni versiones con texto.

## 1. Iconos de lección

66 cuadrados, 512×512. Un objeto centrado, con un margen transparente de unos 12% para que el círculo no corte el trazo. El color dominante es el del mundo, pero puedes usar un segundo color de la paleta si ayuda a distinguirlo del vecino.

Son 66, más de las 50 pedidas, porque el temario Swift completo tiene esas lecciones. De momento solo importan el título y el objeto: el texto de cada lección se escribe después.

### Isla Fundamentos — lima `#A3D53E`

1. `leccion_vars` — Variables y constantes: let vs var. Una cajita cerrada con un candado pequeño y, al lado, una cajita igual con la tapa abierta.
2. `leccion_tipos` — Tipos básicos y Strings. Cuatro fichas minúsculas en fila: un punto, una onda, un cuadrado y una comilla. Sin letras.
3. `leccion_opcionales` — Opcionales: la caja que puede estar vacía. Una caja crema abierta, a veces con una bola lima dentro. Dibuja la versión con la bola.
4. `leccion_flujo` — Control de flujo. Un camino que se parte en dos flechas redondas, una lima y una rosa.
5. `leccion_funciones` — Funciones y closures. Una flecha que entra en un óvalo y otra que sale. El óvalo es cian.
6. `leccion_colecciones` — Colecciones. Tres fichas apiladas, una bolsa con un lazo y un aro. Tres objetos, un grupo.

### Valle de los Tipos — cian `#6DCEE0`

7. `leccion_structclass` — Struct vs Class. Dos copias de una pelota separadas, y un hilo que une otras dos. La pelota suelta es el struct; el hilo es la clase.
8. `leccion_enums` — Enums con valores asociados. Un semáforo de tres luces (rosa, oro, lima), solo una encendida.
9. `leccion_protocolos` — Protocolos y extensiones. Un sello redondo y una pieza que encaja en él, como una ficha de puzzle.
10. `leccion_genericos` — Genéricos. Una caja con un hueco en forma de estrella, y la estrella al lado, lista para entrar. Sirve para cualquier forma.
11. `leccion_errores` — throws, try, catch, Result. Un sobre cerrado con una cinta rosa y una mano de sticker que lo recibe. Sin letras.

### Bosque Avanzado — lavanda `#A6A9EE`

12. `leccion_arc` — ARC. Un perro de sticker muy simple y tres hilos: dos fuertes y uno fino. Cuando los fuertes se sueltan, el perro se va. Dibuja al perro con los tres hilos.
13. `leccion_codable` — Codable. Una ficha que se dobla y se convierte en un bloque de llaves, dibujado como objeto, no como tipografía.
14. `leccion_async` — async/await. Dos caminos paralelos que se juntan en una sola flecha al final.
15. `leccion_actors` — Actors y MainActor. Una caseta con una sola puerta y una cola de dos fichas. Entra una cada vez.
16. `leccion_combine` — Combine. Un grifo del que salen tres gotas en fila, como un chorro de valores.
17. `leccion_wrappers` — Property wrappers y macros. Un regalo con un lazo: la caja es el wrapper, el contenido no se ve.

### Swift Profundo — oro `#EECA4E`

18. `leccion_opaque` — some vs any. Una puerta de cristal (se ve la forma de dentro) y una cortina (solo se ve la silueta). Las dos, lado a lado.
19. `leccion_pat` — Protocolos con associated types. Un enchufe y tres clavijas distintas, solo una conectada.
20. `leccion_keypaths` — KeyPaths. Una llave antigua señalando una ventana concreta de una casa de tres ventanas.
21. `leccion_builders` — Result builders. Una pila de ladrillos crema que se arma sola, con una varita corta rosa.
22. `leccion_cow` — Copy-on-Write. Dos hojas que comparten el mismo tallo hasta que una se separa. Dibuja el momento de la copia.
23. `leccion_taskgroup` — TaskGroup. Un nido con tres huevos y una flecha que los recoge todos.
24. `leccion_swift6` — Swift 6 y Sendable. Un escudo sencillo con una marca de verificación hecha de trazo, no de letra.

### Ciudad UI — rosa `#F92672`

25. `leccion_swiftui` — SwiftUI: vistas y modificadores. Un rectángulo redondo con una esquina doblada, como una tarjeta de interfaz. Sin texto.
26. `leccion_estado` — Estado en SwiftUI. Un interruptor de palanca, en posición encendida, color lima.
27. `leccion_uikit` — UIKit. Un marco de ventana con una barra arriba y un botón redondo abajo. Genérico, no un iPhone con logo.
28. `leccion_navegacion` — Listas y navegación. Tres filas cortas y una flecha a la derecha.
29. `leccion_persistencia` — Persistencia. Un cajón entreabierto con una ficha guardada dentro.

### SwiftUI Maestro — cian y crema

30. `leccion_modifiers` — ViewModifiers. Una tarjeta y tres sellos pequeños (lima, oro, rosa) que se le pueden pegar.
31. `leccion_animaciones` — Animaciones. Un muelle visto de lado y una pelota a media altura.
32. `leccion_layout` — Layout. Una regla y dos rectángulos alineados a la misma base.
33. `leccion_rendimiento` — Identidad y diffing. Dos fichas casi iguales y una lupa sobre la diferencia, marcada con un punto rosa.
34. `leccion_router` — Router y NavigationPath. Un mapa mínimo con tres puntos unidos por un camino.
35. `leccion_observation` — @Observable. Un ojo de sticker, simple, mirando una ficha. Sin pestañas de más.

### Torre de Arquitecturas — naranja `#EE7F17`

36. `leccion_porque` — Por qué importa la arquitectura. Una casa de tres bloques separados, a punto de encajar.
37. `leccion_mvc` — MVC. Tres cajas en triángulo, unidas por flechas cortas. Sin letras.
38. `leccion_mvvm` — MVVM. Las mismas tres cajas y un espejo pequeño entre la vista y el modelo.
39. `leccion_mmvc` — MMVC. Cuatro cajas en fila: dato, traducción, pintura, conexión. La tercera es crema, las otras naranja.
40. `leccion_mvp` — MVP. Un atril frente a una pantalla. El atril es el que manda.
41. `leccion_viper` — VIPER. Cinco anillos enlazados en círculo, como una cadena corta.
42. `leccion_clean` — Clean Architecture. Tres aros concéntricos. La flecha solo apunta hacia el centro.
43. `leccion_tca` — Redux / TCA. Una flecha en círculo, de un solo sentido, alrededor de un punto.
44. `leccion_elige` — Qué arquitectura elijo. Una brújula sobre tres caminos muy cortos.

### Arquitectura Pro — ladrillo `#D54A36`

45. `leccion_coordinator` — Coordinator. Un poste de señales con tres flechas. El poste no es la pantalla.
46. `leccion_patrones` — Patrones de diseño. Tres herramientas en un cinturón: llave, engrane y gancho.
47. `leccion_modular` — Módulos con SPM. Tres cajas con asa, separadas, del mismo tamaño.
48. `leccion_offline` — Repository y offline-first. Una nube y un cajón. Una flecha va de la nube al cajón.
49. `leccion_red_pro` — Networking profesional. Un tubo con una válvula y una flecha que vuelve a intentar el paso.
50. `leccion_seguridad` — Seguridad móvil. Un candado cerrado, grueso, crema y ladrillo.
51. `leccion_observabilidad` — Logging y feature flags. Un farol y una banderita pequeña. Sin texto en la bandera.
52. `leccion_combo` — Clean + MMVC. La torre de tres aros con una fila de cuatro fichas en la base.

### Bazar de Librerías — cian y oro

53. `leccion_gestores` — SPM, CocoaPods, Carthage. Tres cajas de distinto cierre: lazo, cinta y hebilla. No pongas marcas reales.
54. `leccion_red` — URLSession y Alamofire. Un globo mínimo y una flecha de ida y vuelta.
55. `leccion_ui_libs` — Kingfisher, SnapKit, Lottie. Una foto con marco, una escuadra y una estrella en movimiento. Tres objetos juntos.
56. `leccion_reactivo` — RxSwift vs Combine. Dos grifos iguales, uno con gotas sueltas y otro con un chorro. Misma idea, dos estilos.
57. `leccion_di` — Inyección de dependencias. Una jeringa de juguete, redonda, vertiendo en una taza. Sin aguja realista.
58. `leccion_backend` — Backend y bases de datos. Un cilindro de base de datos, muy simple, con una puerta pequeña.

### Laboratorio de Calidad — rosa `#F92672`

59. `leccion_testing` — XCTest y Swift Testing. Un matraz y una marca de verificación hecha con trazo.
60. `leccion_mocks` — Mocks, stubs y AAA. Una máscara de teatro sencilla junto a una ficha verdadera. Se parecen, no son la misma.
61. `leccion_herramientas` — Calidad y rendimiento. Un velocímetro de medio círculo, aguja en oro.
62. `leccion_cicd` — CI/CD y App Store. Una cinta transportadora de tres rodillos y una caja al final. Sin logo de tienda.

### Proyecto Final: TareasPro — rosa y lima

63. `leccion_p_plan` — Diseña antes de programar. Un plano enrollado y un lápiz crema.
64. `leccion_p_dominio` — Dominio y datos. Una semilla dentro de un círculo, como el núcleo.
65. `leccion_p_ui` — Presentación MMVC. Una pantalla de tarjeta con tres filas, sin letras, y un marco crema.
66. `leccion_p_release` — Tests, calidad y release. Una caja con un sello de lacre rosa, lista para salir.

Al regenerar una, pasa la anterior del mismo mundo y describe solo el objeto nuevo. El grosor del trazo no cambia de una a otra.

## 2. Cabeceras de mundos que faltan

Las tres primeras ya están hechas. No las vuelvas a dibujar. Úsalas de referencia de encuadre:

- `header_fundamentos` — isla, palmera, agua. Lima.
- `header_tipos` — valle, río, piedra. Cian.
- `header_avanzado` — bosque, sendero, luciérnaga. Lavanda.

Cada cabecera nueva es una banda de 1200×480 px. El dibujo vive a la izquierda y su base queda cerca del 64% de la altura: debajo de eso, transparente, porque la app apoya el dibujo en el borde inferior del header. A la derecha, aire vacío. Sin texto. Sin lobo ni gato. Sin números.

1. `header_profundo` — Swift Profundo, oro `#EECA4E`. Un pozo redondo visto de tres cuartos, agua oro, una lupa apoyada en el borde. Pocas formas.
2. `header_ui` — Ciudad UI, rosa `#F92672`. Tres edificios de altura distinta, ventanas en cuadrícula crema, un teléfono genérico recostado. No es un dispositivo real.
3. `header_swiftui_pro` — SwiftUI Maestro, cian `#6DCEE0`. Un caballete con un lienzo y tres formas sueltas (círculo, cápsula, rectángulo redondo) como si armaran una pantalla.
4. `header_arquitecturas` — Torre de Arquitecturas, naranja `#EE7F17`. Una torre de tres bloques con un arco en la base y una banderita sin dibujo.
5. `header_arq_pro` — Arquitectura Pro, ladrillo `#D54A36`. La misma torre, con un andamio de dos palos y un plano abierto a un lado.
6. `header_librerias` — Bazar de Librerías, cian y oro. Un puesto de mercado con toldo y tres cajas. Sin letrero.
7. `header_calidad` — Laboratorio de Calidad, rosa `#F92672`. Una mesa baja, un matraz y una ficha con tres puntos. Sin letras.
8. `header_proyecto` — Proyecto Final, rosa `#F92672` y lima `#A3D53E`. Un cohete de sticker, ventana crema, llama lima. Despega hacia la derecha, con aire delante.

Puedes entregarlas en tandas de diez iconos. El nombre del archivo tiene que coincidir con la lista: la app busca `leccion_` más el id de la lección, con los guiones cambiados por guion bajo.
