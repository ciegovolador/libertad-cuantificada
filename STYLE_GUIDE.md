# Guía de Estilo de Escritura y Desarrollo (Writing Style Guide)

Este documento compila los principios filosóficos y arquitectónicos para garantizar que todo el material escrito y el código generado mantengan una alta calidad, coherencia y mantenibilidad. Debe ser consultado antes de redactar cualquier sección técnica o narrativa extensa.

## I. Principios Fundamentales del Software (Arquitectura y Diseño)

Adoptar patrones sólidos en la escritura es tan crucial como adoptarlos en el código.

*   **SOLID:** Asegurar que los conceptos escritos sigan los principios SOLID:
    *   **S**ingle Responsibility Principle (SRP): Cada concepto o módulo debe tener una única razón para cambiar. La documentación debe reflejar esta atomicidad de responsabilidad.
    *   **O**pen/Closed Principle (OCP): El código y la escritura deben estar abiertos a la extensión, pero cerrados a la modificación. Se deben describir mecanismos que permitan añadir funcionalidades sin alterar el núcleo del diseño existente.
    *   **L**iskov Substitution Principle (LSP): Las implementaciones o ejemplos de casos específicos deben sustituir a sus bases conceptuales sin romper la funcionalidad o la lógica general esperada.
    *   **I**nterface Segregation Principle (ISP): Evitar interfaces o documentos demasiado grandes. Dividir las guías en partes más pequeñas y específicas, dedicando solo la documentación necesaria al usuario.
    *   **D**ependency Inversion Principle (DIP): Las altas dependencias conceptuales deben depender de abstracciones, no de implementaciones concretas.

*   **KISS (Keep It Simple, Stupid):** La explicación debe ser lo más simple y directa posible sin sacrificar la precisión técnica. Evitar la complejidad innecesaria en el lenguaje o en los ejemplos de código.
*   **DRY (Don't Repeat Yourself):** Eliminar redundancia conceptual. Si una idea se explica más de una vez, se debe consolidar en un único lugar y referenciar desde allí.
*   **YAGNI (You Ain't Gonna Need It):** No describir o implementar funcionalidades o conceptos que no sean estrictamente necesarios para resolver el problema actual. Mantener el enfoque en lo esencial.

## II. Guías Filosóficas de Escritura

El tono y la estructura narrativa deben alinearse con metodologías probadas:

*   **Filosofía Unix:** Los componentes escritos deben ser pequeños, enfocados y reutilizables (como las herramientas Unix). Cada sección o "módulo" debe poder funcionar bien de forma aislada, siendo ensamblado por el lector/desarrollador.
*   **Zen Python:** Adoptar una prosa clara y elegante. Priorizar la legibilidad (`The Zen of Python` como guía metaforica). La sintaxis del lenguaje natural debe ser intuitiva, concisa y expresiva.

## III. Enfoques Avanzados de Modelado y Ejemplos

*   **Combinaciones y Permutaciones en el Diccionario de Tokens (Complejidad Combinatoria):** Al explicar sistemas o vocabulario técnico, tratarlo como un conjunto formal de tokens con reglas claras de combinación y permutación. La escritura debe ser lo suficientemente precisa para manejar la complejidad combinatoria sin caer en la sobrecarga informativa.
*   **Dependencia de Caminos:** Siempre trazar explícitamente el flujo de información y dependencia entre diferentes secciones o módulos conceptuales (el "camino" que sigue una idea).

## IV. Materiales y Recursos Adicionales para Estilo

*   **Zen Python / Filosofía Unix:** (Ver puntos II.2)
*   **South Park Theorfor But, Not Then:** Aplicar un rigor crítico y una capacidad de refutación constante, cuestionando las premisas asumidas sin perder el hilo narrativo.
*   **Demostraciones en Appendice/Paper Solo Conclusiones:** Cuando se presenten resultados complejos o demostraciones matemáticas (como con Coq), el cuerpo principal del texto debe ser claro y conciso. Los detalles técnicos profundos, la evidencia exhaustiva o las pruebas de concepto deben moverse a un apéndice o documento secundario, manteniendo al lector informado sobre la conclusión clave en el texto principal.

---
***Instrucción para la IA:*** *Al redactar contenido basado en estos principios, prioriza siempre la claridad (KISS), la modularidad (SRP/Unix) y el rigor estructural (SOLID). Nunca asumas conocimiento previo del lector.*