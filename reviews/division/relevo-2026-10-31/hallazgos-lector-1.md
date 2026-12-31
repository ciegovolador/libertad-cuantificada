# Findings — reader 1 (paper.md lines 1–1403)

Format: line — quote — why it costs the reader — CONFIRMED/PLAUSIBLE — severity.

## Alta

1. **L1135–1136 vs L1236** — §5: «si sus lazos son simétricos ni siquiera pueden girar; girar requiere, por lo tanto, atención no recíproca»; §6.1(3): «con un lazo propio no simétrico cada jugador ya gira por su cuenta, y el par converge igual (Proposición 25, ◐)». §6.1 says a reciprocal pair with non-symmetric own loops does rotate, so rotation does not require non-reciprocal attention. The «por lo tanto» in §5 only holds with symmetric loops, but the conclusion drops that hypothesis. This is a restatement of Prop 25 that changes its scope, two pages apart. CONFIRMED. alta.

2. **L242 (Def 1) vs Prop 1 (L385–396)** — «La única atadura es $d_v=d_p$ … no coinciden en la Proposición 1: allí las claves son one-hot de dimensión $m$ y las virtudes son escalares». In Prop 1 the virtues are scalar ($d_v=1$), but the query $N=\delta_{i^\star}\in\mathbb R^m$ comes from `enc`, not from $W_q p$ with $p\in\mathbb R^{d_v}$. Prop 1 therefore also breaks the $d_v=d_p$ tie that Def 1 calls its only constraint. The text excuses this by the replacement update, but Def 1 justified the tie by the residual update. The sentence offers Prop 1 as an instance of Def 1 when it is not one literally. PLAUSIBLE (the definitions taken literally, CONFIRMED). alta/media.

3. **L1047** — «los **teoremas** (todo lo marcado ⊢/◐ en el Apéndice O)». This contradicts L115–117: «∅ dice sólo que no hay archivo Coq, no que falte la demostración: puede estar en el texto». Under the §1 convention, an ∅ result can be a theorem proved in the text. The falsifiability taxonomy reuses the Coq marks as the theorem/non-theorem line, which the paper had explicitly forbidden. CONFIRMED. media-alta.

## Media

4. **L46–48 (Resumen), L194 (tabla §1.1) vs L1120–1125 (§5)** — The abstract and table say «virtudes que leen la clave … parte simétrica de $W_qW_v$». §5 says «clave y valor leídos del mismo token, canal lineal … también con la copia lenta viva». The hypothesis is worded three ways, and «canal lineal» is missing from the abstract. Also, under Def 1, $W_qW_v\in\mathbb R^{d\times d_e}$ has a symmetric part only if $d=d_e$, an unstated condition. The reader cannot tell whether these are the same hypothesis. CONFIRMED (the dimensions); PLAUSIBLE (the hypothesis drift). media.

5. **L215 vs L19–20, L107, L203** — «la libertad instantánea de un agente es su subjetividad sobre sus condiciones, $S/C$». L203 and Def 2 make $(V\cdot N)/C$ the **conducta**. So «libertad» now names the behavior $b$, a third sense next to the two components, and L107 insists on «no una tercera libertad». The phrase is never resolved. CONFIRMED. media.

6. **L659–660** — «Un paso de $b$ … puede cambiar lo **intangible** (el enrutamiento: … $W_q$ y $W_k$)». A step of $b$ updates the state $p$ (Def 1, §2.2). L368 says «En todo esto las reglas $W$ están fijas». The rules change only in the slow game. CONFIRMED. media.

7. **L363 (Nota)** — «Los parámetros $\lambda', \mu'$ gobiernan la **auto-destilación** (identidad/norma a escala lenta de aprendizaje)». But $\lambda'$ enters the fast state map $F$ (L346, rules fixed). «Escala lenta de aprendizaje» is the name §1 and §4.5 give to rule rewriting (the slow game), so the two timescales collide. PLAUSIBLE. media.

8. **L641/L655 vs L368, Prop 4** — The table ties perception (rewriting $W_q,W_k$, «en los parámetros (lento)») to continuation $|\lambda|$. But $|\lambda|$/$\rho(D_xF)$ is computed with the rules fixed (L368, Prop 4). The freedom measured at fixed rules is read on the route that moves the rules. It is flagged as a «lectura», but the reader gets no bridge. PLAUSIBLE. media.

9. **L967 vs L1074** — «Proposición 7(ii), Apéndice K.8» vs «Proposición 7(i), Apéndice K.18». One proposition sits in two appendices, and one of these is likely a typo. CONFIRMED (inconsistent text). media.

10. **L1196** — «la Proposición 8 … da la razón por la que ninguno puede implicar al otro». Prop 3(iv)/Cor 1 (L755–757, L864–866) show that with $a=1$, $|\gamma|$ determines $|\lambda|=\sqrt{|\gamma|}$, and §4.4 says «no lo son [independientes]». «Ninguno puede implicar al otro» needs a scope qualifier. PLAUSIBLE. media.

11. **L880–882** — «si alineado, la tasa propia de la brecha es un autovalor del mapa acoplado. Lo que se hereda es el cruce —tasa $=0$ donde $|\lambda|=1$—». If the rate *is* an eigenvalue, rate $=0$ means $\lambda=0$, not $|\lambda|=1$. L1066 later clarifies that the multipliers are $1\mp\eta\cdot$tasa. At the point of reading, the sentence is self-contradictory. CONFIRMED (at L882). media.

12. **L994 vs Def 3** — «una variable escalar $u$, la fracción de la cultura de $E$ adoptada de $P$». In Def 3, $u$ is the target's effort $u(v)$, and L1013 then measures «la pendiente $\gamma$» in the same subsection. That leaves the reader asking whether $\gamma=u'(v)$ uses this $u$. CONFIRMED. media.

13. **L34–36 vs L97 vs L192** — The abstract says rules «que se factorizan como una vecina por una función no balanceada y no constante de las demás fallan en algún vecindario **a temperatura alta**». The intro says «una familia de reglas **separables por coordenada** falla **necesariamente**», and the table says «falla el redondeo». The restatements drop the high-temperature scope. «Separable» also suggests an additive split, while the abstract says a product. PLAUSIBLE (check Cor 6 in L.4). media.

14. **L1061–1062** — «Sostenidas en instancia propia —las únicas que salen de un teorema propio y no de una extrapolación». The next group (L1075) contains Observación 8, which is ⊢ (L195, L1313). So group 1 is not «las únicas» that come from an own theorem. CONFIRMED. media.

15. **L1037–1038** — «quién gana lo fija el acoplamiento … Esa segunda mitad es resultado de este marco». No result in the text so far states who wins a coupled game. It is a grandiose claim without a cited result, and it also sits uneasily with L909 («ninguno … juega para *ganar*»). PLAUSIBLE. media.

## Baja

16. **L578** — Prop 2: «el sesgo es $\gamma(\xi)-\gamma(v_0)=O(\Delta v)$ y depende de la curvatura $u''$». Only $C^1$ is assumed, so $u''$ need not exist and $O(\Delta v)$ needs $\gamma$ Lipschitz. $v_0$ is not defined in the statement. CONFIRMED. baja-media.

17. **Symbol overloads** (CONFIRMED, baja each; together media):
    - $\rho$ has four meanings: spectral radius; $\tanh(1/(nT))$ (L42); size of the symmetric part (L1074); the parameter in Cor 2 (L1084).
    - $\kappa$ has three: $\kappa_0$ (L956); the antisymmetric size (L1074); $\kappa(P,E)$ (L1376).
    - $\mu$ as weight decay is used undefined (L973, L1082), next to $\mu'$ and $\mu_{\rm cult}$.
    - $m$ has three: number of neighborhoods (L388); penalty degree (L1259); «$m=2$» rule parameters (L1305).
    - $\beta$ has two: EMA rates (L352) and inverse temperature (L1263).
    - $s$ has two: brecha and ray scale (L1263).
    - $g$ has two: $\|b^P\|$ (L1000) and gap (L1294).
    - $b_1b_2$ are gains (L1074), next to behavior $b$.
    - $C$ is also a «repertorio centrado» matrix (L1073).

18. **Used before defined**: $\Lambda$ (L727, defined L834); $\langle s\rangle,\langle/s\rangle$ (L456, L860, defined L907); «Reina Roja» (L323, defined in the L505 table); «claves» (L242; Def 1 says «condiciones», and $Q,K$ in Obs 1 are never mapped to $N,C$); $\Theta$ (L1067), $\delta$ (L1207), $D_l$ (L1277) and $n$ in «crece como $n^2$» (L1319) are never defined in the chunk. CONFIRMED. baja.

19. **§4 roadmap L667–671** lists §4.1–§4.5 only. §4.6 exists (L986) and is cited earlier (L625, L709). CONFIRMED. baja.

20. **L449, L536, L624, L884, L1090, L1292** — Apéndice O (the per-result status table) is cited as the place where content lives: the impossibilities, the melting temperature, the T>0 margin, mechanizations. The reader is sent to a ledger for mathematics. PLAUSIBLE (depends on O). baja.

21. **L177, L946** — «§6.3 ordena los dos [Obs 14, 15]» and «(§6.1, §6.3)». A prior restructure dissolved a §6.3; a later reader should confirm §6.3 exists and does this. PLAUSIBLE. baja (alta if absent).

22. **L1029** — «el juego de dos matrices de §2.2 es su generalización natural». This contradicts L475–477 («ninguna definición liga la curva de reacción a las matrices … ejes independientes por no especificación»). CONFIRMED. baja.

23. **L1269** — «quita las **dos** obstrucciones». §4.5 (L969–970, L981) said the first is evaded and the other two are repaired, and that the quadratic penalty removes «la silla». It is unclear which two are meant. PLAUSIBLE. baja.

24. **L1191–1193** — «Las relaciones **medidas** … ésta una identidad de forma cerrada del instrumento (Apéndice N, ítem 10)». A closed-form identity is not a measurement, and an open-problems item is odd as the source for an identity. PLAUSIBLE. baja.

25. **L399** — «semi-conjugación en el límite … una bisimulación funcional en el sentido coalgebraico». A limit-only semiconjugacy is not a bisimulation, which must hold at each step. This looks like an overreaching label. PLAUSIBLE. baja.

26. **L631** — «$\lambda=1$ la configuración quieta, $\lambda=-1$ el oscilador». This covers period-2 oscillators only. It also sits awkwardly next to the same anchor saying that around a formed identity continuation is $\rho<1$, not $|\lambda|=1$. PLAUSIBLE. baja.

27. **L1075** — The Estado column lists Obs 8's premises as «virtudes centradas; consulta cerca de la identidad; $V_i$ a menos de $r^*$». It drops «claves que llenan el espacio ($\Sigma_C\succ0$)» from the statement in the same row. CONFIRMED. baja.

28. **Repetition**:
    - The life2vec precision (encoder, masked, mortality downstream) appears three times: L154–156, L916–920, L1390–1393.
    - «Variedad central / en el filo la linealización no decide» appears three times: L831–833, L838–839, L894–897.
    - Intro L151 lists the cell statuses without «imposible», while L1366 adds it.
    CONFIRMED. baja.
