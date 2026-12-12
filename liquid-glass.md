# Tema Liquid Glass y tipografía

Guía para aplicar en una página web el estilo de la app: vidrio translúcido
sobre un fondo gris con manchas de color suaves.

## 1. Tipografía

| Fuente | Uso |
|---|---|
| **Manrope** | Todo lo que se lee: párrafos, botones, menús, precios. |
| **Jersey 10** (pixel) | Solo títulos grandes. Nunca en textos pequeños. |

Añadir en el `<head>`:

```html
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Jersey+10&family=Manrope:wght@400;600;700;800&display=swap" rel="stylesheet">
```

| Estilo | Fuente | Tamaño | Peso | Clase o etiqueta |
|---|---|---|---|---|
| Portada | Jersey 10 | 60 a 96 px | 400 | `h1` |
| Sección | Jersey 10 | 48 px | 400 | `h2` |
| Barra superior / subsección | Jersey 10 | 36 px | 400 | `h3` |
| Título de tarjeta | Manrope | 22 px | 700 | `h4` |
| Texto | Manrope | 16 px | 400 | `body` |
| Botón | Manrope | 14 px | 600 | `.btn` |
| Nota | Manrope | 12 px | 400 | `small` |

## 2. Colores

| Nombre | Claro | Oscuro | Uso |
|---|---|---|---|
| Fondo | `#F5F5F5` | `#121417` | Fondo de la página |
| Superficie | `#FFFFFF` | `#1E2126` | Superficies sólidas |
| Tinta | `#232629` | `#ECEEF0` | Texto |
| Tinta suave | `#5C6066` | `#A4AAB0` | Texto secundario |
| Borde | `#DCE5E0` | `#353A42` | Separadores, deshabilitado |
| Títulos | `#123A7A` | `#9CC8F7` | Títulos |
| Naranja | `#FF6B35` | igual | Único color de acción |
| Verde | `#2ECC71` | igual | Marca, tinte del vidrio, foco |
| Menta | `#B8F2D0` | igual | Manchas del fondo |

## 3. Medidas del vidrio

| Propiedad | Valor |
|---|---|
| Desenfoque | 10 px (botones: 4 px, presionado 8 px) |
| Relleno | blanco en degradado de 45 % a 10 %, en diagonal |
| Tinte | verde al 8 % |
| Borde | 1.5 px, blanco en degradado de 95 % a 45 % |
| Radio | tarjetas 24 px, botones y campos 16 px |
| Sombra | `0 10px 30px rgba(0,0,0,.16)` |

## 4. CSS listo para copiar

Guardar como `liquid-glass.css` y enlazarlo después de las fuentes.

```css
:root {
  --fondo: #F5F5F5;
  --superficie: #FFFFFF;
  --tinta: #232629;
  --tinta-suave: #5C6066;
  --borde: #DCE5E0;
  --titulos: #123A7A;
  --naranja: #FF6B35;
  --verde: #2ECC71;
  --menta: #B8F2D0;
  /* En RGB para poder variar la opacidad. */
  --vidrio: 255 255 255;
  --brillo: 255 255 255;
}

@media (prefers-color-scheme: dark) {
  :root {
    --fondo: #121417;
    --superficie: #1E2126;
    --tinta: #ECEEF0;
    --tinta-suave: #A4AAB0;
    --borde: #353A42;
    --titulos: #9CC8F7;
    --vidrio: 38 42 49;
    --brillo: 122 130 140;
  }
}

/* ---------- Fondo líquido ---------- */
body {
  margin: 0;
  min-height: 100vh;
  background: var(--fondo);
  color: var(--tinta);
  font: 400 1rem/1.5 Manrope, system-ui, sans-serif;
  letter-spacing: .4px;
}

body::before {
  content: "";
  position: fixed;
  inset: -10%;
  z-index: -1;
  pointer-events: none;
  background:
    radial-gradient(circle 85vmax at 5% 8%, rgb(46 204 113 / .3), transparent 70%),
    radial-gradient(circle 70vmax at 95% 35%, rgb(184 242 208 / .3), transparent 70%),
    radial-gradient(circle 80vmax at 20% 75%, rgb(46 204 113 / .3), transparent 70%),
    radial-gradient(circle 75vmax at 90% 100%, rgb(46 204 113 / .3), transparent 70%);
  animation: flotar 12s ease-in-out infinite alternate;
}

@keyframes flotar {
  from { transform: translate(-3%, -2%); }
  to   { transform: translate(3%, 2%); }
}

/* ---------- Tipografía ---------- */
h1, h2, h3 {
  font-family: "Jersey 10", Manrope, sans-serif;
  font-weight: 400;
  line-height: 1;
  letter-spacing: .04em;
  color: var(--titulos);
}
h1 { font-size: clamp(3.75rem, 10vw, 6rem); }
h2 { font-size: 3rem; }
h3 { font-size: 2.25rem; }
h4 { font-size: 1.375rem; font-weight: 700; color: var(--titulos); }
small { font-size: .75rem; color: var(--tinta-suave); }

/* ---------- Tarjeta de vidrio ---------- */
.glass {
  position: relative;
  padding: 1.25rem;
  border-radius: 24px;
  background:
    linear-gradient(135deg, rgb(var(--vidrio) / .45), rgb(var(--vidrio) / .1)),
    rgb(46 204 113 / .08);
  -webkit-backdrop-filter: blur(10px);
  backdrop-filter: blur(10px);
  box-shadow: 0 10px 30px rgb(0 0 0 / .16);
}

/* Borde de luz en degradado. */
.glass::before {
  content: "";
  position: absolute;
  inset: 0;
  padding: 1.5px;
  border-radius: inherit;
  background: linear-gradient(135deg, rgb(var(--brillo) / .95), rgb(var(--brillo) / .45));
  -webkit-mask: linear-gradient(#000 0 0) content-box, linear-gradient(#000 0 0);
  -webkit-mask-composite: xor;
  mask: linear-gradient(#000 0 0) content-box, linear-gradient(#000 0 0);
  mask-composite: exclude;
  pointer-events: none;
}

/* Línea de brillo interior arriba. */
.glass::after {
  content: "";
  position: absolute;
  top: 2.5px;
  left: 24px;
  right: 24px;
  height: 1px;
  background: rgb(var(--brillo) / .3);
  pointer-events: none;
}

/* Para diálogos y menús: casi opaco, tapa el fondo. */
.glass.denso { background: rgb(var(--vidrio) / .9); }

/* ---------- Botones ---------- */
.btn {
  --color: var(--naranja);
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  min-height: 52px;
  padding: 0 20px;
  border: 1px solid rgb(255 255 255 / .7);
  border-radius: 16px;
  background:
    linear-gradient(to bottom, rgb(255 255 255 / .3), transparent 50%),
    color-mix(in srgb, var(--color) 90%, transparent);
  color: #FFFFFF;
  font: 600 .875rem Manrope, system-ui, sans-serif;
  letter-spacing: .5px;
  text-decoration: none;
  -webkit-backdrop-filter: blur(4px);
  backdrop-filter: blur(4px);
  box-shadow: 0 6px 18px color-mix(in srgb, var(--color) 35%, transparent);
  cursor: pointer;
  transition: transform .12s ease-out;
}
.btn:active {
  transform: scale(.96);
  -webkit-backdrop-filter: blur(8px);
  backdrop-filter: blur(8px);
}
.btn.secundario { --color: var(--verde); color: #232629; }
.btn.grande { min-height: 64px; font-size: 1rem; font-weight: 700; }
.btn:disabled {
  background: var(--borde);
  color: var(--tinta-suave);
  box-shadow: none;
  cursor: not-allowed;
}

/* ---------- Campos de formulario ---------- */
.campo {
  box-sizing: border-box;
  width: 100%;
  min-height: 52px;
  padding: 0 16px;
  border: 1.5px solid rgb(var(--brillo) / .7);
  border-radius: 16px;
  background: rgb(var(--vidrio) / .55);
  color: var(--tinta);
  font: inherit;
}
.campo:focus {
  outline: 2px solid var(--verde);
  outline-offset: 0;
}

/* ---------- Accesibilidad y compatibilidad ---------- */
.btn:focus-visible {
  outline: 3px solid var(--titulos);
  outline-offset: 2px;
}

@media (prefers-reduced-motion: reduce) {
  body::before { animation: none; }
  .btn { transition: none; }
}

/* Navegadores sin desenfoque: superficie casi sólida. */
@supports not ((backdrop-filter: blur(1px)) or (-webkit-backdrop-filter: blur(1px))) {
  .glass { background: rgb(var(--vidrio) / .92); }
}
```

## 5. Ejemplo para un restaurante

```html
<h1>Mi Restaurante</h1>

<article class="glass">
  <h4>Bandeja de la casa</h4>
  <p>Descripción del plato.</p>
  <p><strong>$ 28.000</strong></p>
  <a class="btn" href="#pedido">Pedir</a>
  <a class="btn secundario" href="#menu">Ver menú</a>
</article>

<input class="campo" type="text" placeholder="Tu nombre" aria-label="Tu nombre">
```

## 6. Reglas de uso

- El naranja es el único color de acción. El verde es de marca y de acciones
  secundarias.
- Jersey 10 solo en títulos grandes.
- El vidrio necesita color detrás: sobre un fondo plano no se nota.
- En listas largas (la carta completa), quitar `backdrop-filter` a las tarjetas
  para que el desplazamiento no se trabe.
- Sobre fotos de comida, usar `.glass denso` para que el texto se lea.
