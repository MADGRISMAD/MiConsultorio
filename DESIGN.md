# DESIGN.md — sistema de diseño de Caresia

Obligatorio para cualquier cambio de interfaz en `frontend/`. Se extrajo del código existente (`frontend/tailwind.config.ts`, `frontend/src/app.css`, `frontend/src/lib/components/ui/*`). **No se inventa un estilo nuevo**: si algo no está aquí, copia el patrón de una pantalla vecina y, si de verdad hace falta algo nuevo, agrégalo aquí en el mismo commit.

Identidad: **«Grabado médico»**, la misma en el sitio público y en la app. Hoja blanca, tinta azul marino, líneas finas, lápiz azul para lo hecho o seleccionado y lápiz rojo para lo que pide cuidado. Titulares en STIX Two Text y láminas anatómicas de dominio público. En el sitio público la lámina manda; en la app manda la tarea y la lámina solo acompaña (acceso, bienvenida, vacíos). Serio, para profesionales de la salud.

## 1. Color (solo tokens `app-*`, nunca hex)
Los valores viven en variables CSS en `app.css` y cambian solos con el tema claro/oscuro.

| Token | Uso |
|---|---|
| `app-ink` | Texto principal, fondo del botón primario. Líneas: tarjeta `border-app-ink/14`, divisores `divide-app-ink/10`; hover `bg-app-ink/5` |
| `app-muted` | Texto secundario, etiquetas, metadatos |
| `app-panel` | La hoja: fondo de página, tarjetas y campos |
| `app-surface` | El margen: menú lateral, cabecera de tabla, recuadros dentro de una tarjeta |
| `app-elevated` | Presionado y recuadros que deben notarse más |
| `app-primary` (lápiz azul) | Enlaces, selección, foco, información |
| `app-success` / `app-accent` | Estado correcto. Nunca como adorno |
| `app-warning` | Atención y avisos |
| `app-danger` (lápiz rojo) | Errores y acciones destructivas |

El color marca acción, selección o estado; si no hace eso, va en tinta. Sin degradados, vidrio ni brillos. Estados: `pill-info`, `pill-ok`, `pill-warn`, `pill-bad` o el componente `Pill`.

## 2. Tipografía
- **Titulares:** clase `display` (STIX Two Text 500). Página: `PageHeader` (30 px, 36 px desde `sm`). Tarjeta o sección: `display text-xl`. Nombre protagonista (paciente en «Ahora», expediente): `display text-3xl sm:text-4xl`. Sin cursivas ni palabras de color.
- **Cifras** (dinero, conteos, medidas): clase `cifra` (Instrument Sans seminegrita, alineada). STIX no va en cifras, botones, etiquetas ni datos.
- **Etiqueta de grupo:** clase `section-title` (13 px seminegrita, `app-muted`), escrita normal. No se pone un rótulo pequeño encima de un titular.
- **Cuerpo:** Instrument Sans, 15 px en descripciones, `text-sm` en listas, mínimo 12 px.
- Prohibido: mayúsculas espaciadas, letra monoespaciada como adorno, numeración 01/02/03.

## 3. Formas y superficies
- Tarjeta: clase `card` (línea fina, 10 px de radio, **sin sombra**). La sombra `shadow-app` es solo para lo que flota: menús, avisos, ventanas. Nunca una tarjeta dentro de otra: adentro se separa con líneas o con `bg-app-surface`.
- Radios dentro de `.app`: `rounded-xl` 8 px (botones, campos), `rounded-2xl` 10 px (tarjetas), `rounded-3xl` 12 px (ventanas), `rounded-md` (estados). `rounded-full` solo para retratos, puntos e interruptores.
- Botones: `btn-primary` (tinta), `btn-secondary` (línea), `btn-ghost`, `btn-danger`. Uno primario por zona. Altura mínima 40 px; acciones principales `min-h-12`; objetivos táctiles ≥ 44 px.
- Avisos: `note` (atención) o `alert` (error). Vacío: `EmptyState` o `card-empty`. Carga: esqueleto con la forma real.
- Tablas y listas: líneas horizontales, cabecera `bg-app-surface`, sin rejilla vertical.

## 4. Componentes y patrones que se reutilizan
`PageHeader`, `SectionTabs` (pestañas de sección, subrayadas), `Segmented` (elegir una vista o periodo), `Pill`, `Icon`, `EmptyState`, `Alert`, `Avatar`, `Combobox`, `Modal`, `ConfirmModal`, `Spinner`, `Guard`, `Lamina` (`$lib/landing/Lamina.svelte`). Antes de escribir markup nuevo busca aquí y en `frontend/src/lib/components/`.
- Una fila de lista: hora o fecha a la izquierda (`cifra text-lg w-14`), nombre `font-semibold truncate`, detalle `text-sm text-app-muted`, estado en `Pill` a la derecha, separadores `divide-y divide-app-ink/10`.
- Cabecera de tarjeta: titular a la izquierda, enlace `text-sm font-semibold text-app-primary hover:underline` a la derecha.

- **Secciones abiertas:** el contenido va sobre la hoja y se separa con líneas (`border-t border-app-ink/14`), no con tarjetas. Listas en renglones; formularios con título a la izquierda y campos a la derecha. `card` queda para lo que de verdad es una pieza aparte.
- **Resumen de cifras:** clase `.cifras` (franja entre dos líneas) con `section-title` + `cifra`.
- **Atención:** siempre en contorno (`pill-warn` o `border border-app-warning/50`); el fondo ocre se ve beige.
- **Bloque en tinta (`.tinta`):** uno por pantalla, para lo que manda (cita en curso, total a cobrar, plan actual).
- **Páginas del paciente** (reserva, portal, ARCO, cita): hoja blanca sobre `app-surface`, sin degradado. Sin portada propia, la página del consultorio usa la lámina de su giro (`frontend/src/lib/laminas.ts`).

## 5. Movimiento
Sobrio. `transition-colors` de 150 ms en controles; `page-in`/`page-fade` al entrar. La lámina «se imprime» una sola vez en acceso y bienvenida. Siempre respeta `prefers-reduced-motion`. Sin animaciones decorativas en pantallas de trabajo.

## 6. Accesibilidad y móvil
Mobile first a 390 px; objetivos táctiles ≥ 44 px; foco visible (el global de `app.css`); `aria-live="polite"` en datos que se actualizan solos; contraste con los tokens, sin colores propios; el color nunca es la única señal; texto siempre en español es-MX, breve.

## 7. Inicio del consultorio (`frontend/src/routes/+page.svelte`, `frontend/src/lib/components/home/*`)
Objetivo: en 3 segundos, "¿a quién atiendo ahora y qué sigue?". Orden: cabecera con saludo y acciones, «Ahora» como protagonista, lo que requiere atención (solo si hay), agenda de hoy y mañana.
No volver a poner: tarjeta «Cobros» (duplica el menú), chips de navegación, banner de cookies dentro de la app.

## 8. Sitio público (`frontend/src/lib/landing/*`, clase `.grabado`)
Aplica a portada, páginas por especialidad, blog, directorio y legales. La app usa la misma identidad con las reglas de arriba.
- **Idea:** la misma mano vista por tres especialistas; el expediente cambia según quién lo mira. Las láminas anatómicas son el contenido visual, no adorno: una por giro.
- **Color:** fondo blanco, azul marino para texto, botones y secciones profundas, gris azulado (`bg-desk`) para alternar. Sin degradados, grano, vidrio ni acentos de color sueltos.
- **Letra:** titulares en STIX Two Text 500 (`font-display`), una sola familia y sin cursivas; texto en Instrument Sans, 17–20 px. Se escribe con mayúscula inicial normal: sin rótulos en mayúsculas espaciadas ni numeración 01/02/03.
- **Formas:** botones `rounded-lg`, maquetas del producto `rounded-xl`. Las listas van separadas por líneas finas, no en tarjetas con ícono.
- **Láminas:** componente `Lamina.svelte`, archivos y fuentes en `frontend/static/laminas/README.md`. Son tinta con transparencia: en oscuro se vuelven blancas, salvo las que tienen personas (`con-papel`), que van sobre blanco. Solo obras de dominio público.
- **Fichas** (`SpecialtyArt.svelte`, `screens/*`; tramas en `Tramas.svelte`): dibujo propio a tinta sobre `bg-panel`, sin imitar pantallas de la app. Lápiz azul = hecho, lápiz rojo = atención (`--l-lapiz-azul`, `--l-lapiz-rojo`), tramas en vez de rellenos planos. Todo con tokens para que siga el tema.
- **Movimiento:** un solo gesto, la lámina «se imprime» de arriba abajo; las tres manos suben a distinta velocidad con el scroll en escritorio. Con movimiento reducido todo aparece completo.
- **Textos:** cada cadena nueva en español necesita su par en `landing/en.ts`. No prometer lo que la app no hace ni inventar clientes o cifras.

## 9. Lista de verificación antes de entregar
- [ ] Solo tokens `app-*`; ningún hex ni degradado.
- [ ] Titulares con `display`; cifras con `cifra`; etiquetas con `section-title`; sin cursivas ni mayúsculas espaciadas.
- [ ] Botones con `btn-*`; estados con `pill`/`Pill`; vacío con `EmptyState`.
- [ ] Se parece visualmente a las pantallas vecinas (abre `/agenda`, `/pacientes` y compara).
- [ ] Capturas en 1440 px y 390 px, tema claro y oscuro.
- [ ] `npm run check`, `npm run knip` y las e2e que toquen la pantalla.
