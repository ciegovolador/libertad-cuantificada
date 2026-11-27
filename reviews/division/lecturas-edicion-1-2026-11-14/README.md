# Lecturas para la edición 1 (2026-11-14)

El autor: «read the whole project». Es el paso 3 del camino a `edicion-1`
(`../editorial-monografias-2026-11-13.md`, §6): cada pieza terminada pasa una lectura de recién llegado y
una de árbitro hostil (skill editorial-review, §5, §7 y §7b). Las piezas son las que define
`analysis/monographs.py`, leídas como se publican: `artifacts/monografias/<pieza>.md`, con su puerta y
los enunciados que usan. La serie se lee en `manuscript/volumen-*.md`, en orden.

Trece lectores, uno por tramo. Ninguno edita nada: sólo escribe su archivo de hallazgos en este
directorio. Después, cada hallazgo se verifica contra el texto antes de arreglarlo.

## Qué hace cada lector, en dos papeles

**Recién llegado** (sin contexto del proyecto). Anotar:
- lo que la pieza usa sin definir: un símbolo, un término o un resultado;
- dónde se pierde el hilo;
- toda oración que no se entienda en una lectura;
- si la puerta («Qué promete») cumple lo que la pieza hace.

**Árbitro hostil** (skill editorial-review §5). Por cada afirmación que suena demostrada:
- ¿remite a un resultado numerado? ¿Su marca en el Apéndice O es ⊢?
- ¿el enunciado del paper y el del Coq tratan los mismos objetos: ruido, esperanza, cuantificadores,
  necesidad o suficiencia, qué variable? El Coq está en `coq/theories/`, y el archivo lo nombra la fila
  del Apéndice O.
- ¿un número de un ejemplo sale de un script? ¿Una cota suficiente se presenta como el límite real?
- ¿el crédito al trabajo previo está, con su identificador?
- ¿hay dos oraciones que se contradigan, dentro de la pieza o con el resumen y §1 del paper?

## Formato del hallazgo

Cada hallazgo en una tabla: gravedad (alta, media o baja) | dónde | qué dice | qué está mal | evidencia.
- **Dónde:** la línea en `manuscript/paper.md` o en el volumen, buscada con `grep -n`.
- **Qué dice:** una cita de 15 palabras como mucho.
- **Evidencia:** lo que leíste para comprobarlo: el `.v`, el script o la otra oración, con su línea.

Un hallazgo que no se pudo comprobar se marca «sin verificar». Al final, una línea de cobertura que
diga qué leíste entero.

## Reglas

- No editar nada fuera del propio archivo de hallazgos.
- No correr `coqc`, `check.sh` ni la suite.
- No adivinar: un hallazgo sin evidencia es una pregunta, no un hallazgo.

## Tramos

| # | Archivo de hallazgos | Qué lee |
|---|---|---|
| 01 | `01-articulo-a.md` | `artifacts/monografias/articulo.md`, líneas 1–519: puerta, resumen, §1–§3 |
| 02 | `02-articulo-b.md` | `articulo.md`, 520–1278: §4–§7 |
| 03 | `03-articulo-c.md` | `articulo.md`, 1279–1804: Apéndices B, C, D, G |
| 04 | `04-juego-lento-a.md` | `juego-lento.md`, 1–1007: puerta, lo que usa, K, K.4, K.1–K.3, K.5 |
| 05 | `05-juego-lento-b.md` | `juego-lento.md`, 1008–1755: K.6–K.12 |
| 06 | `06-juego-lento-c.md` | `juego-lento.md`, 1756–2485: K.13 |
| 07 | `07-juego-lento-d.md` | `juego-lento.md`, 2486–3143: K.14–K.25, L.1–L.2 |
| 08 | `08-reglas-de-automatas.md` | `reglas-de-automatas.md` entero |
| 09 | `09-instancia-y-lecturas.md` | `instancia-medida.md` y `lecturas.md` enteros |
| 10 | `10-aparato-a.md` | `aparato.md`, 1–432: A, I, N |
| 11 | `11-aparato-b.md` | `aparato.md`, 433–823: O, referencias, material suplementario |
| 12 | `12-serie-1-5.md` | volúmenes 1–5, en orden |
| 13 | `13-serie-6-9.md` | volúmenes 6–9, en orden |
