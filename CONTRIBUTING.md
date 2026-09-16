# Contributing

Esto es un repositorio de investigación unipersonal con guardas muy
intencionales; un aporte bueno respeta la disciplina existente antes de pedir
cambios. Todo: issues, PRs, correcciones, lo que sea.

## Reglas de oro

1. **Trabajá en las fuentes, no en el artefacto.** El paper vive en `.md`
   (`manuscript/`, `sources/`, `NUCLEO.md`); el PDF y los HTML de
   `artifacts/` son regenerables y no se editan a mano. Si tocaste un
   generador de `analysis/`, regenerá la salida y dejá el árbol consistente.
2. **Si una afirmación dice "probado", que exista la prueba.** Una `⊢` en el
   paper sin su `.v` es un defecto, no una optimización. Cuando una revisión
   encuentra un hueco, la respuesta preferida es cerrar la causa raíz — no
   escribir una disculpa más elegante en prosa.
3. **Un `.v` nuevo es autocontenido.** Declará `Require Import` de todo lo que
   usas (`Reals`, `Lra`, `Lia`, y cada módulo `Libertad.*`), incluso si "ya
   funciona". Un nombre que también existe en la stdlib (ver
   `coq/known-stdlib-collisions.txt`) debe importar su módulo **después** de
   `Reals` para sombrear, o renombrarse.
4. **`_CoqProject` y `TEST_SUMMARY.md` dicen qué existe.** Todo `.v` que agregues
   entra en el orden de dependencias de `_CoqProject` y gana su fila en
   `TEST_SUMMARY.md`. Los cuatro chequeos de `tests/test_guards_are_healthy.py`
   son baratos a propósito y **no son vacíos**; no los saltes.
5. **`AGENTS.md` == `CLAUDE.md`.** Si tocaste uno, tocá el otro (mismo
   contenido).

## Cómo correr la suite

```bash
pytest tests/                          # guardas baratas (sin Coq nativo)
LIBERTAD_REQUIRE_COQ=1 pytest tests/   # corrida autoritativa: faltas coqc/opam
                                       # o jsCoq = FALLO, no salteo
```

La corrida autoritativa es la única que podés *confiar* para release/pre-merge:
sin la variable, las dos guardas caras de Coq se saltean y `pytest` igual dice
que todo pasó.

## Para un aporte nuevo

- **Bug / mejora del sitio** → abrí un issue con la plantilla de bug
  (`.github/ISSUE_TEMPLATE/bug.yml`): página/script, esperado vs real,
  toolchain, log. En el sitio local, reproducí con
  `analysis/serve_web.sh start` y verificá que el 404 temático aparezca (no el
  texto de `http.server`).
- **Teorema nuevo / mecanización** → hablá primero de la afirmación (¿está en
  el paper y en `sources/coq-verification-table.md`?). Después: `.v`
  autocontenido + entrada en `_CoqProject` + fila en `TEST_SUMMARY.md` +
  `LIBERTAD_REQUIRE_COQ=1 pytest tests/`.
- **Estilo** → `STYLE_GUIDE.md` manda; no dejes que el texto final hable de su
  propio proceso de edición. Caminos internos de archivos no van en prosa
  terminada.

## Informar en vez de arreglar

Un issue vale sin fix: si algo del paper parece falso, o una `⊢` no se cierra,
reportarlo es un aporte completo. El proyecto tiene historial de fallos que no
estaban en la matemática sino en la maquinaria que revisa la matemática — un
"no anda" con el toolchain y el comando exacto es oro (`LIBERTAD_REQUIRE_COQ`
por favor).

## Licencia

CC BY 4.0 — ver `LICENSE`. Atribución requerida; sin restricciones adicionales.