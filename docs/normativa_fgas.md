# Restricciones F-Gas: Reglamento (UE) 2024/573

Resumen del anexo IV (prohibiciones de comercialización de equipos nuevos) y del artículo 13 (prohibiciones de uso para mantenimiento) aplicable a refrigeración, enfriadoras, bombas de calor y aire acondicionado, y cronogramas para la presentación.

Las fechas proceden del texto del reglamento publicado en [noticias.juridicas.com](https://noticias.juridicas.com/base_datos/Admin/837249-regl-2024-573-ue-de-7-feb-sobre-los-gases-fluorados-de-efecto-invernadero.html). EUR-Lex no se pudo descargar. **Pendiente:** cotejarlas con el DOUE.

## Cronogramas

Generados con [`matlab/cronograma_fgas.m`](../matlab/cronograma_fgas.m). Hay versiones SVG, para insertar en PowerPoint, en [`matlab/resultados/figuras/fgas/`](../matlab/resultados/figuras/fgas/) y las tres en un PDF, [`matlab/cronograma_fgas.pdf`](../matlab/cronograma_fgas.pdf).

![Refrigeración estacionaria](../matlab/resultados/figuras/fgas/fgas_refrigeracion.png)

![Enfriadoras y bombas de calor](../matlab/resultados/figuras/fgas/fgas_chillers_bdc.png)

![Aire acondicionado](../matlab/resultados/figuras/fgas/fgas_aire_acondicionado.png)

Criterios de las figuras:

- Periodo de 2024 a 2035. Las prohibiciones anteriores (2015, 2020, 2022) aparecen como situación de partida y se explican en las notas.
- En cada tramo se indican el límite de PCA y refrigerantes de ejemplo orientativos, con el R290 resaltado.
- «Sin prohibición»: el anexo IV todavía no fija ningún límite para esa familia de equipos.
- No se incluye frío móvil (transporte frigorífico), porque el anexo IV no le impone prohibiciones de comercialización. Solo le afecta la prohibición de mantenimiento con PCA ≥ 2500 desde 2025 (art. 13.3).

## Anexo IV: prohibiciones de comercialización

Todas las fechas son a 1 de enero. «Salvo seguridad» significa: salvo que sea necesario para cumplir requisitos de seguridad en el lugar de funcionamiento.

### Refrigeración estacionaria

| Punto | Equipo | Prohibición | Fecha |
|---|---|---|---|
| 2a | Frigoríficos y congeladores domésticos | HFC con PCA ≥ 150 | 2015 |
| 2b | Frigoríficos y congeladores domésticos | Gases fluorados (salvo seguridad) | 2026 |
| 3a | Frigoríficos y congeladores comerciales autónomos | HFC con PCA ≥ 2500 | 2020 |
| 3b | Frigoríficos y congeladores comerciales autónomos | HFC con PCA ≥ 150 | 2022 |
| 3c | Frigoríficos y congeladores comerciales autónomos | Otros gases fluorados con PCA ≥ 150 | 2025 |
| 4 | Cualquier equipo de refrigeración autónomo (excepto enfriadoras) | Gases fluorados con PCA ≥ 150 (salvo seguridad) | 2025 |
| 5a | Equipos de refrigeración (excepto enfriadoras y puntos 4 y 6) | HFC con PCA ≥ 2500 (excepto equipos por debajo de −50 °C) | 2020 |
| 5b | Ídem | Gases fluorados con PCA ≥ 2500 (excepto equipos por debajo de −50 °C) | 2025 |
| 5c | Ídem | Gases fluorados con PCA ≥ 150 (salvo seguridad) | 2030 |
| 6 | Centrales multicompresor comerciales ≥ 40 kW | Gases fluorados con PCA ≥ 150; en el circuito primario de cascada se admite PCA < 1500 | 2022 |

### Enfriadoras (chillers)

| Punto | Equipo | Prohibición | Fecha |
|---|---|---|---|
| 7a | Enfriadoras | HFC con PCA ≥ 2500 (excepto equipos por debajo de −50 °C) | 2020 |
| 7b | Enfriadoras ≤ 12 kW | Gases fluorados con PCA ≥ 150 (salvo seguridad) | 2027 |
| 7c | Enfriadoras ≤ 12 kW | Gases fluorados (salvo seguridad) | 2032 |
| 7d | Enfriadoras > 12 kW | Gases fluorados con PCA ≥ 750 (salvo seguridad) | 2027 |

### Aire acondicionado y bombas de calor autónomos (excepto enfriadoras)

| Punto | Equipo | Prohibición | Fecha |
|---|---|---|---|
| 8a | Portátiles (el usuario puede moverlos de habitación) | HFC con PCA ≥ 150 | 2020 |
| 8b | Autónomos y monobloc ≤ 12 kW | Gases fluorados con PCA ≥ 150 (salvo seguridad; en ese caso, PCA < 750) | 2027 |
| 8c | Autónomos y monobloc ≤ 12 kW | Gases fluorados (salvo seguridad; en ese caso, PCA < 750) | 2032 |
| 8d | Autónomos y monobloc > 12 kW y ≤ 50 kW | Gases fluorados con PCA ≥ 150 (salvo seguridad; en ese caso, PCA < 750) | 2027 |
| 8e | Otros autónomos (> 50 kW) | Gases fluorados con PCA ≥ 150 (salvo seguridad; en ese caso, PCA < 750) | 2030 |

### Sistemas partidos de aire acondicionado y bombas de calor

| Punto | Equipo | Prohibición | Fecha |
|---|---|---|---|
| 9a | Monosplit con menos de 3 kg | Gases fluorados con PCA ≥ 750 | 2025 |
| 9b | Bombas de calor partidas aire-agua ≤ 12 kW | Gases fluorados con PCA ≥ 150 (salvo seguridad) | 2027 |
| 9c | Split aire-aire ≤ 12 kW | Gases fluorados con PCA ≥ 150 (salvo seguridad) | 2029 |
| 9d | Sistemas partidos ≤ 12 kW | Gases fluorados (salvo seguridad) | 2035 |
| 9e | Sistemas partidos > 12 kW | Gases fluorados con PCA ≥ 750 (salvo seguridad) | 2029 |
| 9f | Sistemas partidos > 12 kW | Gases fluorados con PCA ≥ 150 (salvo seguridad) | 2033 |

## Artículo 13: prohibiciones de uso para mantenimiento

| Apartado | Prohibición | Desde | Excepciones |
|---|---|---|---|
| 13.3 | Gases fluorados con PCA ≥ 2500 en cualquier equipo de refrigeración | 2025 | Equipo militar y equipos por debajo de −50 °C. Gases regenerados o reciclados permitidos hasta 2030. |
| 13.4 | Gases con PCA ≥ 2500 en aire acondicionado y bombas de calor | 2026 | Gases regenerados o reciclados permitidos hasta 2032. |
| 13.5 | Gases con PCA ≥ 750 en refrigeración fija (excepto enfriadoras) | 2032 | Equipo militar, medicamentos por debajo de −50 °C y centrales nucleares. Gases regenerados o reciclados permitidos. |
| 13.6 | Si se verifica escasez de gases regenerados o reciclados, la Comisión puede conceder exenciones de hasta 4 años a los apartados 4 y 5. | | |

## Diferencias con otros cronogramas que circulan

- **Bombas de calor partidas aire-agua ≤ 12 kW:** tienen límite de PCA < 150 desde 2027 (9b). Los splits aire-aire no lo tienen hasta 2029 (9c).
- **Aire acondicionado y bombas de calor antes de las fechas del anexo IV:** no hay ninguna prohibición de comercialización por PCA ≥ 2500. El R410A desaparece por las cuotas y por el mantenimiento (art. 13.4), no por el anexo IV.
- **Multisplit ≤ 12 kW:** la prohibición de 2025 (9a) solo afecta a los monosplit con menos de 3 kg de refrigerante.
