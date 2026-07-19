src: derivación propia (revisión de una afirmación de una revisión Opus previa)
title: "El segundo momento de w leído tres veces" — investigado, no se sostiene como una identidad
o/: Claude Code (sesión 2026-07-16)

# Estatus

Una revisión Opus independiente propuso que tres resultados ya probados en el proyecto
son "lecturas del mismo segundo momento de `w`": la covarianza de Price (`Lema A`,
`PriceAttention.v`), la covarianza de fluctuación-disipación recién probada
(`FluctuationDissipation.v`, `Cov_w(V,C)`), y la Observación 6 (`‖w‖²−w_{i*}²`). Se
investigó comparando las tres definiciones término a término. **No se sostiene**: son
tres objetos matemáticos distintos, no una identidad. Documentado acá para que no se
re-intente sin releer esto primero.

# Comparación término a término

| Objeto | Fuente | Medida bajo la que se promedia | Variables acopladas |
|---|---|---|---|
| `Cov(w,V)` (Lema A) | `sources/price-atencion-cultura-doble.md` §A.1, `PriceAttention.v` | **uniforme** (`1/R` por región) | pesos `w` × valores `V` |
| `Cov_w(V,C)` | `sources/fluctuation-dissipation-linear-response.md`, `FluctuationDissipation.v` | **la propia atención** `w` | valores `V` × claves `C` |
| `‖w‖²−w_{i*}²` | Observación 6, `manuscript/paper.md` | — (no es una covarianza) | ninguna — es una norma de `w` consigo mismo |

Las diferencias son reales, no de notación:
- Price promedia sobre las regiones **con peso uniforme** (`wbar:=1/Rcount` en
  `PriceAttention.v:85`) — es la covarianza clásica de la ecuación de Price
  (selección), no un objeto de la distribución de atención misma.
- La covarianza de fluctuación-disipación promedia **bajo `w`** (la propia distribución
  de atención) — es la matriz de Fisher/susceptibilidad de la familia exponencial.
- La Observación 6 no acopla dos variables distintas: `Σw_i²` es el funcional de
  "pureza"/probabilidad de colisión de `w` consigo mismo (relacionado con la entropía de
  Rényi de orden 2, `−ln Σw_i²`), sin ningún `V` ni `C` involucrado.

# Por qué la revisión los confundió (hipótesis)

Los tres comparten vocabulario superficial ("segundo momento", "covarianza", "w") y
todos viven en el mismo objeto ambiente (la distribución de atención `w` sobre `R`
regiones), lo que los hace *parecer* la misma familia sin serlo. Es exactamente el tipo
de falso positivo que "buscar la misma computación releída" puede producir si no se
verifica término a término — la lección para futuras búsquedas de este tipo (que sí
encontraron un resultado real, la identidad de difusión y la de fluctuación-disipación)
es que compartir vocabulario no basta; hace falta la identidad algebraica exacta o una
cita externa precisa, no una intuición de familia.

# Qué, si acaso, sobrevive

Ninguna unificación formal. Lo único genuinamente compartido es que las tres cantidades
son funcionales de segundo orden de la misma distribución `w` (o de objetos derivados de
ella) — una observación de género, no un resultado. No amerita entrada nueva en
`NUCLEO.md`/`MAPA_CONCEPTUAL.md` ni en el paper.

# Referencias

Ninguna nueva — ver `PriceAttention.v`, `FluctuationDissipation.v`, y Observación 6
(`manuscript/paper.md`) directamente.
