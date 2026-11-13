# Lectura completa por relevo: la esencia, el peso y el ruido (2026-11-12)

El autor: «do it again, but read all, persist the finding, learning and plan». La segunda vuelta
(`../esencia-ruido-2026-11-12.md`) midió el paper por script y leyó sólo la puerta y §4.5. Esta lee
todo: el paper entero en once tramos consecutivos y la serie en dos, en orden. Cada lector escribe sus
notas en este directorio, `NN-tramo.md`. La síntesis es `../esencia-completa-2026-11-12.md`.

## El origen, contra el que se lee

El primer borrador (`git show af11d5a:manuscript/paper.md`, 2.255 palabras) dice la tesis en siete
raíces. Sus palabras:

1. **lewin**: «la conducta es función conjunta de la persona y su entorno, $B=f(P,E)$, pero deja
   "campo", "fuerza" y "barrera" como nociones cualitativas». La atención sale de formalizar a Lewin,
   no al revés.
2. **respuesta**: «lo que decide si una meta es alcanzable no es la distancia ni la presencia de
   barreras, sino cómo responde el entorno cuando uno empuja»; libertad $=1-\beta$.
3. **medir**: «no se infiere por introspección, se mide perturbando la propia conducta»; «si cierra más
   lento… conviene dejar de empujar y cambiar el juego»; conocerla cuesta (control dual).
4. **seguir-jugando** (07-03): «el objetivo de cada jugador no es ganar sino seguir jugando»; la vida
   como secuencia entre nacimiento y muerte.
5. **identidad-cultura**: la rigidez de la persona es su identidad, la del entorno es la norma o
   cultura; socialización y liderazgo.
6. **patron-persona** (07-03): en un autómata celular el tablero es el entorno y un patrón es la persona.
7. **cierre**: «Libre no es quien no tiene barreras, sino aquel cuyo esfuerzo no es cancelado por el
   campo».

El segundo hilo (autómatas, cubo, análisis booleano, el juego lento de las reglas, Clifford) es
legítimo: se nombra, no se corta. Pero no es la tesis.

## Qué anota cada lector, en este orden

1. **Señal**: los pasajes que dicen una raíz o la sostienen, con línea. Esto no se corta.
2. **Texto sobre el texto**: frases cuyo sujeto es el texto (qué muestra, dónde vive, qué es nuevo, qué
   está demostrado, cómo leer), con línea, palabras y si son el único hogar de una afirmación.
3. **Punteros que no ganan su lugar**: frases cuyo contenido es sólo un puntero, o párrafos con más de
   tres punteros.
4. **Repetición**: cada afirmación que el tramo enuncia y que ya se enunció antes (en otro tramo o en
   el mismo). Anotar la afirmación en una línea, **con sus hipótesis**, para que la síntesis encuentre
   las repeticiones entre tramos.
5. **Frases que no ganan su lugar**: más de 40 palabras con una glosa en un aparte; calificaciones que
   no restringen nada; historia del proceso («se corrigió», fechas, «antes decía»).
6. **Peso**: qué del tramo sirve a la tesis, qué al segundo hilo, qué a ninguno. Lo que no sirve a
   ninguno es el candidato más fuerte a salir.
7. **Lo que falta**: una raíz o una imagen del origen que este tramo debería llevar y no lleva.
8. **Propuestas de corte**, cada una con línea, palabras hoy → después, y a dónde va lo que se saca.

Citar con número de línea y a lo sumo 15 palabras textuales. Contar palabras con `wc -w` o con
Python, no a ojo.

## Reglas

- No editar nada fuera del archivo de notas propio. `manuscript/paper.md` sólo cambia con la firma
  del autor.
- No correr pruebas, ni `coqc`, ni `check.sh`: hay una corrida completa en curso.
- Una afirmación sobre la matemática se verifica contra el texto, no se recuerda.
- Las notas siguen la cadencia de STYLE_GUIDE §XXIII: frases de unas veinte palabras, párrafos de menos
  de 120.

## Tramos

| # | Archivo de notas | Líneas de `manuscript/paper.md` | Qué contiene |
|---|---|---|---|
| 01 | `01-puerta-y-meta.md` | 1–570 | resumen, §1, §2, §3 |
| 02 | `02-continuacion-y-cierre.md` | 571–1422 | §4, §5, §6, §7 |
| 03 | `03-apendices-A-D.md` | 1423–1942 | Apéndices A–D |
| 04 | `04-apendices-E-G.md` | 1943–2640 | Apéndices E–G |
| 05 | `05-apendices-H-J-K0.md` | 2641–3297 | Apéndices H, I, J y la entrada del K |
| 06 | `06-K4-K5.md` | 3298–4126 | K.4, K.1, K.2, K.3, K.5 |
| 07 | `07-K6-K12.md` | 4127–4978 | K.6–K.12 |
| 08 | `08-K13.md` | 4979–5787 | K.13 |
| 09 | `09-K14-L.md` | 5788–6948 | K.14–K.25 y el Apéndice L |
| 10 | `10-M-N.md` | 6949–7437 | Apéndices M y N |
| 11 | `11-O-referencias.md` | 7438–7841 | Apéndice O, referencias, material suplementario |
| 12 | `12-serie-1-5.md` | volúmenes 1–5, en orden | la serie, primera mitad |
| 13 | `13-serie-6-9.md` | volúmenes 6–9, en orden | la serie, segunda mitad |
