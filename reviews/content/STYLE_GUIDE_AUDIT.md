# Auditoría de Estilo — `manuscript/paper.md`

Auditoría de todo el texto de `manuscript/paper.md` (2299 líneas) contra `STYLE_GUIDE.md`
(§I–§VII), fecha 2026-07-10. Alcance: el paper completo (Resumen, Resumen accesible,
Introducción, §1–§5, Apéndices A–I). No se modificó el texto; esto es sólo el hallazgo.

## Veredicto general

El manuscrito cumple la guía de forma consistentemente alta, en particular la regla más
estricta (§IV, demostraciones en apéndice), que se sigue sin excepción en el cuerpo. Los
huecos encontrados son menores y están concentrados en aperturas de apéndice y en el glosario
de algunos símbolos — no en las reglas centrales.

## §IV — Demostraciones en Apéndice, Cuerpo Solo Afirmaciones: **PASA**

Se revisó cada Definición/Observación/Proposición/Teorema/Lema/Corolario del cuerpo
(Introducción a §5 "Alcance, limitaciones y problemas abiertos"):

*   Observación 1 (L298): `*(Verificación: Apéndice F.1.)*` ✓
*   Observación 2 (L387): `*(Formalización: Apéndice F.2.)*` ✓
*   Proposición 2 (L402), Proposición 3 / Corolario 1 (L480, L493), Proposición 4 (L521),
    Lema 2 (L632), Teorema 1 (L735), Proposición 7 (L760), Proposición 8 / Corolario 5
    (L860, L896), Observación 7 / Proposición 17 (L912, L928) — todos con puntero en formato
    exacto `*(Demostración: Apéndice X.n.)*`. ✓
*   Definiciones 1–9: sin puntero (correcto, no lo requieren) y sin mecánica de prueba
    filtrada al cuerpo. ✓
*   Apéndice F: el orden F.1–F.16 replica exactamente el orden de aparición de los
    resultados en el cuerpo, como exige la regla. ✓
*   Apéndices D y E contienen bloques `*Demostración.*` inline (p. ej. L1222, 1250, 1278,
    1305, 1343, 1361, 1399, 1444, 1475, 1576, 1598, 1687) — **no es violación**: la propia
    guía permite prueba inline en apéndices que introducen resultados propios, y el texto lo
    declara explícitamente en L1719–1726.

**Ningún hallazgo que requiera corrección.**

## §I — SOLID / KISS / DRY / YAGNI: sin violaciones significativas

El texto es inusualmente cuidadoso en señalar sus propias redundancias potenciales (avisos
de homónimo entre símbolos reusados, notas explícitas distinguiendo p. ej. Observación 2 de
Proposición 6(iii)). No se detectó SRP/DRY/YAGNI roto.

## §V — Las 5 W: Qué/Por qué presentes; Quién/Cuándo/Dónde ausentes (esperado)

El Resumen y el Resumen accesible responden "qué" (qué se cuantifica) y "por qué" (por qué
falla la lectura estática de la libertad) con claridad. Quién/Cuándo/Dónde son de nivel
institucional/proyecto (respondidos en `STYLE_GUIDE.md` §V mismo, no en el paper) — su
ausencia en el paper **no es un defecto**, es el nivel correcto de la pregunta.

## §VII — Protocolo de Doble Audiencia: cumple, con huecos menores

*   **Capa 0 (Resumen accesible):** presente (L58–71), 4 frases, sin fórmulas, pasa la
    prueba de aceptación de secundaria. ✓
*   **Capa 1 (ancla intuitiva por sección mayor):** §1–§5 abren todas con prosa llana antes
    de la notación formal (§1 L77, §2 L257, §3 L338, §4 L427/434, §5 L955). ✓ **Hueco:**
    los apéndices son más desparejos — Apéndice A (L1042) y Apéndice B (L1075) entran en
    prosa técnica/definicional con poco ablande; Apéndice H.1 (L1965, Definición 6) tiene
    sólo un ancla débil.
*   **Capa 2 (cuerpo riguroso intacto):** rigor bien preservado; hipótesis nombradas
    (H1–H4), límites declarados explícitamente (§4.3, §4.5.8). ✓
*   **Glosario de notación en primera aparición:** la mayoría de los símbolos clave (γ, λ,
    Λ, ρ(J), T, w_i, α_i) llevan glosa en su primera aparición, dentro de la Definición 1 o
    la prosa circundante. **Hueco:** `Z` (L276), `J(θ)` "Jacobiano del juego" (L622) y `Σ`
    (L1261) se introducen con nota de desambiguación de homónimo pero sin glosa intuitiva en
    español llano.

## Acciones — aplicadas 2026-07-10

1. **Ancla de Capa 1 añadida** antes del primer objeto formal en:
   - Apéndice A (frase de encuadre: la tabla es un diccionario de consulta, no lectura lineal).
   - Apéndice B (frase de encuadre: qué reemplaza a $|\lambda|$ cuando la linealización deja de valer, y por qué).
   - Apéndice H.1 / Definición 6 (frase de encuadre: los seis finales cualitativos, en llano, antes de la definición formal).
2. **Glosa de notación añadida** en la primera aparición de:
   - `Z` (Definición 1, §2.1): "la suma normalizadora de todo lo que compite por atención".
   - `J(θ)` "Jacobiano del juego" (Lema 2, §4.5): "quién empuja a quién, y con qué fuerza, cuando ambas reglas cambian a la vez".
   - `Σ` (Proposición 12, Apéndice D): "el efecto indirecto que cada jugador siente a través del reajuste del equilibrio rápido, no de su propio Hessiano".

Ningún cambio tocó la Capa 2 (rigor): las definiciones, notación y enunciados formales
quedaron intactos; sólo se antepuso/insertó prosa de acceso, conforme a la regla de capas de
§VII (nunca reescribir una capa para compensar otra).
