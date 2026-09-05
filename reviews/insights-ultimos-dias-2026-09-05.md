# Los insights de los últimos días, contra el paper (2026-09-05)

**Encargo**: conceptos y paper — buscar los *insights* de las sesiones de los últimos días y
ver qué le hacen al paper.

**Ventana**: 2026-09-01 → 2026-09-05. Unas treinta entradas de sesión en `TODOS.md`, casi todas
del 2026-09-04. **Todo lo de abajo se verificó contra el texto vivo del paper**, no por grep de
nombres: en esta sesión tres greps por nombre dieron falso positivo.

---

## El insight, en una línea

> **La asimetría de acoplamiento se parte en dos ejes que son de *tipo matemático distinto* —
> uno de orden, otro métrico— y esa diferencia de tipo es la RAZÓN de una independencia que
> hoy el paper sólo exhibe con contraejemplos.**

Todo lo demás del arco cuelga de eso.

---

## I1 — el eje de signo es **de orden**; el de magnitud es **métrico**. Y por eso son independientes

`MonotonePursuitSigns.v` (4 resultados).

- **Eje de signo** ($m_{12}m_{21}<0$, lo que la rotación requiere): con $f,g$ **cualesquiera**
  estrictamente crecientes y $\mathrm{vel}_P=f(e-p)$, $\mathrm{vel}_E=g(e-p)$, el criterio
  entero sale en forma de **secantes** (`secant_product_negative`) — **sin derivadas, sin
  linealidad, sin constantes**. Sólo monotonía.
  > *El signo lo da la geometría del hueco, no la forma de la respuesta.*
- **Eje de magnitud** ($|m_{12}|\ne|m_{21}|$, lo que fija la asimetría de libertad): constantes
  de Lipschitz, razones, el descuento $1/R$. Métrico de punta a punta.

**Ninguno puede implicar al otro porque viven en estructuras distintas.** No es una
coincidencia del modelo: es una diferencia de tipo.

### Qué le hace al paper

La **Proposición 8** dice hoy: *«Existen instancias del marco que satisfacen RR1 sin RR2, y
viceversa: ninguna implica la otra»* — independencia **exhibida por contraejemplos**. I1 da la
**razón estructural**: no puede haber implicación porque una condición es de orden y la otra es
métrica. Eso convierte un «he aquí dos instancias» en un «no puede pasar, y este es el motivo».

**Es el único trozo del arco que NO depende de la decisión pendiente** (el P0 de
`reviews/dos-meses-sin-reflejar-2026-09-05.md`: qué cuenta la coordenada escalar del entorno).
El eje de signo *«sale de monotonía sola y no usa norma ninguna»*. El eje de magnitud sí
depende.

**∅ honesto, declarado en la propia fuente**: el criterio de rotación por discriminante es
sobre un **Jacobiano** (derivadas); lo probado es la versión de **secantes**. Pasar de secantes
a entradas del Jacobiano pide diferenciabilidad, y ahí la monotonía estricta da
$b\ge0\ge c$ **no necesariamente estricto** — en el límite diferenciable el signo puede
degenerar a cero.

---

## I2 — la rotación exige entradas fuera de diagonal de **signo opuesto**, en general

`RotationRequiresOppositeSigns.v` (10 resultados). La identidad de anillo
$(a-d)^2+4bc=(a+d)^2-4(ad-bc)$ hace que el criterio de antisimetría **sea** la condición de
discriminante de `RedQueenIndependence.v`; luego **todo** régimen rotacional tiene las entradas
fuera de diagonal de signo opuesto.

### Qué le hace al paper

El paper tiene **el caso especial**, no el general. Tras la Proposición 8 dice: *«exactamente
cuando el acoplamiento escalar es de signo negativo ($\gamma<0$), los autovalores
$\pm\sqrt{ac}$ del caso bilateral se vuelven imaginarios y el sistema oscila»* (Corolario 1,
capa rápida, caso bilateral). La versión general —cualquier régimen rotacional, no sólo el
bilateral— **no está**.

Verificado: «signos opuestos» aparece **una** vez en el paper y es otro objeto (espectro real
de signos opuestos = silla, Corolario 4(i)); «fuera de diagonal» aparece **cero** veces.

Es un sharpening directo de la **Definición 9** y del árbol de decisión del **Corolario 4**, y
—como I1— es norm-free: un hecho de signos y discriminante, sin métrica.

---

## I3 — de dónde salen los signos opuestos: persecución-huida, sin maquinaria

`PursuitGivesOppositeSigns.v` (6 resultados). Los dos jugadores responden al **mismo** hueco
$(e-p)$: el perseguidor lo cierra, el que huye lo abre. Como $p$ entra **restando**, la
respuesta cruzada del que huye lleva el signo dado vuelta: $b=+k_P$, $c=-k_E$, luego
$bc=-k_Pk_E<0$.

Da contenido a la Reina Roja **escalar** (RR1, $\gamma>1$, §3.1) como **origen** del signo que
la Reina Roja **rotacional** (RR2) requiere — sin que eso las vuelva dependientes, por I1.

---

## I4 — la contención **apaga** la rotación (antagonismo) — pero depende de la decisión abierta

`contained_pursuit_budget` / `containment_suppresses_rotation`: un perseguidor **contenido**
tiene las dos cosas —signos opuestos por persecución, magnitudes asimétricas por contención— y
su presupuesto de rotación es $4W_v^2/R$, que **decrece** con $R$.

> **La contención no sólo no causa rotación: la apaga.** Cuanto más grande el entorno frente a
> la persona, más se diluye el acoplamiento cruzado y más difícil es sostener la persecución.

Y de ahí: **no se obtiene dinámica Reina Roja agrandando el entorno**. La persecución es un
ingrediente estructural aparte, y la contención es un **tercer** ingrediente independiente
junto a RR1 ⊥ RR2.

**Pero**: el presupuesto usa el descuento $1/R$, que es exactamente la pieza norm-dependiente.
I4 **cuelga del P0**. No es integrable hasta que se decida qué cuenta la coordenada del
entorno.

Cobertura en el paper: **cero**. «contención» aparece una sola vez y en otro sentido
(«contención del límite», el teorema de *tracking*).

---

## I5 — higiene conceptual: dos casi-errores el mismo día, el mismo mecanismo

No es un resultado, es un patrón que la sesión del 2026-09-04 detectó en sí misma **tres
veces**, siempre en prosa y nunca en un teorema:

1. parámetros del modelo LQ ($a_0,c_0$) leídos como entradas del Jacobiano ($b,c$) — al
   verificarlo a mano, RR2$_{LQ}$ **admite** $a_0c_0>0$, así que la lectura habría sido
   **falsa**;
2. las $n{=}2$ **coordenadas** de claves-cubo leídas como las $R$ **regiones** del entorno;
3. coeficientes de **transporte** ($m_i/s$) leídos como pesos de **atención** ($w_i$).

**Patrón**: dos símbolos con el mismo papel narrativo («los dos parámetros cruzados», «los
pesos») y distinto referente formal. Ninguno llegó a un teorema — la disciplina de tipos de Coq
los mantuvo separados— pero los tres nacieron en la prosa. De ahí salió
`tests/test_weight_family_mixing.py` (137 tests, barrido del corpus limpio).

Vale anotarlo acá porque es **exactamente el mismo mecanismo** que produce C1 y C2 de
`reviews/auditoria-conceptual-2026-09-05.md` (llamar «subjetividad del agente» a $S=V\cdot N$;
anclar percepción/acción en numerador/denominador). La prosa interpretativa corriendo por
delante de lo que la Definición 1 asigna. **Es el modo de falla característico de este
proyecto**, y ya tiene guarda mecánica sólo para la familia de «pesos».

---

## Lo que esto habilita, y lo que no

**Habilita** (sin tocar la decisión abierta): reforzar la Proposición 8 con la razón de tipo
(I1) y generalizar la condición de signo de la Definición 9 / Corolario 4 (I2). Los dos son
norm-free, los dos están mecanizados, y los dos **sharpen resultados numerados que ya existen**
en vez de agregar aparato nuevo.

**No habilita todavía**: todo el eje de magnitud (I4, I5 del arco, techos, fracción
$(R-1)/(R+1)$) — cuelga del P0, que es una decisión del autor y no se deriva.

---

## Plan

| | Acción | Depende de P0 |
|---|---|---|
| **I1** | Añadir a la Proposición 8 la razón estructural: orden vs. métrico, con el ∅ de secantes→Jacobiano declarado | **no** |
| **I2** | Generalizar la condición de signo (rotación ⟹ off-diagonales de signo opuesto) en Definición 9 / Corolario 4 | **no** |
| **I3** | Nombrar la geometría persecución-huida como origen del signo, junto a RR1 | **no** |
| **I4/I5** | Nada por ahora | **sí** |

Nada aplicado. Los tres primeros tocan `manuscript/paper.md` y esperan aprobación explícita.
