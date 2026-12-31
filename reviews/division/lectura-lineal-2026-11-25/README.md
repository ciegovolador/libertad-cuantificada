# Lectura lineal del proyecto, en relevo (2026-11-25)

El autor, tras la octava pasada de la esencia: «fix them all from root cause, double check before edit,
and persist the learning to prevent it to happen again, use skills. read the whole project linearly».

La octava pasada leyó por tramos en paralelo, cada lector sin saber qué había dicho el tramo anterior.
Esta lee **en orden**: un lector por tramo, uno después del otro, y cada uno empieza por el libro mayor
que dejaron los anteriores. Así se ve lo que una lectura en paralelo no ve: un símbolo usado antes de
definirse, un resultado citado con hipótesis distintas de las que tiene, una afirmación que contradice
otra treinta páginas antes, una repetición entre tramos.

## Cobertura

Entero y en orden: `manuscript/paper.md` (tramos 01–11), los nueve volúmenes (12–13), `README.md` y
`manuscript/GUIA_DE_LECTURA.md` (14). `NUCLEO.md` es documento de trabajo (31 mil palabras); el tramo 15
lo lee contra el paper buscando sólo lo que contradice al paper. `coq/` y `analysis/` no se leen enteros:
se abren para verificar cada afirmación que un tramo hace sobre ellos.

## Dos archivos por lector

- **`libro.md`, el libro mayor**, compartido. Cada lector **agrega al final**, nunca reescribe ni
  comprime lo anterior (la lectura del 2026-10-31 perdió hallazgos al comprimir). Por cada tramo:
  - símbolos y términos definidos, con línea y su definición en una línea;
  - resultados numerados, con **todas** sus hipótesis y su conclusión, en una o dos líneas;
  - afirmaciones fuertes no numeradas (cifras medidas, «siempre», «nunca», «sólo si»), con línea.
- **`NN-tramo.md`, los hallazgos** del tramo.

## Qué anota cada lector, en este orden

1. **Errores**: matemática falsa, una cifra que no coincide con su artefacto o con otra aparición, un
   resultado citado con hipótesis o conclusión distintas de su enunciado (compararlo con el libro), un
   puntero a la sección o al resultado equivocado, un símbolo usado antes de definirse o con dos
   significados. Verifica cada uno contra el texto, el `.v` o el artefacto: un error no verificado es
   una sospecha y se rotula así.
2. **Coherencia lineal**: lo que contradice o repite algo del libro mayor, con la línea de las dos
   apariciones; lo que un lector que llegó hasta aquí en orden no puede seguir.
3. **Grasa**: una frase gana su lugar si enuncia, demuestra, delimita o da la imagen de una raíz.
   Texto sobre el texto, historia del proceso, calificaciones que no restringen y punteros sueltos son
   candidatos. Nunca propongas cortar un enunciado, una hipótesis ni un alcance sin otro hogar
   verificado con grep.
4. **Lo que falta**: una raíz o una idea del origen que el tramo debería llevar (las siete raíces están
   en `../esencia-lectura-2026-11-12/README.md`).

Cada hallazgo: severidad (alta, media, baja), línea, a lo sumo 15 palabras textuales, la corrección
propuesta **entera** (el texto nuevo, no «reformular»), y por qué es la causa y no el síntoma. Si el
mismo defecto puede repetirse en otro lugar, dilo: se busca la clase, no la instancia.

## Reglas

- No editar nada fuera de `libro.md` y del archivo propio. `manuscript/paper.md` sólo cambia con la
  firma del autor, y se aplica después, en una sola pasada.
- No correr pruebas, `coqc` ni `check.sh`. Leer `.v` y artefactos sí.
- Leer el tramo entero, línea por línea; no por grep. El grep es para verificar.
- Notas en castellano, con la cadencia de STYLE_GUIDE §XXIII: frases de unas veinte palabras.

## Tramos

| # | Notas | Qué lee |
|---|---|---|
| 01 | `01-puerta-y-meta.md` | paper, líneas 1–490: resumen, §1–§3 |
| 02 | `02-continuacion-y-cierre.md` | 491–1233: §4–§7 |
| 03 | `03-apendices-A-D.md` | 1234–1847 |
| 04 | `04-apendices-F-I.md` | 1848–2538: F–I (E lo leyó el 03) |
| 05 | `05-J-K4.md` | 2539–3161: J, la entrada del K, K.4 |
| 06 | `06-K1-K7.md` | 3162–3699 |
| 07 | `07-K8-K12.md` | 3700–4131 |
| 08 | `08-K13.md` | 4132–4830 |
| 09 | `09-K14-K26.md` | 4831–5239 |
| 10 | `10-L.md` | 5240–5976 |
| 11 | `11-M-N-O.md` | 5977–6688: M, N, O, referencias |
| 12 | `12-serie-1-5.md` | volúmenes 1–5, en orden |
| 13 | `13-serie-6-9.md` | volúmenes 6–9, en orden |
| 14 | `14-puerta-del-proyecto.md` | `README.md`, `manuscript/GUIA_DE_LECTURA.md` |
| 15 | `15-nucleo.md` | `NUCLEO.md`, sólo contradicciones con el paper |

Los números de línea son los del paper al empezar el relevo (6.688 líneas).
