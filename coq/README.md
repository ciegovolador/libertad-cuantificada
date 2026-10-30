# Formalización en Coq: *Libertad cuantificada y reglas de autómatas*

Este directorio mecaniza resultados del paper `manuscript/paper.md`. El Apéndice O del paper da
el estado resultado por resultado (⊢ mecanizado, ◐ parcial con el eslabón abierto nombrado,
∅ no mecanizado); este archivo dice dónde vive cada cosa y cómo verificarla.

## Dos bloques

| Bloque | Contenido | Biblioteca | Lo verifica |
|---|---|---|---|
| `theories/` | el bloque principal, en orden de compilación en `_CoqProject` | sólo `Coq.Reals` / `Stdlib` | `coqc` nativo **y** jsCoq/WASM (`check.sh`) |
| `theories_native/` | resultados que necesitan álgebra lineal o compacidad, en `_CoqProject.native` | MathComp, mathcomp-analysis | sólo `coqc` nativo |

El bundle WASM (`artifacts/web/coq/`) es el artefacto que los lectores corren en el navegador;
`coqc` nativo es herramienta de autor. Un archivo puede pasar un verificador y fallar el otro:
`check.sh` inlinea las dependencias `Require Import Libertad.*` y usa una stdlib más vieja,
mientras que `coqc` enlaza archivos `.vo`, y `Require Import` no re-exporta lo que el módulo
importado importó a su vez.

**Regla: cada `.v` es autocontenido.** Declara `Require Import` de todo lo que usa —`Reals`,
`Lra`, `Lia` y cada módulo `Libertad.*` del que toma un símbolo—, aunque «ya funcione». El
peligro no es el error ruidoso: un nombre del proyecto que también existe en la stdlib (`disc`
fue el caso real) resuelve en silencio a otro objeto matemático según el verificador. Cuando un
nombre puede colisionar, se importa el módulo que lo define **después** de `Reals`, para que la
definición del proyecto sea la que sombrea. Las guardas que lo hacen cumplir están abajo, en
«Cómo verificar».

## Dónde vive el estado

- **`TEST_SUMMARY.md`**: una fila por archivo de `theories/`, con lo que demuestra y su alcance.
  `tests/test_guards_are_healthy.py` falla si un archivo de `theories/` no tiene fila, o si
  `_CoqProject` lista un archivo que no existe. El bloque nativo **no** está cubierto entero por
  esta tabla.
- **`sources/coq-verification-table.md`**: el mapa paper ↔ Coq, por resultado.
- **`manuscript/result-ids.json`**: identificadores estables de los resultados numerados del
  paper, con los archivos Coq que sostienen cada uno.

Las listas de archivos no se repiten acá a propósito. Una copia mantenida a mano se desvió
(cuando se la reemplazó listaba más o menos la mitad de los archivos), y las dos fuentes de
arriba las mantienen completas los tests.

## Qué dice y qué no dice «0 `Admitted`»

- `theories/` y `theories_native/` no contienen ningún `Admitted`.
- Un solo `Axiom` tiene contenido: `non_identifiability` (`ZeroKnowledgeProofSystem.v`), que
  no sostiene ningún resultado numerado del paper. Ningún resultado numerado descansa en un `Axiom`.
- Los archivos que importan un hecho externo como `Hypothesis` de sección lo dicen en su fila de
  `TEST_SUMMARY.md` y en el Apéndice O del paper.
- `Coq.Reals` descansa a su vez en los axiomas clásicos de la stdlib (`ClassicalDedekindReals`,
  extensionalidad funcional, tercero excluido). `Print Assumptions` los muestra para todo
  teorema sobre reales.

## Cómo verificar

**Nativo** (Rocq 9.1 con MathComp, switch de opam `libertad-coq`). El switch se crea una vez; las
versiones son las que usa el proyecto:

```bash
opam init                                    # sólo si opam nunca se usó en esta máquina
opam switch create libertad-coq ocaml-base-compiler.4.14.2
opam repo add coq-released https://coq.inria.fr/opam/released --switch libertad-coq
opam install --switch libertad-coq coq.9.1.1 coq-mathcomp-algebra.2.6.0 coq-mathcomp-analysis.1.16.0 coq-mathcomp-reals-stdlib.1.16.0 rocq-mathcomp-real-closed.2.0.6
```

En el devcontainer (`.devcontainer/`, imagen `rocq/rocq-prover:9.1.1`) no hace falta crear el
switch: `coqc` ya está en el `PATH`, y la línea `eval` de abajo se saltea.

Cada línea de `_CoqProject` es `-theories/X.v`, con un guion adelante, en el orden en que hay
que compilar. Para un archivo con dependencias se compila ese prefijo de la lista:

```bash
eval $(opam env --switch=libertad-coq --set-switch)
cd coq
coqc -Q theories Libertad theories/FieldTheory.v                  # un archivo sin dependencias del proyecto
# un archivo con dependencias (aquí la Observación 19): todo _CoqProject hasta él, en orden
( for f in $(sed -n 's/^-\(theories\/.*\.v\)$/\1/p' _CoqProject); do
    coqc -Q theories Libertad "$f" || { echo "✗ $f" >&2; exit 1; }
    [ "$f" = theories/Observacion19Margin.v ] && break; done )
# el bloque mathcomp nativo, en el orden de _CoqProject.native:
( for f in $(sed -n 's/^-\(theories_native\/.*\.v\)$/\1/p' _CoqProject.native); do
    coqc -Q theories_native Libertad "$f" || { echo "✗ $f" >&2; exit 1; }; done )   # sale con 1 en el primer fallo
# o, todo junto y desde un build en frío, como lo verifica la suite:
LIBERTAD_REQUIRE_COQ=1 ../.venv/bin/pytest ../tests/test_coq_native_build.py
```

**WASM** (sin toolchain nativo; necesita `npm install` una vez en `wasm/`, jsCoq 0.17.1):

```bash
cd coq && ./check.sh theories/FieldTheory.v
```

`check.sh` inlinea las dependencias del archivo, así que no hay que compilarlas antes. El
showroom web (`artifacts/web/coq/`) muestra sólo las teorías de la lista `ALL_THEORIES` de
`analysis/build_coq_web.py`. Para mostrar otra hay que agregar su nombre a esa lista (y a
`HAS_DEPS` si importa módulos `Libertad.*`) y regenerar con `python3 analysis/build_coq_web.py`.

No correr `check.sh` mientras corre la suite completa de tests: compiten por el mismo motor.

**Todo, como el proyecto lo da por verificado** (desde la raíz del repositorio):

```bash
LIBERTAD_REQUIRE_COQ=1 LIBERTAD_REQUIRE_LIFEGPT=1 .venv/bin/pytest tests/
```

`LIBERTAD_REQUIRE_LIFEGPT=1` además exige el clon de LifeGPT con su checkpoint de 51 MB
(<https://github.com/lamm-mit/LifeGPT>, ruta en `LIFEGPT_DIR`, por defecto `../scratch/LifeGPT`) y el paquete de Python `x-transformers`: sin él, esa corrida falla a
propósito. Sin la variable, esas pruebas se saltean.

`tests/test_coq_check.py` corre `check.sh` sobre cada archivo de `theories/`.
`tests/test_coq_native_build.py` compila los dos bloques desde cero en el orden de
`_CoqProject` y falla si alguno no es autocontenido. `tests/test_stdlib_name_collisions.py`
revisa los registros de colisiones de nombres (`known-stdlib-collisions.txt`,
`known-duplicate-names.txt`). Sin las variables, la falta de toolchain convierte esos tests en
salteados; con ellas, en fallo.

## Andamiaje sin mantenimiento en este directorio

Nada de esto lo usa la suite de tests, y nada es evidencia sobre `theories/`:

- `tests/`: archivos de prueba viejos que no compilan, uno de ellos con un `Admitted`.
- `run_tests.sh`, `Dockerfile`, `Dockerfile.dev`, `docker-compose.yml`: una configuración
  temprana en torno a Coq 8.17 con MathComp y Coquelicot. El proyecto hoy compila con Rocq 9.1
  como arriba.
- `dune`: nunca se corrió.
- `lib/`: vacío.
