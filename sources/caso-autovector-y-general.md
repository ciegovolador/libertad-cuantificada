src: nota de trabajo (derivación)
title: El caso autovector (ideal) y el general — doble atención y destilación
o/: Claude Code

# Identidad: el caso autovector y el general

Nota **intermedia** y **correctiva**. `E p = λ p` (la persona como autovector del entorno)
es un caso **ideal e ilustrativo**: sirve para *nombrar* la identidad (`λ'`) y los regímenes
(módulo de `λ`), pero **casi nunca la persona es un autovector del entorno**. Este archivo
separa el **modelo elegante** (autovector) de la **implementación** (doble atención +
destilación), que es la que opera en el caso general —cuando `v` no es autovector, o cuando
ni siquiera hay autovalores/autovectores útiles—. Notación de `../NUCLEO.md`.

> **Tesis.** La identidad no se **posee** (un hecho espectral dado); se **defiende** (un
> logro activo). Nadie *es* un autovector; a lo sumo uno *se sostiene* como una dirección
> aproximada.

---

## 1. El caso autovector (ideal, raro)

`E p = λ p`: el entorno devuelve a la persona **en su misma dirección**, escalada por `λ`.
La persona es *exactamente* un modo del entorno; su identidad `λ'` (aquí `= λ`) es un hecho espectral, y
los regímenes salen limpios (módulo `<1` absorbe · `=1` preserva · `>1` amplifica).

**Por qué es raro.** Que la dirección de `p` coincida con una dirección propia de `E` es
excepcional: los autovectores son un puñado de direcciones (medida cero) entre infinitas.
Un `p` cualquiera **no** es autovector. Dónde *sí* pasa (aproximadamente): gliders,
osciladores y still-lifes en *Life* —los patrones que sobreviven son justo los "modos"—;
modos normales de un sistema físico. Son la excepción que persiste, no la regla.

## 2. El caso general (`v` no es autovector)

Genéricamente `E p ≠ λ p`: el entorno **rota / cizalla / mezcla** a la persona —sale
transformada en algo que no era, no una copia escalada de sí—.

- **Descomposición.** Si `E` es diagonalizable, `p = Σ cᵢ vᵢ` y `E p = Σ cᵢ λᵢ vᵢ`: cada
  paso repondera las componentes. Iterando, el **autovalor dominante arrastra** la dirección
  de `p` hacia el autovector dominante de `E` (*power iteration*): un `p` genérico
  **converge en dirección al modo principal del entorno** = socialización pasiva, salvo que
  algo lo resista.

**Cuando no hay autovalores/autovectores útiles:**

- **No diagonalizable / defectivo** (bloques de Jordan): sólo autovectores generalizados;
  identidad con deriva.
- **No normal** (`E Eᵀ ≠ Eᵀ E`, y la atención lo es): **crecimiento transitorio** aunque
  todos los módulos de `λ` sean `<1` —una persona puede amplificarse un tiempo en un entorno
  contractivo—. El efecto **por paso** lo dan los **valores singulares** (SVD), no los
  autovalores. **Esto tiene nombre y número en ecología**: la **reactividad**
  (Neubert–Caswell 1997, *Ecology* 78) es exactamente `λ_max(½(J+Jᵀ)) = λ_max(S_J)` — la
  misma `S_J` de la cota de Bendixson del paper (Proposición 5, Apéndice K.8). Cuantifica de
  forma precisa lo que este párrafo describe sólo en prosa. Ver `sources/bibliografia.md §21`
  para la referencia completa.
- **No cuadrado** (espacio-persona ≠ espacio-entorno): no hay autovalores; hay SVD —cuánto
  `E` estira cada dirección de entrada—.
- **Autovalores complejos** (matriz real): no hay dirección real invariante; la persona
  **rota / espirala** (oscilación) en vez de preservarse.
- **No lineal** (softmax): no hay espectro global; se **linealiza localmente** (Jacobiano) →
  autovalores/valores singulares *locales*, y **exponentes de Lyapunov** para el largo
  plazo. El "filo del caos" es Lyapunov `≈ 0`.

**Moral:** en el caso general la identidad no está dada por el espectro. Es un **esfuerzo**.

## 3. La implementación: doble atención + destilación

Cómo se **representa** todo esto (detalle en `formula-sc-transformers.md`). Una cosa es el
modelo elegante (§1) y otra la implementación, que funciona **para cualquier `p`**:

- **Doble atención = el operador `E` (y su dual) representados y aprendidos.** La persona
  atiende al entorno → `b_P`; el entorno atiende a la persona → `b_E`. La atención
  `softmax(QKᵀ/√d)·V` es la forma concreta —general, no-normal, no-lineal— en que `E` actúa
  sobre `p`. **No presupone que `p` sea autovector**: computa la transformación para
  cualquier `p`. Los autovalores/valores singulares aparecen sólo al *linealizar* esta
  atención en un punto.
- **Destilación (teacher EMA) = el mecanismo que defiende una dirección** cuando `p` no es
  autovector. El término `λ'·KL(π_student ‖ π_teacher)` tira a la persona hacia su copia
  lenta: **identidad como esfuerzo**. `λ'` alta = sostiene su dirección contra la rotación
  del entorno (≈ *actuar como* autovector); `λ'` baja = se deja arrastrar al modo dominante
  de `E` (socialización). Igual `μ'` para la norma del entorno.
- Por eso, en la implementación, **`λ'` es la rigidez de la destilación, no un autovalor**.
  En el punto fijo *coinciden* `λ' = λ` (el caso ideal §1); en general `λ'` es cuánto uno **trabaja**
  para permanecer sí mismo. La destilación es lo que *fabrica* un autovector aproximado.

## 4. Regímenes, revisados

- El caso autovector (§1) da los **nombres** (absorbe / preserva / amplifica) como límites.
- En general: la persona **se sostiene** como dirección aproximada (destilación fuerte, `λ'`
  alta) o es **arrastrada** al modo dominante del entorno (destilación débil). El "filo"
  (módulo de `λ` `= 1`, Lyapunov `0`) sigue siendo el borde entre disolverse y explotar,
  pero ahora es un **equilibrio que se mantiene activamente**, no una coincidencia espectral.

## 5. Próximos pasos

El plan de medición (dirección de `p`, barrido de `λ'`, valores singulares de la
atención, Lyapunov, conexión con los autómatas) vive en `analysis/ROADMAP.md` §2 —
única fuente del TODO de implementación.

Referencias: `formula-sc-transformers.md` (atención + destilación), `lewin-former-session.md`
(el juego), `NUCLEO.md` §5.

## 6. Integración a paper.md (Claude Code, 2026-08-06)

§2 de este archivo estuvo casi un mes (desde 2026-07-10) sin reflejarse en
`manuscript/paper.md` — un caso de cobertura asimétrica: el Apéndice B del paper ya
advertía "qué reemplaza al autovalor cuando la linealización deja de valer" para el
régimen no lineal (§ρ/Λ), pero nunca decía qué lo reemplaza *dentro* del régimen lineal
cuando `E` simplemente no tiene autovector real (complejo, defectuoso, no cuadrado/no
normal) — la mitad constructiva de §2 de este archivo, nunca escrita en la voz del paper.
Detectado al vetear `sources/autovaloreAlternativa.md` (un volcado de chat de Gemini que
redescubre tres de los cuatro casos de §2, sin la conexión de reactividad).

**Aplicado:** Apéndice B de `manuscript/paper.md`, párrafo nuevo tras "Tres umbrales, una
frontera" — los tres casos de §2 (complejo → espiral, vía Corolario 1 `γ<0`; defectuoso →
autovector generalizado/cadena de Jordan; no cuadrado/no normal → SVD y reactividad,
Neubert–Caswell 1997 ahora citado como referencia 88) más el ítem 4 de
`autovaloreAlternativa.md` (subespacio invariante `EP=PM`, ausente de este archivo). La
reactividad se cita con cuidado de **no** renombrar la parte simétrica de `E` como `S_J`
—ese símbolo queda reservado al `J=S_J+A` de la Proposición 5— sino como "la misma forma
que `S_J`, aplicada a `E`", para no confundir los dos objetos (el `E` de la
libertad-de-continuación de §4 y el `J` del juego lento de §4.5 son operadores distintos).
