# Aplicar la lectura lineal (2026-11-25)

El autor firmó la pasada: «fix them all from root cause, double check before edit». Cada aplicador toma
un archivo de hallazgos `NN-*.md` y lo aplica a su tramo. Antes de leer esto, leer `README.md` (el
brief de la lectura) y la cabecera de `libro.md`.

## Ya aplicado en la sesión principal, no repetir

La Observación 25 y todas sus repeticiones: resumen, §3.1, §6.1 ítem 2, la Observación 25 entera con
su medición, N.10 (tabla y párrafo), su fila del Apéndice O, la tabla de verificación y la cabecera de
`GoalFreedomMeetsContinuation.v`. El archivo nuevo `OneStepContractionTiesTheFreedoms.v` prueba el lazo
de un paso para todo $\eta$, el asintótico cuando la rotación anula un modo lento, y los dos
contraejemplos. Un hallazgo que sólo pide eso está «aplicado en la sesión principal».

## El procedimiento, por hallazgo

1. **Encontrarlo por su texto**, no por su número de línea: el paper cambió desde la lectura.
2. **Verificarlo antes de editar.** Leer el pasaje con sus vecinos y, si es matemática, el `.v` o el
   artefacto. Si el hallazgo resulta falso, se rechaza con la razón. Un hallazgo rotulado «sospecha» se
   verifica primero o se difiere.
3. **Buscar la clase**: grep del mismo defecto en el resto del tramo (y, si es barato, del paper),
   porque los lectores encontraron clases, no instancias.
4. **Corregir la causa.** Si la frase sobredice un teorema, la frase baja a lo que el teorema prueba o
   el teorema sube, nunca un descargo genérico. Una hipótesis que falta se escribe. Un contraejemplo
   que un lector dio y que carga peso se nombra en el texto.
5. **Registrar** en `APLICADO-NN.md`: hallazgo, decisión (aplicado, rechazado, diferido), razón,
   palabras antes → después.

## Reglas

- Editar sólo el archivo del tramo propio (el paper, o el volumen o documento asignado) y el registro.
  Si una corrección necesita tocar otro archivo (un `.v`, `sources/coq-verification-table.md`, una
  prueba), anotarla como «pendiente para la sesión principal» en el registro.
- Nunca escribir a mano un `<!-- id: -->`, un número de conteo (van en `<!--#…-->N<!--/#-->`), ni un
  número de resultado fuera del paper (los volúmenes citan por id).
- No renumerar resultados ni secciones (STYLE_GUIDE §XIII). No renombrar una letra en todo el paper:
  un dueño de más se declara donde aparece, o se renombra sólo dentro del resultado que lo usa.
- Un resultado cuya marca ⊢ queda más ancha que su `.v` baja a ◐ en su fila del Apéndice O, con el
  eslabón que falta, salvo que el enunciado baje a lo que el `.v` prueba.
- Prosa: STYLE_GUIDE §VIII, §IX, §IX-bis, §XIII, §XXIII. Frases de unas veinte palabras. Ningún texto
  sobre el texto nuevo.
- Después de editar el paper, correr **toda** prueba que lo lee, sin tubería:
  `/usr/bin/python3 -m pytest $(grep -lE "paper\.md|PAPER" tests/test_*.py) -q -p no:cacheprovider --deselect tests/test_build_pdf_sources.py::test_site_pdfs_are_built_from_the_current_source`
  y arreglar lo que rompa (un techo de ruido que suba se baja con cortes, nunca subiendo el techo).
  Para un volumen: `pytest tests/test_series*.py tests/test_volume*.py tests/test_essence.py tests/test_layers.py`.
- No correr `coqc`, `check.sh` ni la suite completa.

## Al terminar: leer lo que la pasada escribió

Una pasada de correcciones escribe texto nuevo que ningún lector leyó. La del 2026-11-25 agregó unas
4.150 palabras, y la lectura de verificación del 2026-11-26 (`16-verificacion.md`) encontró 9 errores en
ellas, uno dentro de la Observación 25 reescrita. Así que la pasada termina con un lector más:
- lee en orden cada trozo cambiado, con su párrafo, contra el libro mayor;
- verifica cada nombre de Coq citado;
- se aplica antes de dar la pasada por cerrada.
