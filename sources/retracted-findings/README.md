# Hallazgos retractados / negativos

Archivos cuya afirmación **central** no sobrevivió chequeo adversarial (o, en el caso de
`second-moment-unification-downgraded.md`, no llegó a proponerse como resultado). No son
ruido — cada uno documenta una vía real que se investigó con cuidado, encontró un error
genuino, y quedó corregida inline con el reporte adversarial completo. Están separados de
`sources/` porque su valor es **prevenir que una sesión futura reintente la misma vía sin
releer primero por qué falló**, no porque sean candidatos activos para aplicar a
`paper.md`.

Antes de reintentar cualquiera de estas ideas, leer el archivo completo — cada uno
documenta específicamente qué se afirmó de más y por qué.

- `acotacion-casi-segura-lambda-prime.md` — LayerNorm/normalización espectral para cerrar
  (H1)/(H2)/(H4): la normalización espectral exacta cae fuera del dominio abierto que
  (H1) exige; LayerNorm nunca se mostró no-expansiva. La parte $\lambda'$ (auto-destilación
  no cierra H4) sí sobrevive, y está Coq-verificada en `LayerNormBound.v`.
- `coupled-attention-proposicion8-correspondence.md` — la correspondencia "literal" entre
  atención acoplada y Proposición 8 cae exactamente en la frontera $|a_0c_0|=1$ que
  Proposición 8 excluye de su propio dominio. El cálculo directo de autovalores de $D_xF$
  (inestabilidad rotacional) sobrevive por cuenta propia, no por herencia de Proposición 8.
- `euler-discretization-root-cause.md` — "Euler explícito desestabiliza cualquier centro"
  no explica los ejemplos ya derivados: ambos son fuentes ya inestables en tiempo continuo,
  no centros. El hecho general sigue siendo cierto, sólo no aplica aquí.
- `n-entity-zero-diagonal-gcn-instance.md` — $\rho(P)=1$ para GCN sin auto-lazos es real,
  pero la diagonal cero no es la causa (cualquier matriz fila-estocástica lo tiene), y el
  caso genérico **converge** (Perron-Frobenius/consenso), no es "el filo" indeterminado que
  se afirmaba.
- `second-moment-unification-downgraded.md` — tres resultados del proyecto comparten
  vocabulario ("segundo momento", "covarianza") pero son objetos matemáticos distintos, no
  una identidad. Guardrail contra falsos positivos de "misma computación releída".
- `gyroscopic-stabilization-named-theorem.md` — el nombre "estabilización giroscópica" es
  correcto; la correspondencia específica con la paridad par/impar del teorema clásico
  citado, no lo es.
