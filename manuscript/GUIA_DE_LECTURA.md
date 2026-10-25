# Guía de lectura

Una página para empezar el paper sin perderse en él. No repite su contenido: dice por
dónde entrar y adónde ir después. Las citas al paper van por identificador estable
(se actualizan solas si el paper se renumera).

## La idea, en tres frases

Una persona que actúa en un entorno se modela como una **atención**: mira las regiones del
entorno, pesa cada una según cuánto se parece a lo que busca, y su conducta es el promedio
pesado de lo que cada región le ofrece. Esa fórmula es exactamente la de los modelos de
lenguaje ([Observación 1][4190e4b7]). Sobre ella se definen y se miden dos libertades
—poder cambiar el mundo ([Definición 4][ecba2324]) y poder cambiarse uno mismo sin
disolverse ([Definición 5][a63e28d0])— y se prueba qué las hace posibles y qué las
rompe.

## Cinco palabras antes de empezar

Todas vienen de la [Definición 1][66f7e1ad]; el [Apéndice A][1cd7ec10] da cada símbolo
en una frase.

| Palabra | Qué es, en llano |
|---|---|
| **necesidad** | lo que la persona busca ahora |
| **condiciones** | la firma de cada región: lo que permite que la necesidad la encuentre |
| **virtudes** | lo que cada región hace cuando la atención la elige |
| **temperatura** | cuán repartida está la atención: baja, elige una sola región; alta, las mezcla |
| **conducta** | el paso que da la persona: el promedio de las virtudes, pesado por la atención |

El eslogan del paper, «(V·N)/C», es esa misma cuenta escrita de otra forma
([Definición 2][35dbd699]): virtudes por necesidad, normalizado por las condiciones.

## Tres caminos

1. **Las dos libertades** (el hilo principal). Leer el cuerpo de corrido: §1 →
   [§1.1][9e4aa38f] (qué se demuestra y qué no) → §2–§4 → [§5][e2d1392b] (alcance y
   problemas abiertos). Los apéndices no hacen falta para seguir el argumento.
2. **Autómatas celulares.** El *Juego de la Vida* de Conway es la misma atención a
   temperatura cero ([Proposición 1][b4d563a4]). Empieza en [§2.3][4acf3771] y sigue,
   con las demostraciones, en el [Apéndice F][f70f4550].
3. **Cuando las reglas también cambian.** Si cada jugador reescribe su propia regla,
   aparece un juego más lento con su propio criterio de estabilidad
   ([Teorema 1][d3eedbcc]). Es el aparato más largo y vive entero en el
   [Apéndice K][c892438e]. Ese apéndice se lee en el orden en que está escrito, no en el
   de su numeración ([K.4][e7bedece] va antes que [K.1][71586fe0]); el propio apéndice lo explica al empezar.

## Qué significan ⊢, ◐ y ∅

Dicen si un resultado está **verificado por computadora** —en Coq, un programa que
revisa una demostración matemática paso a paso—: por completo (⊢), en parte (◐) o no (∅).
**∅ no quiere decir «sin demostrar»**: quiere decir que no hay archivo Coq. La demostración
puede estar en el texto, o puede tratarse de una definición o de algo que no se intentó. Si un resultado está demostrado, es condicional o es una conjetura, se dice
aparte, en su enunciado. La tabla completa, resultado por resultado, es el
[Apéndice O][e6c74be4]; los conteos están en [§6.4][b6bb104b].

## Si querés comprobar algo vos

- **Una demostración en Coq**, sin instalar Coq ni opam: `cd coq && ./check.sh theories/FieldTheory.v`.
  Usa el motor de Coq compilado para el navegador (jsCoq), que se instala una sola vez con
  `python3 analysis/build_coq_web.py`; los detalles, en `coq/README.md`.
- **Todas las pruebas del proyecto**: ver «Cómo correr la suite» en `CONTRIBUTING.md`.
- **Qué falta**: los problemas abiertos, cada uno con lo que haría falta para cerrarlo,
  están en el [Apéndice N][c8ccb8bd].

<!-- Referencias al paper: las genera analysis/doc_refs.py desde manuscript/result-ids.json; no editar a mano. -->
[1cd7ec10]: ref:1cd7ec10-d5aa-4155-a4ce-b6055ec167b0
[35dbd699]: ref:35dbd699-649e-49cc-9e73-bf265112f2d8
[4190e4b7]: ref:4190e4b7-2f98-4bd1-ac26-b6b13b51217c
[4acf3771]: ref:4acf3771-9b2c-449f-bbc1-9f7b64d5dc70
[66f7e1ad]: ref:66f7e1ad-36b7-4dce-a70b-c32e2e96a7a8
[71586fe0]: ref:71586fe0-d00b-4ddf-b708-beeb70010abd
[9e4aa38f]: ref:9e4aa38f-ec28-4cdf-9798-a4772bbc25b0
[a63e28d0]: ref:a63e28d0-0f17-4805-8dc2-1264b499e795
[b4d563a4]: ref:b4d563a4-f4b6-4e96-a42d-92019cee816d
[b6bb104b]: ref:b6bb104b-d67c-4610-8e8c-160c254100ff
[c892438e]: ref:c892438e-ab8d-4848-8727-b074e75748be
[c8ccb8bd]: ref:c8ccb8bd-bf4e-441d-8e03-260b16e452a7
[d3eedbcc]: ref:d3eedbcc-131e-4d62-8af1-cc5caa667c09
[e2d1392b]: ref:e2d1392b-3925-4686-b533-e54eed710af3
[e6c74be4]: ref:e6c74be4-df72-4f92-848f-f2a48ded379f
[e7bedece]: ref:e7bedece-25c1-477d-af1c-c6d3f7a69a99
[ecba2324]: ref:ecba2324-fd38-45c6-b2a8-36f6a53ed2d0
[f70f4550]: ref:f70f4550-1d54-4342-88d8-60c0ed1937bd
