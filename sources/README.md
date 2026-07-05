# Sources

Material fuente del proyecto libertad. Hay **dos clases** de archivo:

1. **Notas canónicas** — notación de `NUCLEO.md`, español consistente, citables
   desde el manuscrito. Header (tres líneas al tope):

       src: <tipo de nota: derivación / referencia / síntesis>
       title: <tema>
       o/: <origen>

2. **Fuentes primarias crudas** — transcripciones de sesión (`[L]`
   `lewin-former-session.md`, `[P]` `problema-persecucion-destino-movil.md`) y
   stubs de material degradado. Conservan procedencia; **no** son texto candidato
   al paper. Ante divergencia de notación, vale la nota canónica (tabla de símbolos
   en `NUCLEO.md`).

## Nombres

Slug temático en kebab-case (p. ej. `formula-sc-transformers.md`). La fecha va en el
contenido, no en el nombre.

## Trazabilidad

Toda cita necesita entrada verificada en `bibliografia.md` (DOI/arXiv/ISBN).
Marcas: `[P]` fuente primaria · `[bg]` trasfondo · `[impl]` implementación ·
`[ref]` eco conceptual.
