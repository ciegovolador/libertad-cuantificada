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
   entra en el orden de dependencias de `_CoqProject`, y si está en `coq/theories/` gana su fila en
   `TEST_SUMMARY.md` (el bloque nativo no tiene fila para todos sus archivos, y la guarda mira sólo
   `coq/theories/`). Los chequeos de `tests/test_guards_are_healthy.py`
   son baratos a propósito y **no son vacíos**; no los saltes.
5. **`AGENTS.md` == `CLAUDE.md`.** Si tocaste uno, tocá el otro (mismo
   contenido).

## Cómo correr la suite

```bash
uv venv --system-site-packages .venv        # si no existe; build_all.sh lo crea igual
uv pip install -p .venv -e "analysis[dev]"  # dependencias de analysis/pyproject.toml, pytest incluido
.venv/bin/pytest tests/                # guardas baratas (sin Coq nativo)
LIBERTAD_REQUIRE_COQ=1 LIBERTAD_REQUIRE_LIFEGPT=1 .venv/bin/pytest tests/
                                       # corrida autoritativa: falta de coqc/opam,
                                       # jsCoq o el checkpoint de LifeGPT = FALLO, no salteo
```

**Qué pide la corrida autoritativa**, además de lo de arriba —si falta algo, falla, que es lo
que debe pasar—:

- `uv pip install -p .venv -e "analysis[dev,models,web]"` y una vez `.venv/bin/playwright install chromium`:
  torch y x-transformers para las pruebas de LifeGPT y de los modelos, y Playwright para las
  pruebas de navegador de los laboratorios;
- el checkpoint de LifeGPT: clonar <https://github.com/lamm-mit/LifeGPT> y exportar
  `LIFEGPT_DIR` (por defecto `../scratch/LifeGPT`);
- Coq nativo en el `PATH`: `eval $(opam env --switch=libertad-coq --set-switch)`, con el
  switch descrito en [`coq/README.md`](coq/README.md) (en el devcontainer `coqc` ya está en el
  `PATH`);
- jsCoq instalado una vez: `python3 analysis/build_coq_web.py` (o `cd wasm && npm install`).

La corrida autoritativa es la única que podés *confiar* para release/pre-merge:
sin las variables, las dos guardas caras de Coq y las diez pruebas que re-derivan
los números de LifeGPT (Apéndice F.6.1) se saltean, y `pytest` igual dice que todo
pasó.

## Para un aporte nuevo

- **Bug / mejora del sitio** → abrí un issue con la plantilla de bug
  (`.github/ISSUE_TEMPLATE/bug.yml`): página/script, esperado vs real,
  toolchain, log. En el sitio local, reproducí con
  `analysis/serve_web.sh start` y verificá que el 404 temático aparezca (no el
  texto de `http.server`).
- **Teorema nuevo / mecanización** → hablá primero de la afirmación (¿está en
  el paper y en `sources/coq-verification-table.md`?). Después: `.v`
  autocontenido + entrada en `_CoqProject` + fila en `TEST_SUMMARY.md` +
  la corrida autoritativa de «Cómo correr la suite»,
  `LIBERTAD_REQUIRE_COQ=1 LIBERTAD_REQUIRE_LIFEGPT=1 .venv/bin/pytest tests/`.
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

El texto y las figuras, CC BY 4.0 (`LICENSE`): atribución requerida, sin restricciones adicionales. El código (`analysis/`, `coq/`, `tests/`, `wasm/`, `.github/`), MIT (`LICENSE-CODE`). Una contribución entra bajo la licencia de la parte que toca.