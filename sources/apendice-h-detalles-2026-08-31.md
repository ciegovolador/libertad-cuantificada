# Apéndice H — detalles recortados (2026-08-31)

Este archivo preserva los desarrollos completos de H.8, H.9, H.10 y H.15 que fueron condensados en `manuscript/paper.md` tras la revisión ruthless 2026-08-31 (P1-4: Apéndices como programa, no resultados). El cuerpo del paper mantiene sólo el enunciado y la prescripción; las demostraciones y la taxonomía Johari viven aquí para no alargar el artículo.

Fuente viva: `manuscript/paper.md` Apéndice H (líneas ~2323-2580 en versión 2026-08-31 previa al recorte). Si `paper.md` y este archivo divergen, `paper.md` manda para el enunciado y este archivo para el detalle.

---

## H.8 — Complejidad combinatoria (desarrollo completo)

No es una identificación con la literatura económica — es una lectura en abstracto de la que la economía es sólo una instancia. El principio, en cualquiera de sus dominios (reglas, tokens, formas): **un producto complejo no se genera desde cero; se genera combinando productos más simples que ya existen como building blocks.** En este paper eso ya está presente dos veces, sin nombre común hasta ahora: $S = V\cdot N$ (Definición 2) es, literalmente, una combinación de los tokens $V,N$ del lado de la percepción; las condiciones $C_i := W_k e_i$ (Definición 1) son los tokens del lado de la capacidad, y la conducta $b=\sum_i w_i V_i$ es un producto sobre esa combinatoria. Wolfram/Conway dan la misma idea del lado de las reglas.

**La segunda mitad** ya está en el cuerpo, con nombre propio. Apéndice D (Nota, "seguir jugando es maximizar opcionalidad") ya identifica que el objetivo no es sólo *no morir*, es maximizar el **empoderamiento** $\mathfrak{E}$ (Klyubin et al. 2005; cota $\mathfrak{E}\le\ln|\mathcal A|$). Esa cota **es** la complejidad combinatoria leída como techo: más tokens recombinables es más techo para $\mathfrak{E}$.

Falta para ser resultado: (i) formalizar la "combinatoria de tokens" como objeto único; (ii) verificar si $\mathfrak{E}$ crece monótonamente con "cuántos productos complejos son alcanzables" en el caso LQ (Prop. 9); (iii) percolación explosiva como candidato para crecimiento a saltos.

---

## H.9 — Distancia de edición de Levenshtein (desarrollo completo + Johari + Addendum)

**Advertencia previa:** nada aquí postula una forma "deseada" $C'$ como objeto dado externamente — eso sería metafísica de diseño, exactamente lo que la Definición 6 evita al clasificar destinos por el comportamiento de la órbita, no por comparación contra un ideal previo.

F.1 (Prop. 17) ya construye la métrica de bisimulación plena (Kantorovich) para el kernel de un paso — mismo tablero, Hamming como métrica base — y Prop. 18 la extiende a trayectorias de tablero acotado; lo que queda abierto es el tablero no acotado. Levenshtein generaliza Hamming cuando los soportes tienen tamaño distinto (p. ej. glider 5 celdas vs block 4 celdas, Gardner 1970).

> **Lema (H.9', demostrado).** Sea $\mathcal P$ el conjunto de configuraciones 1D de soporte finito sobre el alfabeto $A$, módulo traslación, representando cada clase $[C]$ por su palabra de soporte $w(C)\in A^*$ (del primer al último símbolo no-quiescente). Entonces $\bar d([C],[C']) := d_{Lev}(w(C),w(C'))$ está bien definida y es una métrica en $\mathcal P$; y si $|w(C)|=|w(C')|$, $\bar d \le d_{Ham}$.

*Demostración:* $w(C)$ invariante por traslación; axiomas heredados de $d_{Lev}$ en $A^*$ (Levenshtein 1966); cota contra Hamming por guion de sólo sustituciones. $\blacksquare$

> **Corolario (compatibilidad con Prop. 16).** Para $T<T^\star$ (Prop. 16(iii)), $\psi\circ G_{att}(T)\circ\phi = F_{CA}$ exactamente, luego $d_{Ham}=0$ y $\bar d=0$.

Para Conway (2D) hace falta linearización de grilla; no invariante a rotación — glider rotado 90° puede dar $d_{Lev}\neq0$ pese a ser misma forma cualitativa. Falta extender cociente a grupo diedral.

**Matriz Johari** (Luft e Ingham 1955; Rumsfeld 2002): taxonomía conocido/desconocido — por ahora no es proposición demostrable: Def. 1 no define objeto único $C$ (sólo familia $C_i:=W_k e_i$), así que las cuatro celdas no tienen espacio medible del que ser partición. Es lente sobre por qué $S$ y $C$ ya son distintos. **Conocido-conocido / conocido-desconocido** = $S=V\cdot N$ (percepción); **desconocido-conocido** = $C$ (sustrato, $\hat C$ vs $C$); **desconocido-desconocido** = $E$ (entorno que se reorganiza fuera del espacio de hipótesis, razón de atención y auto-destilación $\lambda',\mu'$).

Falta: definir $d_{Lev}(C_t,\tilde C)$ y verificar compatibilidad con Prop. 16; promover $C$ a objeto formal antes de $\hat C$; cota para celda desconocido-desconocido.

**Addendum — distancia ponderada por embedding:** sea $\phi:A\to\mathbb R^d$ con $\phi(a)\neq\phi(b)$ para $a\neq b$ y $\phi(a)\neq0$, $\phi(\varepsilon):=0$, costo $c(x,y):=\|\phi(x)-\phi(y)\|$ sobre $A\cup\{\varepsilon\}$, $d_\phi$ la distancia de edición ponderada inducida.

> **Lema (métrica ponderada, demostrado).** Bajo hipótesis de arriba, (i) $c$ es métrica en $A\cup\{\varepsilon\}$; (ii) $d_\phi$ es métrica en $A^*$ (Wagner y Fischer 1974); (iii) cocientando por traslación, $\bar d_\phi$ bien definida en clases $[C]$.

Con $\phi=W_k$ da distancia entre formas ($C$); con $\phi=W_v$ da distancia entre virtudes ($S$). Para 2D falta cocientar por rotación.

---

## H.10 — Alcanzabilidad de Kalman (desarrollo completo)

Apéndice B/Prop. 4 decide libertad-de-continuación por $\rho(J)$; $E_\lambda$ es la dirección que decide si la continuación converge/cicla/escapa. Pero $b=\sum_iw_iV_i$ sólo apunta dentro de $\mathcal V:=\text{span}\{V_a\}$ (Def. 1). Si $E_\lambda\not\subseteq\mathcal V$, hay direcciones que decide la continuación que ningún token puede alcanzar — instancia estática del criterio de Kalman (1960; Kalman 1963).

> **Lema (codimensión de generación, demostrado).** Sea $\mathcal V:=\text{span}\{V_a\}\subseteq\mathbb R^d$ y $E_\lambda\subseteq\mathbb R^d$ el autoespacio de $J$ asociado a $|\lambda|=1$. Definir $g(\mathcal V,E_\lambda):=\dim E_\lambda-\dim(E_\lambda\cap\mathcal V)$. Entonces: (i) $g\ge0$, $g=0$ syss $E_\lambda\subseteq\mathcal V$; (ii) agregar token $a^*\notin A$ con $V_{a^*}\notin\mathcal V$ nunca sube $\dim(E_\lambda\cap\mathcal V)$ en más de 1, y lo sube en exactamente 1 si $V_{a^*}\in E_\lambda\setminus\mathcal V$; (iii) mínimo tokens para $g\to0$ es exactamente $g$, elegidos de base de complemento — cota ajustada si elección libre en $E_\lambda$, si restringida a imagen real de $W_v$, $g$ es sólo cota inferior.

Falta: condiciones sobre $W_v$ para cota ajustada; Hautus (1969) como alternativa; relación con empoderamiento.

> **Corolario (dimensión obstruye bisimulación exacta).** Sean $A,B$ dos instancias de Def. 1 con $n_A:=\dim\mathcal V_A$, $n_B:=\dim\mathcal V_B$. Si $n_A\neq n_B$, ningún mapa lineal $T:\mathcal V_A\to\mathcal V_B$ es a la vez inyectivo y sobreyectivo: ninguna bisimulación exacta lineal puede existir. Dimensión certifica no-bisimulación sin examinar dinámica.

*Demostración:* rango-nulidad. $\blacksquare$

$g(\mathcal V_A,\mathcal V_B)$ mide cuánto de $B$ queda fuera de $A$; $g=0$ en ambas direcciones necesario no suficiente para bisimulación exacta. Props. 17/18 no necesitan esto (mismo codebook). Misma condición de rango aparece como "generación afín" en Obs. 11 para $\{C_i\}$ — instancia distinta, mismo rango.

---

## H.15 — La red de $S$ (desarrollo completo)

Tokens $\{V_a=W_ve_a\}$ forman nube con métrica $c(a,b)=\|V_a-V_b\|$ del Addendum H.9 — red de $S$ en sentido literal: nodos perfiles de virtud, aristas distancia euclídea. Completa tríada: red de $p$ (mérito), red de $E$ (mundo pequeño), red de $C$ (complejidad económica); faltaba $S$.

Caracterización dinámica modesta: por Obs. 4 (Ap. C) y Obs. 5 (Ap. K), nodos $\{V_a\}$ **fijos** a dos escalas; lo que evoluciona es medida $w_t$ que fluye sobre él, con $b=\mathbb E_{w_t}[V]$ como baricentro móvil y, en $T\to0$, vértice que salta (Corolario F.1). Cantidades estáticas (grado, centralidad) sin dinámica rápida; la que sí la tiene es dispersión $\mathrm{Var}_w(V)=\tfrac12\sum_{i,j}w_iw_j\|V_i-V_j\|^2$ (Ap. C). Único mecanismo que mueve esqueleto es inserción de símbolo nuevo $V_{a^\star}$ — cambia $\mathcal V$ (H.10) y techo $\mathfrak E\le\ln|\mathcal A|$ (H.8). Ahí la analogía "ECI se mueve al cambiar capacidades" es genuina; no para $S$ de cada paso.

Falta: condiciones sobre $W_v$ para bajar $g$; si complejidad de red de $S$ crece con $\mathfrak E$ en caso LQ.
