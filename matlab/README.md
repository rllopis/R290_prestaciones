# matlab

Cálculo de prestaciones del R290 (propano) frente a otros refrigerantes con REFPROP desde MATLAB.

## Ficheros

| Fichero | Descripción |
|---|---|
| `refpropm.m` | Interfaz MATLAB de REFPROP (NIST). Ruta de REFPROP modificada a `C:\REFPROPGIT\`. |
| `ciclo_simple.m` | Ciclo simple de compresión de vapor: presiones, puntos 1-2s-2-3-4 y parámetros energéticos (qo, qk, wc, COP, COPh, VCC, VCH, Tdis, relación de compresión, glides). |
| `criterio_presiones_ciclo_simple.pdf` | Criterio de selección de presiones para fluidos puros y mezclas con glide. |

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
