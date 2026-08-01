src: síntesis
title: candidatos de interpretabilidad mecanicista para leer p, E, S, C en un modelo real
o/: manuscript/paper.md §5 ítem 8, relocalizado desde el cuerpo (2026-07-31, ver
    reviews/ para el audit que lo motivó) — ninguno de estos métodos fue evaluado aquí
    contra el marco S=V·N/C; son el puente instrumental que falta, no una validación.

## El problema

Todo el marco de `manuscript/paper.md` asume que la persona, el entorno, la valencia
$\alpha$, la regla $S$ y las condiciones $C$ son objetos legibles. En un modelo real
(una red de atención entrenada, no el juego de reglas idealizado del paper), leerlos
exige interpretabilidad mecanicista — inferir, desde los pesos y activaciones, qué
computación está corriendo realmente.

## Candidatos, cada uno con método propio

**Lente de Jacobiano (*J-lens*, "espacio-J") — Gurnee et al. (2026).** Localiza, para
cada token del vocabulario, el patrón de activación que más eleva su probabilidad, y
encuentra que ese mismo patrón es el que el modelo usa para razonar en silencio y
también puede verbalizar. Nombre potencialmente confuso: el "espacio-J" de Gurnee et
al., sobre activaciones, no es el $J=S_J+A$ de `paper.md` (§4.5.5), sobre reglas —
comparten letra, no referente. (Este aviso de homónimo permanece en el cuerpo del
paper, §5 ítem 8, porque colisiona con notación que el lector ya tiene puesta.)

**Diccionarios dispersos de rasgos monosemánticos — Bricken et al. (2023).**
Descompone las activaciones de un modelo de lenguaje mediante *dictionary learning*
disperso, buscando direcciones que correspondan a conceptos individuales
("monosemánticos") en vez de mezclas polisemánticas — el problema de superposición
que hace difícil leer una activación como "la persona lee su propia valencia $\alpha$".

**Marco matemático de circuitos de atención — Elhage et al. (2021).** Formaliza los
bloques de atención y MLP de un transformer como un cálculo composicional de
subespacios (*residual stream*, *QK circuit*, *OV circuit*), la base técnica que los
dos candidatos anteriores extienden.

**Trazado causal / edición dirigida de asociaciones factuales (ROME) — Meng, Bau,
Andonian y Belinkov (2022).** Localiza, mediante intervenciones causales capa por
capa, dónde vive una asociación factual específica dentro de un modelo, y muestra que
editarla ahí (sin reentrenar) cambia el comportamiento de forma dirigida — un método
concreto para pedirle al modelo "mostrame dónde vive esta variable", no sólo observarla
pasivamente.

## Prescripción

Comparar el Jacobiano de activaciones (J-lens, Gurnee et al.) con el $J=S_J+A$ del
juego de reglas de este paper y ver qué subespacios, si alguno, coinciden. Ninguno de
los cuatro métodos fue corrido contra este marco; esto es un mapa de candidatos, no un
resultado.
