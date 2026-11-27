# La esencia, octava pasada: el origen entero contra hoy (2026-11-25)

El autor: «double down on the review of these two early versions and compare with current, gimme an
extensive review for what we are missing, we want to see the essence of this work. lets cut the fat.
reduce noise to signal. every word should earn his place on the writings».

La séptima pasada (`../esencia-septima-2026-11-19.md`) leyó entero el primer borrador y sólo la puerta
de `2ab3148`. Esta lee enteros los **dos** textos tempranos y la sesión de la que nacieron:

| Fuente | Cómo obtenerla | Palabras |
|---|---|---|
| la sesión, 2026-07-02 | `git show af11d5a:sources/lewin-former-session.md` | 888 |
| el primer borrador, 2026-07-02 | `git show af11d5a:manuscript/paper.md` | 2.255 |
| la síntesis, 2026-07-03 | `git show ae06e4f:manuscript/paper.md` | 5.628 |

La síntesis del 07-03 no se había leído entera en ninguna pasada. Es la que agrega $(V\cdot N)/C$, la
vida como secuencia entre ⟨s⟩ y ⟨/s⟩, «seguir jugando», la persona como autovector del entorno, la
tabla de los puntos $0$ y $1$, el autómata con el patrón como persona, la irreducibilidad como
no-introspección y las dos rutas de la inferencia activa como las dos libertades.

## Qué anota cada lector, en este orden

1. **Ideas del origen en el tramo**: para cada idea de los tres textos que el tramo trabaja, cita la
   línea y di su forma hoy (conservada, fortalecida, transformada, invertida, enterrada). Si el tramo
   debería llevar una idea del origen y no la lleva, anótalo.
2. **Grasa, frase por frase**. Una frase gana su lugar si enuncia, demuestra, delimita (un alcance que
   restringe algo) o da la imagen de una raíz. Todo lo demás es candidato:
   - texto sobre el texto (qué muestra, dónde vive, qué es nuevo, cómo leer);
   - repetición de una afirmación ya enunciada (anótala **con sus hipótesis**, para cruzar tramos);
   - historia del proceso (fechas, «antes decía», «se corrigió», «ya no»);
   - calificación que no restringe nada («exacta, no aproximada», «sin inflar», «conviene notar»);
   - punteros: una frase cuyo único contenido es un puntero, o un párrafo con más de tres;
   - glosa entre rayas que sólo repite.
3. **Propuestas de corte**: línea, el texto de hoy (≤15 palabras textuales), palabras hoy → después
   (contadas con Python), la reescritura propuesta entera cuando sea una reescritura, y adónde va lo
   que sale. Nunca cortes un enunciado, una hipótesis ni un alcance sin otro hogar: verifica el otro
   hogar con grep y di dónde está.
4. **Peso**: palabras del tramo que sirven a la tesis, al segundo hilo, a ninguno.
5. **Las tres propuestas que más esencia devuelven por palabra cambiada**, al final.

## Reglas

- No editar nada fuera de tu archivo de notas. `manuscript/paper.md` y los volúmenes sólo cambian con
  la firma del autor.
- No correr pruebas, ni `coqc`, ni `check.sh`.
- Una afirmación sobre la matemática se verifica contra el texto, no se recuerda.
- Las notas siguen STYLE_GUIDE §XXIII: frases de unas veinte palabras, párrafos de menos de 120.
- Al final de tus notas, una línea de cobertura: qué leíste entero y qué no.

## Tramos

| # | Archivo de notas | Qué contiene |
|---|---|---|
| 00 | `00-cuerpo.md` | resumen, §1–§7 (`manuscript/paper.md` 1–1247), leído en la sesión principal |
| 01 | `01-apendices-A-J.md` | Apéndices A–J (1248–2695) |
| 02 | `02-K-primera.md` | Apéndice K, 2696–4000 |
| 03 | `03-K-segunda.md` | Apéndice K, 4001–5331 |
| 04 | `04-L-M-N.md` | Apéndices L, M, N (5332–6458) |
| 05 | `05-serie.md` | los nueve volúmenes, `manuscript/volumen-*.md`, en orden |

Los números de línea son los de `manuscript/paper.md` el 2026-11-25.
