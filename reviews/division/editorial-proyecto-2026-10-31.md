# Revisión editorial del proyecto: serie, paper, fuentes y proceso (2026-10-31)

Comité editorial con todos los sombreros de `.claude/skills/editorial-review/SKILL.md`, más las
lentes de `full-project-audit` y `deep-review-pass`. Cinco lecturas independientes, en paralelo:
serie → paper; paper → fuentes → Coq; el comité por casa; el proceso (skills, CLAUDE.md, CI); la
coherencia interna del paper. Cada hallazgo de abajo se verificó contra el archivo vivo; los que no
sobrevivieron a la verificación no están.

**Cobertura, dicha sin redondear.** Los ocho volúmenes se leyeron enteros y en orden. El paper
(~106k palabras) **no** se leyó en secuencia: se leyó por búsqueda y por tramos (resumen, §1, el
comienzo de cada sección, los resultados que se verificaban, Apéndice O). `sources/`, NUCLEO, PLAN
y la bibliografía, por muestra (unas 25 afirmaciones de estado, 15 filas de Apéndice O, 20 citas);
Coq, por guion (existencia y ausencia de `Admitted`). Lo que sigue es verdadero y verificado, pero
es una muestra: lo que sólo se ve leyendo el paper en orden queda sin revisar.

## 1. Lo que está sano

El núcleo verificable está en orden, y eso es lo primero que un árbitro mira.

- Los conteos de §6.4 coinciden con los archivos: 242 teorías WASM, 46 nativas, un `Axiom` de
  contenido, cero `Admitted`. Apéndice O tiene 60 filas ⊢ y 8 ◐, como dice el texto.
- Cada nombre de Coq citado en Apéndice O existe (4.620 nombres), y los 62 que citan los volúmenes
  también, ninguno admitido.
- Todo número de los ejemplos de los ocho volúmenes se recalculó y es correcto.
- Las 55 referencias con DOI que el paper comparte con `sources/bibliografia.md` coinciden en año,
  volumen y páginas. CLAUDE.md y AGENTS.md son idénticos. Todo script, test y guarda que nombran
  las skills existe.

**Lo que cambia para el lector:** los problemas no están en la matemática ni en su respaldo; están
en las capas que la rodean y en cómo se conectan.

## 2. Estante y veredicto

**Lector.** Volúmenes 1–2: un adulto curioso con matemática de secundaria. Volúmenes 3–8: grado
avanzado (matrices, autovalores, análisis de Fourier sobre bits).

**Casas.**

| Casa | Veredicto | Por qué |
|---|---|---|
| *Nature* / *PNAS* | declinar; probar TMLR o SIADS | ningún volumen abre con un hallazgo de alcance general; el candidato es el 5 (Prop. 24), en inglés |
| Springer (SpringerBrief) | revisar y reenviar | los ocho, ~16k palabras con tabla de Coq, entran en un Brief; falta traducción, prefacio y bibliografía única |
| O'Reilly | declinar; probar un compañero de laboratorios | ningún volumen enlaza su laboratorio |
| Random House / Planeta | declinar | la voz descriptiva en tercera persona es lo opuesto a lo que compran |
| Santillana | revisar y reenviar, sólo el volumen 1 | ya es casi una unidad didáctica; faltan ejercicios |
| Siglo XXI, *Ciencia que ladra* | revisar y reenviar; el mejor ajuste comercial | volúmenes 1, 2, 6 y 7 con números chicos; pide registro rioplatense y ~35k palabras |
| Formato manual de campo | firmar el formato | una sentada por volumen, cada sección cierra en lo que cambió |
| Serie de autor externo (Wolfram) | revisar y reenviar | falta un prefacio con la visión del mundo, una vez, y un cierre que vuelva a «libertad» |

**Veredicto del comité: revisar y reenviar.** El contenido aguanta; la puerta de entrada no
existe. Un lector que llega al repositorio no se entera de que hay una serie, y uno que lee la
serie no se entera de que hay un paper.

## 3. Carta de estructura: alineación entre capas

### 3.1 La puerta de entrada no conoce la serie

`README.md`, `manuscript/GUIA_DE_LECTURA.md` y `CITATION.cff` no mencionan «volumen» ni «serie»
ni una vez. El README dice que el texto completo es `paper.md` y que «todo lo demás es material de
trabajo»; la guía empieza «Una página para empezar el paper». Ningún volumen menciona el paper, y
el paper no menciona la serie. `tests/test_front_door_docs.py` pasa porque no lo pregunta.

### 3.2 No hay tabla de correspondencias

La serie renombró objetos del paper: consulta/clave/valor por necesidad/condiciones/virtudes;
«punto de asiento» por punto fijo; «lectura» por conducta blanda; «separación» por brecha de
autodominancia de Gram; $\sigma$ y $\mathsf R_\sigma$ por $\rho$ y $T_\rho$. En el paper $\rho$
es la correlación del ruido; en la serie es el radio espectral. Un lector que pasa de una capa a
la otra choca con eso, y ningún archivo da el mapa.

### 3.3 El paper quedó detrás de la serie

Las lecturas de árbitro corrigieron los volúmenes, y varias correcciones no volvieron al paper:

- **La invariancia de unidades** («Por qué el umbral $\gamma=1$ significa algo», `paper.md:528`, y su fila de Apéndice O): dice «invariante
  si y sólo si … la misma unidad», falso para un solo $\gamma$ ($\gamma=0$ no cambia nunca). El Coq
  cuantifica sobre toda meta; el volumen 1 ya lo dice.
- **Proposición 24(ii)** (`paper.md:5227`): pide $W_{qv}+W_{qv}^\top\succ0$; el teorema del estado,
  `proposicion24_ii_state`, sólo pide $\succeq0$. El paper dice menos de lo que está probado.
- **Factorización para toda consulta** (F.6, `paper.md:2626`): dice «verificado a precisión de
  máquina» para $n\le6$; `eur_fwE` lo prueba para todo $n$ y toda consulta real.
- **El núcleo del volumen 6 no tiene casa en el paper:** la respuesta como covarianza y la
  identidad de fijar un bit (`EmpujarUnaRegla.v`) no aparecen en `paper.md` ni en Apéndice O.
- **Proposición 2** usa un $v_0$ que nunca define; el Coq y el volumen usan $v_1$ y la cota $M\Delta v$.
- **«margen»** en el paper es $1-\gamma$; en la serie, $1-\rho$.

### 3.4 El paper contra sí mismo

- **Observación 8 pierde su hipótesis al repetirse.** El enunciado exige virtudes centradas,
  $\sum_iV_i=0$; cinco repeticiones (la tabla de §1.1 en la línea 195, y las líneas 1313, 2017,
  3463 y 5958) dicen «un abierto de parámetros» sin esa condición.
- **K.2 contradice a Proposición 24 y a K.10:** dice que la esquina softmax/aditiva «sigue abierta
  fuera de la rama saciada», que Proposición 24 cerró para un jugador.
- **Concesión falsa (§IX-bis):** la reducción lenta se llama «(importada)» en Apéndice N y en el
  título de K.5, cuando la ruta de K.14 es propia y ⊢. También «Alcance, sin inflar» y
  «deliberadamente modesta».
- **Proposición 1** se enuncia en una dimensión y se usa para la Vida en $\mathbb Z^2$.
- **Orden de lectura:** K.4 antes que K.1 y una «Nota de orden» que lo explica (§XIII dice que una
  nota así ya es el fallo); Apéndice K es el 35% del paper y K.13 sola, más de la mitad del cuerpo.
- **Cadencia:** oración media de 36 palabras en el paper entero, 150 párrafos de más de 120.

### 3.5 Estado viejo en las notas

- `PLAN.md` lista Proposición 1 como ◐, Proposición 16 como ∅ y Corolario 6 como ◐; Apéndice O
  los marca ⊢. Dos de los tres bloqueos de esa nota ya están hechos.
- `NUCLEO.md` dice que el caso general de Proposición 21 «sigue ∅»; está ⊢ desde 2026-09-24.
- `sources/bibliografia.md` no tiene 39 DOI y 19 arXiv que el paper cita (Hopfield 1984,
  Ramsauer 2020, Opial, Baillon); 38 de las 186 referencias del paper no llevan identificador.
- Comentarios de Coq con números de volumen viejos: `RoundedOrbitExact.v` dice «volume 5» (hoy 7),
  `Proposicion24StateSpace.v` «volumen 3» (hoy 5), `Proposicion2NoisyProbe.v` «volumen 2» (hoy 1).
- `CLAUDE.md`/`AGENTS.md` línea 26 dicen `[volumen 4, *Empujar una regla*]`, que hoy es el 6:
  `analysis/volume_refs.py` no regenera esos dos archivos.

**Lo que cambia para el lector:** cada capa es correcta sola; el costo está en las costuras, la
misma lección que la serie aprendió entre volúmenes.

## 4. Mesa del autor externo y mesa del rigor

- **Registro de gran unificación en el paper, no en la serie.** `paper.md:203` dice que la
  atención «es el mismo objeto matemático que el "campo" de Lewin, sólo que con otro nombre»: es la
  frase «una identidad, no una analogía» que el plan de división retiró, y contradice la «decisión
  de modelado» de §1.1. Los volúmenes están limpios.
- **Trabajo previo que falta:** en el volumen 5, los transformadores de energía (Hoover y otros,
  2023) y la memoria asociativa densa (Krotov y Hopfield, 2016), que el plan de división pedía; en
  los volúmenes 3–4, Letcher y otros (2019). Hay que verificar los identificadores antes de citar.
- **El volumen 7 subestima la mayoría:** dice que «ningún resultado general la cubre», y el paper
  cita a Weinberger y Shayevitz (Teorema 3.5): la mayoría sobrevive a toda temperatura para todo
  $n$ impar. Ningún resultado del proyecto la cubre; la literatura sí.
- **Hipótesis que la serie omite:** el Resultado 5 del volumen 4 necesita al menos dos coordenadas
  de regla; el Resultado 4, el dominio $|\alpha\beta|<1$ en la misma frase; el encabezado de
  verificación del volumen 3 omite los axiomas del bloque nativo.

## 5. El proceso

- **La corrida autoritativa se escribe de tres maneras:** completa en CLAUDE.md y CONTRIBUTING, sin
  la variable de LifeGPT en `retraction-sweep`, `fix-ci` y la lista de CONTRIBUTING. Sin esa
  variable, 13 pruebas no corren y la suite dice que pasó.
- **El verificador WASM, el artefacto canónico, no corre en ningún trabajo de CI.**
- **`claude-science-connection` manda hacer `git push` como rutina**, contra la regla de no hacer
  commit sin pedido explícito, y llama al PDF la salida principal.
- **Las skills no se ponen de acuerdo** en los códigos de prioridad ni en dónde va un informe
  (`sources/accion-sobre-*`, `reviews/division/`, `artifacts/`). El bloque de cadencia está copiado
  en siete skills y las copias derivaron. *(2026-11-06: re-sincronizadas, con guarda
  `test_skill_cadence_blocks_are_identical`.)*
- **Sin guarda:** que CLAUDE.md sea igual a AGENTS.md; las filas del bloque nativo en
  `TEST_SUMMARY.md` (hoy 27 de 46 sin fila; CLAUDE.md dice 30).
- **Instrucciones globales viejas:** `~/.claude/CLAUDE.md` todavía manda usar lean-ctx, que el
  proyecto desinstaló.

## 6. Lista de trabajo

Por riesgo e impacto, primero lo más alto. Cada ítem dice si necesita la decisión del autor.

**Prioridad alta: bloquean la coherencia**

1. **Puerta de entrada para la serie** (README, guía de lectura, CITATION): los ocho títulos en
   orden, el noveno anunciado, «la serie se lee primero; el paper es la referencia: pruebas,
   registro, problemas abiertos», y una guarda en `test_front_door_docs.py`. *Decisión del autor:
   si la serie pasa a ser la puerta principal.*
2. **Tabla de correspondencias serie ↔ paper**, en la guía de lectura y como columna de Apéndice A.
   *No necesita decisión; toca `paper.md`, pide visto bueno.*
3. **Llevar al paper lo que la serie corrigió:** la invariancia de unidades «para toda meta», Proposición 24(ii)
   con $\succeq0$, F.6 para todo $n$, Proposición 2 con $v_1$, el núcleo del volumen 6 como
   observación numerada con fila en Apéndice O. *Toca `paper.md`; pide visto bueno.*
4. **Observación 8 con su hipótesis en las cinco repeticiones; K.2 alineada con Proposición 24.**
   *Toca `paper.md`; pide visto bueno.*

**Prioridad media: alto rendimiento**

5. Volúmenes: la mayoría con Weinberger y Shayevitz en el 7; las dos coordenadas y el dominio en el
   4; los axiomas nativos en el encabezado del 3. *No necesita decisión.*
6. Estado viejo: `PLAN.md`, `NUCLEO.md`, los comentarios de Coq, la línea 26 de CLAUDE.md, y
   `volume_refs.py` extendido a CLAUDE.md, AGENTS.md y los `.v`. *No necesita decisión.*
7. Proceso: una sola corrida autoritativa citada desde todas las skills; guarda CLAUDE.md = AGENTS.md;
   corregir `claude-science-connection`; el verificador WASM en CI. *Decisión del autor sólo para CI.*
8. Paper, §IX-bis: quitar «(importada)», «sin inflar», «deliberadamente modesta»; quitar la
   identidad con Lewin de `paper.md:203`. *Toca `paper.md`; pide visto bueno.*

**Prioridad baja: pulido y crecimiento**

9. Bibliografía: los 39 DOI y 19 arXiv que faltan, verificados; identificadores para las 38
   referencias sin ninguno; el trabajo previo que falta en los volúmenes 3–5. *No necesita decisión.*
10. Un prefacio de la serie (~600 palabras) y un cierre que vuelva a «libertad». *Decisión del autor.*
11. Elegir estante: Siglo XXI (1, 2, 6, 7 en un libro de ~35k palabras, con otro registro) o
    SpringerBrief en inglés (los ocho), y el volumen 5 como nota a una revista. *Decisión del autor.*
12. Reestructurar Apéndice K y colapsar las autodescripciones de §5 y §6.1 en §1.1. *Decisión del
    autor; es el trabajo más grande.*

**Lo que cambia para el lector:** con los cuatro primeros ítems, la serie y el paper se vuelven
una sola obra con dos puertas, en vez de dos obras que no se conocen.

## 7. Segunda ronda: lectura secuencial del paper entero y arreglos (mismo día)

**Cobertura.** Siete lectores en relevo leyeron `paper.md` línea por línea y en orden, de la 1 a
la 7.970, pasándose un archivo de notas con definiciones, símbolos, enunciados con sus hipótesis y
promesas pendientes. Encontraron unos 170 hallazgos: 9 altos, unos 60 medios y unos 100 bajos.
Cada uno que se arregló se verificó antes contra el archivo y, cuando tocaba, contra su `.v`.

**El mecanismo dominante es uno solo, otra vez: reformulaciones que pierden una hipótesis.** La
Observación 8 sin sus virtudes centradas, en once copias; la Proposición 25 sin los dos lazos
disipativos, en diez; el Corolario 6 sin «a temperatura alta», en cuatro; la Observación 5 sin
«sin *weight decay*», en cinco (con $\theta_X=(W_q,W_k,W_v)$ la penalización sí mueve $W_v$). Todas
llevan ahora su hipótesis, y `RESTATEMENTS` en `tests/test_paper_restated_facts.py` guarda las
cuatro clases, con las oraciones de antes como prueba de que no es vacía.

**Arreglado, además:**
- marcas: K.14 y la fila de §4.4 bajan a ◐ (cadena mecanizada escalar; sólo el caso $2\times2$),
  y §6.4 pasa a 58/10/0; la tabla de §6.4 dice que cuenta filas, no resultados;
- enunciados alineados con Coq: Proposición 24(ii) pide sólo $\succeq0$ para «ninguna órbita se
  acerca»; la invariancia de unidades, «para todo juego»; la Proposición 2 con $v_1$ y la cota
  $M\Delta v$; F.6 mecanizada para todo $n$ (`eur_fwE`); el canal retardado escrito;
- concesiones falsas y autocalificaciones (§IX-bis): «(importado)», «sin inflar», «alcance
  honesto», «deliberadamente modesta», «cierta pero trivial»; K.12 ya no dice que todo es
  condicional al Hecho 5;
- K.2 alineada con la Proposición 24; el Lema 1 titulado por su hipótesis (finito, no acotado);
  el corolario de F.1 habla de la conducta $b$, no del numerador $S$; la identidad con Lewin vuelve
  a ser una decisión de modelado; siete punteros a Apéndice O que O no honraba, y un comentario de
  Coq que llamaba abierto un paso ya cerrado (`band_slope_sup`).

**Hallazgos que no sobrevivieron a la verificación:** el núcleo del volumen 6 sí está en el paper
(fila de la Observación 16, `empujar_una_regla`); el retardo «para cualquier $k$» es verdadero con
el canal que el Coq usa; Observación 10 frente a 11 en la rama saciada es definición frente a
teorema; seis de las nueve filas ⊢ con una pieza ∅ nombran una extensión, no una parte del
enunciado; «ninguno puede implicar al otro» habla de las dos Reina Roja.

**Abierto, con su causa:**
- ~~«obstrucciones» nombra cuatro listas distintas (14 usos)~~ — hecho el 2026-11-06: cuatro
  nombres (congelamiento, hoja conservada, silla, dirección neutra), todo conteo los nombra, guarda
  `obstruction_count`;
- ~~orden de lectura de Apéndice K~~ — decidido el 2026-11-06: no se renumera (STYLE_GUIDE §XIII,
  re-medido); las citas adelantadas llevan puntero, con guarda;
- ~~autodescripciones repetidas de §5 y §6.1~~ — hecho el 2026-11-06: no colapsaban porque §6.1
  era el único hogar de un resultado (la degeneración, ahora en el Apéndice J) y el cuerpo citaba
  «§6.1, ítem N»; cada resumen tiene un trabajo (STYLE_GUIDE §XVIII), guarda
  `test_no_result_lives_only_in_a_summary_section`;
- ~~colisiones de símbolos~~ — hecho el 2026-11-06 ($\rho$ tenía siete sentidos y $\kappa$ ocho), guarda `OWNED`;
- ~~referencias sin identificador~~ — hecho el 2026-11-06, verificado en la fuente, guarda
  `tests/test_paper_references.py`;
- ~~el «margen» para $1-\gamma$~~ — hecho el 2026-11-06: «margen» sin calificar es $1-\rho$;
- ~~los hallazgos bajos~~ — recuperados y verificados el 2026-11-06 (`relevo-2026-10-31/verificacion-2026-11-06.md`);
  los tres que pedían decisión quedaron resueltos el 2026-11-06: el párrafo de §2 reescrito, el
  margen a temperatura finita enunciado en F.6.1, y el orden de K **no** se renumera (STYLE_GUIDE
  §XIII, re-medido; las citas adelantadas llevan puntero, con guarda);
