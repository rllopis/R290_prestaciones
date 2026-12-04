# matlab

Cálculo de prestaciones del R290 (propano) frente a otros refrigerantes con REFPROP desde MATLAB.

## Ficheros

| Fichero | Descripción |
|---|---|
| `refpropm.m` | Interfaz MATLAB de REFPROP (NIST). Ruta de REFPROP modificada a `C:\REFPROPGIT\`. |
| `ciclo_simple.m` | Ciclo simple de compresión de vapor: presiones, puntos 1-2s-2-3-4 y parámetros energéticos (qo, qk, wc, COP, COPh, VCC, VCH, Tdis, relación de compresión, glides). |
| `criterio_presiones_ciclo_simple.pdf` | Criterio de selección de presiones para fluidos puros y mezclas con glide. |
| `comparativa_R290.m` | Script que compara el R290 con refrigerantes sintéticos en climatización (5/45 °C), bomba de calor (−5/50 °C), refrigeración (−10/40 °C) y congelación (−35/40 °C). Calcula presiones, COP, VCC, VCH, Tdis, volumen específico de aspiración y diámetros de tubería para una velocidad dada; genera tablas, figuras y el PDF. |
| `comentarios_comparativa.m` | Texto descriptivo de cada aplicación para el informe (revisar si se cambian las hipótesis). |
| `comparativa_R290.pdf` | Informe: método, tablas, figuras y comentarios. |
| `escala_PT.m` | Escalas de saturación por aplicación con el R290 y sus sustitutos (rocío y burbuja en mezclas con glide ≥ 1 K), en dos variantes: P→T (eje de presión bar(g) y columnas de temperatura) y T→P (eje de temperatura y columnas de presión bar(g)). |
| `escalas_PT.pdf` | Escalas P→T (vectorial, una página por aplicación). |
| `escalas_TP.pdf` | Escalas T→P (vectorial, una página por aplicación). |
| `graficos_relativos.m` | Diagramas por aplicación con el R290 como centro: COP relativo vs capacidad volumétrica relativa (VCC en frío, VCH en bomba de calor) y Δp<sub>k</sub> vs ΔT<sub>dis</sub>. Color según clase de seguridad y aspa si GWP ≥ 150. Lee `resultados/comparativa_R290.mat`. |
| `graficos_relativos.pdf` | Los ocho diagramas relativos (dos por aplicación). |
| `graficos_diametros.m` | Círculos de diámetro de tubería (aspiración, descarga, líquido) por aplicación, con escala común a las tres líneas. |
| `diametros_tuberia.pdf` | Las cuatro figuras de diámetros (una página por aplicación). |
| `cronograma_fgas.m` | Cronogramas 2024–2035 de prohibiciones de comercialización del Reglamento (UE) 2024/573 (anexo IV): refrigeración estacionaria, enfriadoras y bombas de calor, y aire acondicionado. Iconos propios, límite de PCA y refrigerantes de ejemplo con el R290 resaltado. No necesita REFPROP. Salida en `resultados/figuras/fgas/` (SVG para PowerPoint y PNG). |
| `cronograma_fgas.pdf` | Los tres cronogramas F-Gas (una página cada uno). |
| `resultados/` | Tablas (`.csv`, `comparativa_R290.xlsx`), figuras (`figuras/*.png`) y HTML de origen del PDF. |

Para regenerar todo: `comparativa_R290` en MATLAB, con REFPROP en `C:\REFPROPGIT`. Las hipótesis (RU, SUB, rendimiento, velocidad y potencia de referencia), las condiciones y los refrigerantes de cada aplicación se cambian al principio del script. El PDF se genera imprimiendo el HTML con Edge o Chrome en modo headless.

## Criterio de presiones

| Modo | Evaporador (`to`) | Condensador (`tk`) |
|---|---|---|
| `'ref'` refrigeración (defecto) | rocío, `po = P(to, Q=1)` | burbuja, `pk = P(tk, Q=0)` |
| `'bc'` bomba de calor | rocío, `po = P(to, Q=1)` | rocío, `pk = P(tk, Q=1)` |

En los dos modos: `T1 = Troc(po) + RU`, `T3 = Tbur(pk) - SUB`, `h2 = h1 + (h2s - h1)/Rend` y `h4 = h3`.
En fluidos puros los dos modos dan el mismo resultado.

## Uso

```matlab
r = ciclo_simple('propane', [], 5, 35, 5, 1, 0.7);                         % refrigeración
r = ciclo_simple({'R32','R1234yf'}, [0.215 0.785], 5, 35, 5, 1, 0.7, 'bc'); % bomba de calor
ciclo_simple('R410A.MIX', [], 5, 45, 5, 5, 0.7, 'bc');                      % imprime resumen
```

Argumentos: `fluido, z (fracciones másicas), to [°C], tk [°C], RU [K], SUB [K], Rend [-], modo`.

Requiere REFPROP instalado y `refpropm.m` en el path de MATLAB.
