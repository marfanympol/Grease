# Addon de la grasa

Addon para **WoW Forever** (interfaz 16001): planifica la reputación de la Azeroth Commerce Authority, la subida de profesiones y los flips entre la casa de subastas neutral y la de tu facción. Los precios salen de sus **propios escaneos de la casa de subastas**; **TradeSkillMaster** es opcional y se usa de respaldo.

## Instalación

1. Copia la carpeta `AddonDeLaGrasa` en `World of Warcraft/_forever_/Interface/AddOns/`.
2. Abre una casa de subastas: el addon la lee sola (como mucho una vez cada 15 minutos, el límite del juego). TradeSkillMaster es opcional: si está instalado, se usa cuando no hay un escaneo reciente y para los datos de la región.
3. En el juego: clic en el botón del minimapa (se puede arrastrar alrededor del borde y ocultar en Ajustes) o `/grasa`.

TomTom es opcional: si está instalado, la pestaña Ruta puede enviarle los puntos.

## Secciones

La ventana tiene una barra lateral con cuatro secciones: **Comercio** (todo lo de la Azeroth Commerce Authority, con sus cuatro pestañas), **Profesiones**, **Mercado** y **Ajustes**.

### Profesiones

Elige una profesión a la izquierda (se lee tu nivel actual) y hasta qué umbral quieres subir: 75, 150, 225 o 300. Encima de los pasos y de la lista de la compra puedes apuntar a cualquier otro nivel (es el mismo objetivo para las dos vistas): escríbelo en la casilla **Subir hasta**, arrastra la barra (o usa la rueda del ratón sobre ella) o usa -/+ (con Mayús, de 10 en 10). La lista, los pasos y el coste se recalculan para ese nivel.

- **Pasos**: qué receta fabricar en cada tramo de nivel, cuántas veces, cuánto cuesta cada una y el acumulado. Incluye recordatorios para entrenar el siguiente rango y avisa de las recetas que no da el instructor. Debajo de cada paso se ve lo que pide aparte de materiales: el vendedor de la receta (y el Favor del mercader que cuesta), si la receta tiene tiempo de espera, y las herramientas o el yunque y la forja que pide el juego (se leen al abrir la ventana de la profesión).
- **Cómo conseguir cada receta**: el primer paso que usa una receta que aún no conoces dice la mejor (o la única) forma de conseguirla: el instructor (con quién, dónde y cuánto cuesta), el vendedor o la casa de subastas (la más barata de las dos), un vendedor de Favor del mercader, una misión o quién la suelta. Si ya la llevas en las bolsas, lo dice.
- **Detalles de un paso** (clic en el paso): qué necesita, de dónde sale la receta (vendedor, misión, botín, objeto), los PNJ a los que ir con sus coordenadas, un botón **Marcar** que pone un punto en el mapa (con TomTom si lo tienes) y enlaces a Wowhead para copiar. Debajo, **otras recetas para esos mismos puntos**, de la más barata a la más cara, con lo que costaría cada una y hasta dónde llega; **Usar** fija esa receta en ese tramo y el resto del plan se recalcula alrededor. **Volver al más barato** deshace tus elecciones. En los pasos de entrenar, la lista son los instructores de tu facción con sus coordenadas.
- **Lista de la compra**: todos los materiales del plan, lo que ya tienes, lo que falta, su precio y un botón para comprarlos. Los materiales que se fabrican por el camino tienen su propia fila debajo de aquello de lo que se hacen; si ya tienes el objeto fabricado, sus materiales salen tachados. Las recetas que hay que comprar en la subasta también salen en la lista y desaparecen en cuanto las aprendes. Las que vende un PNJ también salen, con su precio y el vendedor al que ir. **Comprar todo** (a la derecha de la barra del objetivo) abre la ventana de compra con todo lo que falta, los más caros primero y de 6 en 6 (pasa de página con < > o la rueda del ratón); cada compra sigue siendo dos clics, y cada línea solo pide lo que aún no tienes.
- **Aprender**: todos los rangos y recetas que le faltan a tu plan, con el PNJ más cercano que los enseña o vende (zona, coordenadas y tiempo de viaje). Clic para marcarlo en el mapa.
- **Ruta**: todas las profesiones del personaje a la vez (con el interruptor de personaje). Junta los recados de todas — materiales en la casa de subastas, materiales de vendedor de suministros, recetas de vendedor e instructores (rangos como Artesano y recetas) — y evita volver dos veces al mismo sitio: primero se compran los materiales, y lo que hay que fabricar entre una lección y la siguiente se fabrica junto al instructor («fabrica hasta 290»), así basta una visita. Solo planea otro viaje cuando un rango hay que ganarlo en otro lugar a mitad de camino (una misión) o ningún instructor lo enseña todo, y antes te dice hasta qué habilidad fabricar. En cada viaje elige qué instructor, vendedor o capital visitar y en qué orden, desde donde estás, con tus rutas de vuelo conocidas, barcos y zepelines. Clic en una parada para marcarla en el mapa; **Viaje a TomTom** envía las paradas del próximo viaje; **Comprar todo** abre la ventana de compra con lo de la subasta de todas las profesiones; **Recalcular** la rehace desde donde estás. La posición de la casa de subastas de cada capital es aproximada.

Opciones (en el desplegable **Opciones**, junto al título de la página):

- **Coste más bajo / Coste - valor de venta**: el plan más barato, o el que más recupera vendiendo lo fabricado.
- **Oro máximo** (solo con Coste - valor de venta): lo más que el plan puede pedirte gastar antes de vender nada. Si el plan que más recupera pide más, el addon cuenta cada vez menos las ventas hasta que quepa; si ni el más barato cabe, lo avisa en rojo.
- **Bloquear plan**: mantiene las recetas del plan actual aunque cambien los precios o lo que llevas. Sin bloquear, el plan que seguías tampoco cambia salvo que aparezca uno claramente más barato.
- **Desencantar** (Encantamiento): añade pasos de comprar equipo verde y azul barato en la subasta y desencantarlo, por franjas de nivel de objeto, para subir habilidad y conseguir los materiales de los encantamientos siguientes.
- **Recetas con tiempo de espera** (desactivado por defecto): la tela lunar (cada 4 días), las transmutaciones (cada 47 h) y las esencias (cada 23 h) solo se pueden fabricar una vez por espera, así que el plan no las usa salvo que nada más dé habilidad o que las elijas tú. Si las usa, el paso dice cuántos días tarda como mínimo.

El interruptor **Mi personaje** (activado por defecto) recalcula el plan con tu personaje real:

- empieza en tu habilidad actual;
- se para en el rango que tu nivel te deja entrenar (Oficial nivel 10, Experto 20, Artesano 35);
- usa primero lo que ya llevas en las bolsas y lo que compraste en la casa de subastas que aún espera en el correo (el banco y el resto del correo no cuentan), y prefiere recetas cuyos materiales ya tienes;
- las recetas que tengas en las bolsas cuentan como gratis.

Lo comprado en la casa de subastas (con el botón Comprar del addon o con la ventana normal del juego) se apunta hasta que lo recoges del correo: en la columna Tienes sale aparte con un + en naranja, debajo de la lista hay un recordatorio "Correo por recoger", y al cerrar la casa de subastas se avisa en el chat. Al sacar las cosas del buzón, el addon lo vuelve a contar solo. Cuando ya tienes todo lo de la lista (en las bolsas o esperando en el correo), el resumen lo marca con **[Todo comprado]** y sale un aviso en el chat y en verde en el centro de la pantalla, una vez, aunque tengas la ventana del addon cerrada. Lo que haya en el banco o en otro correo sale en el tooltip de cada material, pero no se descuenta: hay que llevarlo encima. Desactívalo para planificar desde cualquier nivel a precio de mercado.

**Varias profesiones a la vez.** Si subes más de una profesión con los mismos materiales, cada lista de la compra reserva lo suyo en el orden de la lista de profesiones de la izquierda: una profesión solo cuenta lo que dejan las de arriba (el tooltip de cada material dice cuánto se reserva y para cuál). Una lista deja de reservar cuando su profesión llega al objetivo o si no la abres en 14 días. Cada personaje lleva sus bolsas, sus compras y su correo por separado.

Cubre Alquimia, Herrería, Encantamiento, Ingeniería, Peletería, Sastrería, Cocina y Primeros auxilios. Las herramientas que hay que llevar en las bolsas (la vara rúnica de cada encantamiento, la Piedra filosofal de las transmutaciones, el Martillo de herrero, la Llave arcoluz de Ingeniería...) y las estaciones que colocas tú con su plano (Fermentador, Telar, Rueca, Máquina de coser, Bastidor de curtir, Horno de hierro, Laboratorio de alquimia, Forja maestra) entran en el plan como un paso propio antes del primero que las necesita, salvo que ya las tengas: fabricadas si tu habilidad llega (con sus materiales en la lista de la compra y dónde conseguir la receta) o compradas si no. Su coste también cuenta al elegir entre recetas. Qué herramienta pide cada receta sale de las ventanas de profesión del propio juego (todas las profesiones salvo Ingeniería, que se aprende al abrir su ventana una vez), y los tiempos de espera se leen de la descripción de cada receta al abrir la ventana. Los colores de subida al desencantar no están publicados: cada franja de equipo empieza en naranja y pasa a amarillo, verde y gris 19, 39 y 59 puntos por encima de la habilidad que pedía en Classic (una estimación a partir de la guía de Wowhead para Forever).

**Datos reales del juego.** Abre la ventana de tu profesión y la del instructor: el addon lee de ahí cada receta (materiales, lo que fabrica, el nivel en que se vuelve gris, si ya la conoces, lo que cobra el instructor y la habilidad que pide) y compara la lista con los datos de Classic. Las recetas de Classic que el juego no muestra se quitan, y las nuevas de Forever se añaden. El juego no dice en qué nivel una receta pasa a amarilla o verde: el addon lo acota con los colores que va viendo cada vez que abres la ventana. Mientras no lo sabe usa el valor de Classic si su gris coincide con el del juego (marcado **Classic, comprobado**) o una estimación con las proporciones habituales de la profesión (marcado **estimado**). Cada paso dice de dónde sale cada número, y el tooltip lo detalla campo a campo. Sin abrir la ventana, todo es dato de Classic y se marca como estimado.

Cómo se calcula: para cada punto de habilidad elige la receta con el menor coste esperado por punto, con las probabilidades clásicas (naranja siempre sube; amarillo y verde suben con probabilidad (gris − nivel) / (gris − amarillo); gris nunca). Los materiales se valoran al precio más bajo entre la subasta (tus escaneos, o TSM), el vendedor y fabricarlos tú mismo con la misma profesión. Cambiar de receta tiene una pequeña penalización para que el plan tenga pocos pasos largos. Lo que cobra el instructor se incluye cuando se ha leído su ventana, y las recetas que ya conoces no cuestan nada.

### Mercado

- **Precios**: busca cualquier objeto por nombre (en inglés o en el idioma de tu cliente), por ID o con Mayúsculas + clic. Muestra el precio más barato ahora, el reciente, el de mercado (14 días), el histórico (60 días), la media de la región y las ventas al día, más una gráfica. Puedes seguir objetos con la estrella.
- **Flips**: compara la casa neutral (Gadgetzan, Booty Bay, Everlook) con la de tu facción, que son mercados separados, y lista lo que se puede comprar en una y vender en la otra, en las dos direcciones. Cuenta la comisión de la casa donde vendes (5 % en la de facción, 15 % en la neutral), todas las unidades lo bastante baratas y no solo la primera, cuántas hay ya a la venta en la otra casa y la antigüedad de cada escaneo. Cada flip tiene su explicación: el trato, por qué hay margen y qué puede salir mal (el depósito de la neutral es cinco veces mayor, hay que llevarlo uno mismo...). Solo deja comprar en la casa donde se compra. Mientras no hayas escaneado las dos casas, si tienes TSM la pestaña muestra flips dentro de tu casa con sus datos (comprar por debajo del valor de mercado y revender), y te recuerda que abras las dos casas para compararlas.
- **Vendedor**: lo que está a la venta por debajo, al precio o cerca (5, 10 o 25 % por encima) de lo que paga un vendedor por ello, en la casa de tu facción, en la neutral o en las dos. Para cada objeto da el más barato y qué parte es del precio de vendedor, cuántas unidades hay por debajo, al precio y cerca, cuánto cuestan las de debajo y cuánto ganarías vendiéndoselas a un vendedor. Usa tus escaneos: cada escaneo guarda todas las subastas de un objeto hasta un 25 % por encima de su precio de vendedor. Comprar solo funciona en esa casa, solo coge las de debajo y te enseña el precio real antes de cada compra.
- **Comunidad**: lo que dicen las guías y los jugadores de Forever sobre objetos concretos: topes fijos del Mercado Negro, qué guardar, qué vender pronto, qué evitar y qué vigilar. Cada nota lleva su fuente y su fecha. Si la fuente daba un precio, aparece junto al de hoy y su cambio. En "Fechas y consejos" están las fechas que mueven el mercado (mantenimiento del 17 de noviembre, primeras bandas el 9 de diciembre) y consejos generales. Estas notas también salen en los motivos de Precios y de cada flip, y los flips nunca proponen vender por encima del precio fijo del Mercado Negro.

Las notas de Comunidad están escritas a mano en `Community.lua` (recopiladas el 16 de noviembre de 2026). Un addon no puede conectarse a internet, así que no se actualizan solas. Los Discord no son públicos y no están incluidos. Las webs marcadas con `*` venden oro o servicios. Cada nota dice cómo de comprobada está (Blizzard, Contrastado, Una sola fuente, Dato de la beta o Contradicho) y qué se comprobó; además, el addon compara la nota con los precios de hoy (media de 14 días frente a 60) y te dice si coinciden. Para añadir una nota tuya, copia una entrada del archivo y cambia sus datos.

La gráfica de Precios dibuja el precio más barato de cada día en cada casa, de los escaneos del propio addon, y el valor de mercado de TSM si lo hay. El addon guarda 60 días de historial de los objetos que usa (cajas, encargos, materiales de profesión), de los que sigues o has mirado y de los que están en las dos casas. En idiomas distintos del inglés, la primera vez que usas el buscador el addon aprende los nombres traducidos poco a poco.

Al pasar el ratón por cualquier objeto del addon (cajas, encargos, ruta, plan, profesiones, precios, flips, vendedor y comunidad) sale primero el tooltip del juego y debajo los datos del addon.

**Objetos que faltaban.** La lista de objetos viene de Classic y no tiene los nuevos de Forever. El addon los aprende del juego: cada objeto que ve en un escaneo de la casa de subastas, y, una vez por versión del juego, un repaso en segundo plano de los objetos que conoce tu cliente (deja fuera armas de NPC, objetos de prueba y similares). Los nombres que el cliente aún no tiene los pide al servidor poco a poco, como mucho unos 20 por segundo, y se pausa en combate. Mientras tanto, en Precios lo indica, y al terminar avisa en el chat de cuántos objetos ha aprendido. Desde ese momento se pueden buscar. El precio de vendedor de cada objeto se guarda y se vuelve a pedir cuando el juego se actualiza.

### Comercio

- **Cajas**: las 30 Waylaid Crates. Para cada una, el precio de la caja, el lote de materiales más barato de todos los que acepta, el total y el coste por punto de Favor. El tooltip de cada fila muestra todos los lotes con su precio.
- **Encargos**: los 150 Craftsman's Writs. Precio del encargo, coste del objeto a entregar, total, reputación y coste por punto de reputación. Haz clic en una fila para añadirla a la ruta.
- **Ruta**: a la izquierda, los encargos seleccionados en el orden sugerido; a la derecha, el mapa del continente con el detalle de las zonas que has explorado, las paradas numeradas, la ruta dibujada (dorado a pie o en montura, azul en vuelo), tus puntos de vuelo descubiertos y tu posición. Rueda para el zoom, arrastrar para moverlo, **Ampliar** para que ocupe toda la pestaña y **Recalcular** para rehacer la ruta desde donde estés. Clic en una fila para acercar el mapa a esa entrega; clic en un marcador para fijar un punto de ruta. Estrella = punto exacto; círculo = solo se conoce la zona y se marca su centro. Al entregar un encargo seleccionado, sale de la ruta y esta se recalcula sola desde donde estés, aunque la ventana esté cerrada: se actualizan los marcadores del mapa (y los de TomTom, si los enviaste) y el chat te dice cuántas paradas quedan y cuál es la siguiente. Se puede desactivar en Ajustes.
- **Reputación**: tu rango actual y, para cada rango que te falta (Amistoso, Honorable, Venerado, Exaltado), la combinación más barata para llegar en el plazo que elijas (hoy, 3, 7, 14 o 30 días). Al pulsar una tarjeta se listan los pasos, de la reputación más barata a la más cara: qué encargos entregar y cuántas veces, cuántos recibos (Forged Delivery Receipt) usar sobre la caja vacía más barata y cuántas cajas rellenar para pagar su Favor. Un botón añade a la ruta los encargos que tocan hoy.
- **Ajustes**: escanear al abrir la casa, de qué casa salen los precios, fuentes de precio (nombres de TSM; tus escaneos responden antes a `dbminbuyout`, `dbmarket` y `dbhistorical`), idioma y opciones.

## Escaneos de la casa de subastas

- Al abrir una casa de subastas el addon pide al juego la lista completa con `C_AuctionHouse.ReplicateItems()`, la vía que Blizzard documenta para leer la casa entera. El juego no deja repetirla antes de 15 minutos, y el addon tampoco lo intenta. Se puede desactivar en Ajustes y lanzar a mano con el botón **Escanear** del pie de la ventana.
- La lista se lee poco a poco, unas 1.500 subastas por fotograma, para no congelar el juego.
- También aprovecha lo que muestran tus propias búsquedas en la ventana de Blizzard y la de Comprar, sin enviar peticiones extra.
- Cada casa se guarda por separado: la de tu facción, la neutral y Valanaar (que se trata aparte hasta saber de qué tipo es). En Ajustes eliges de qué casa salen los precios de cajas, encargos y profesiones: la tuya, la neutral o la más barata.
- Un precio escaneado se usa durante 24 horas. Si no hay uno reciente, se usa TSM si está instalado.

## Comprar desde el addon

Cada fila de Cajas y Encargos tiene un botón **Comprar**. Abre una ventana con lo que hace falta (la caja y cada lote de materiales, o el encargo y su objeto) y funciona solo con la casa de subastas abierta. Cada compra son dos clics tuyos:

1. **Ver precio**: busca ese objeto en la casa de subastas y muestra lo que cuesta ahora la cantidad que necesitas.
2. **Confirmar compra**: compra a ese precio. Si supera en más de un 10 % la estimación, se avisa antes. Si el precio sube entre un clic y otro, no se compra: se muestra el nuevo precio y hay que confirmarlo de nuevo.

Si una compra falla, `/grasa debug` muestra los últimos pasos con la casa de subastas.

Si ya tienes parte de los materiales, solo se pide la cantidad que falta.

## Cumplimiento de las normas de Blizzard

- La lectura de la casa usa solo las funciones públicas del juego: la lista completa (`ReplicateItems`), como mucho una vez cada 15 minutos, y lo que ya muestran las búsquedas. Las búsquedas de un objeto solo se hacen desde `Buy.lua`, al pulsar un botón, una por clic y respetando el límite de mensajes del juego. TSM se lee solo por su API pública (`TSM_API.GetCustomPriceValue`).
- Las ventanas de profesión y de instructor solo se leen: el addon no fabrica ni entrena.
- Las funciones de compra del juego exigen un clic o tecla del jugador; el addon no puede comprar por su cuenta ni lo intenta: no hay colas, repeticiones ni temporizadores que compren.
- No publica, fabrica, usa ni mueve objetos, y no envía mensajes de chat ni de addon.
- Gratuito, sin publicidad y con el código visible, como pide la política de addons.

## Cómo se calcula el plan de reputación

- Fuentes: la primera caja llena de cada personaje (misión Shipping Label, 2.000 de reputación y 50 de Favor, una sola vez; se cuenta si estás por debajo de 2.000), encargos (75, 125 o 200; cada encargo distinto una vez al día) y, desde Amistoso, recibos de 50 de reputación sin límite diario (15 de Favor más una caja vacía cada uno).
- El Favor de los recibos se valora, por defecto, al coste de rellenar la caja más barata por punto de Favor. Si ya tienes Favor de sobra, desmarca esa opción y solo se contará la caja vacía.
- Solo usa encargos que hay en subasta (según tu último escaneo o TSM) o que ya tienes, y cuyo objeto tiene precio.
- Supone que los precios y anuncios de hoy se mantienen todo el plazo, y no cuenta el Shipping Label inicial (2.000, una sola vez) ni bonificaciones de reputación.

## Cómo se calcula la ruta

Parte de tu posición y, para cada tramo, busca el camino más rápido combinando tres cosas: ir por tierra, los puntos de vuelo que ya tienes descubiertos y los barcos y zepelines que puede usar tu facción.

- Ambas facciones: Ratchet - Booty Bay y Steamwheedle Port - Powderfuse Port.
- Alianza: Stormwind Harbor - Auberdine, Menethil Harbor - Theramore y el barco circular de un solo sentido Menethil > Southshore > Auberdine > Menethil.
- Horda: zepelines Orgrimmar - Undercity, Orgrimmar - Grom'gol y Undercity - Grom'gol.

Con hasta 8 paradas busca el mejor orden exacto; con más, una aproximación. Es una estimación con distancias en línea recta: no conoce montañas ni el trazado real de los vuelos, y cada travesía cuenta como 4 minutos (espera media más viaje). La posición de los muelles es aproximada; la de Stormwind Harbor, Southshore y Powderfuse Port aún no está documentada y se usa un punto cercano.

## Datos y límites conocidos

- En las listas, "en subasta" significa que tu último escaneo (o TSM) vio ese objeto; el precio real se ve al pulsar Ver precio en la ventana Comprar.
- La reputación es la base de cada rango: 75 (Oficial), 125 (Experto), 200 (Artesano). Cada encargo distinto se entrega una vez al día.
- El precio de cajas, encargos y objetos se muestra siempre, aunque ya los tengas (una marca verde lo indica); en Ajustes eliges si lo que ya tienes se suma o no a los totales.
- El Favor de las cajas de rango Artesano aún no está confirmado: se usa el valor que esperan las guías (20 las de materiales recolectados, 40 las de fabricados) y se muestra en gris con `?`.
- Coordenadas de entrega incluidas: 32 encargos, todos de rango Oficial. Para otros 40 se conoce el cliente y la zona pero no el punto exacto, y para los 78 restantes (los 45 de Artesano entre ellos) todavía no hay destino documentado. En esos casos el addon guarda la ubicación la primera vez que tienes la misión en el registro.

## Créditos de los datos

La tabla de recetas de profesiones (`ProfData.lua`) se ha generado a partir de:

- [wow-classic-items](https://github.com/nexus-devs/wow-classic-items) de nexus-devs (licencia MIT): reactivos, cantidades, recetas de vendedor y precios de vendedor.
- [Skillet-Classic](https://github.com/b-morgan/Skillet-Classic) (licencia GPLv3): niveles naranja, amarillo, verde y gris de cada receta.

Los niveles naranja, amarillo, verde y gris de Forever (`ProfForever.lua`, 1.935 recetas) salen de las páginas de profesiones de WoW Forever de [timesaver.gg](https://timesaver.gg/tools/wow-forever/professions), que los toman de [wow.gg](https://wow.gg) (licencia CC BY 4.0) y los comprueban con los datos del juego de Blizzard. Se descargaron el 2 de diciembre de 2026 y se compararon con lo que el addon había leído en las ventanas de profesión: el gris coincide en 1.531 de 1.540 recetas. Donde los hay, sustituyen a los de Classic y a las estimaciones; lo que lee el addon en el juego (gris, instructor, colores vistos) sigue mandando.

Encantamiento (`ProfEnchanting.lua`, 219 recetas, 69 nuevas en Forever) sale de la página de Encantamiento de WoW Forever de [timesaver.gg](https://timesaver.gg/tools/wow-forever/professions/enchanting) (niveles de [wow.gg](https://wow.gg), CC BY 4.0), descargada el 2 de diciembre de 2026. El desencantar usa las tablas de [wow-professions.com](https://www.wow-professions.com/forever/disenchanting-guide), [forevermastery.com](https://forevermastery.com/en/tools/disenchant) y la guía de [Wowhead](https://www.wowhead.com/forever/profession-leveling-guides/enchanting); la curva de puntos de habilidad al desencantar y la vara que pide cada encantamiento son estimaciones.

De dónde sale cada receta (`ProfSources.lua`: vendedores, misiones, botín, Favor del mercader, tiempos de espera e instructores con sus coordenadas) sale de las mismas páginas de [timesaver.gg](https://timesaver.gg/tools/wow-forever/professions) (datos de [wow.gg](https://wow.gg), CC BY 4.0), descargadas el 4 de diciembre de 2026. Las coordenadas y la facción de los vendedores salen de la base de datos de [pfQuest](https://github.com/shagu/pfQuest) (licencia MIT), que es de Classic: unos 30 PNJ nuevos de Forever o dentro de mazmorras no tienen coordenadas, y el addon los muestra con su zona y un enlace a Wowhead.

Los datos de `ProfData.lua` son de WoW Classic; Forever puede haber cambiado alguna receta. Si vas a compartir el addon, publícalo también bajo GPLv3 por los datos de Skillet-Classic.
