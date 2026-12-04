# ¿Qué es el propano (R290)?

Contenidos para la transparencia inicial de la presentación. Los datos de seguridad son los habituales en las fichas de seguridad (FDS) de los grandes fabricantes de gases y en ISO 817 / EN 378. **Pendiente:** contrastarlos con la FDS del proveedor de R290 (sección 2 para la clasificación y sección 9 para las propiedades).

## Identificación

- Hidrocarburo saturado (alcano) de tres carbonos: **C₃H₈**, CH₃–CH₂–CH₃.
- Se obtiene del procesado de gas natural (≈ 2/3) y del refino de petróleo.

| Código | Valor |
|---|---|
| CAS | 74-98-6 |
| CE | 200-827-9 |
| ONU (transporte) | UN 1978 |
| Denominación ASHRAE / ISO 817 | **R290** |

## Propiedades físicas

| Propiedad | Valor |
|---|---|
| Masa molar | 44,1 g/mol |
| Temperatura normal de ebullición | −42,1 °C |
| Temperatura crítica | 96,7 °C |
| Presión crítica | 42,5 bar |
| Presión de saturación a 0 °C | ≈ 4,7 bar(a) |
| Presión de saturación a 45 °C | ≈ 15,3 bar(a) |
| Densidad del líquido a 25 °C | ≈ 490 kg/m³ |
| Densidad del vapor respecto al aire | ≈ 1,5 (más pesado: se acumula en zonas bajas) |

Es incoloro e inodoro. El propano para refrigeración no lleva odorizante.

## Seguridad (FDS / SGA-CLP)

- Pictogramas: **GHS02** (llama) y **GHS04** (botella de gas). Palabra de advertencia: **Peligro**.
- Indicaciones de peligro:
  - H220: gas extremadamente inflamable.
  - H280: contiene gas a presión; puede explotar si se calienta.
- Consejos de prudencia: P210 (mantener alejado de fuentes de ignición), P377, P381 y P410+P403.

| Parámetro de inflamabilidad | Valor |
|---|---|
| Límite inferior de inflamabilidad (LII) | ≈ 2,1 % vol (0,038 kg/m³, ISO 817) |
| Límite superior | ≈ 9,5–10 % vol |
| Temperatura de autoignición | ≈ 470 °C |
| Límite práctico (EN 378) | 0,008 kg/m³ |

### Límite práctico (EN 378)

El **límite práctico** (*practical limit*, PL) es la concentración máxima de refrigerante, en kg por m³ de local, que se acepta si toda la carga del equipo se fuga a la habitación. Por debajo de ese valor no hacen falta medidas de seguridad adicionales.

La norma toma el valor más restrictivo de dos criterios:

- **Toxicidad y asfixia:** el ATEL/ODL del propano es de unos 0,09 kg/m³, así que no es el criterio que manda.
- **Inflamabilidad:** el 20 % del LII: 0,2 × 0,038 ≈ 0,0076, que se redondea a **0,008 kg/m³**.

En el R290 manda la inflamabilidad. El factor 5 respecto a la mezcla inflamable cubre que el gas no se reparte uniformemente: el propano pesa más que el aire y se acumula cerca del suelo.

La carga máxima es el límite práctico por el volumen del local más pequeño en el que puede fugarse el refrigerante:

> m<sub>máx</sub> = PL × V<sub>local</sub>

Ejemplo: en un dormitorio de 4 × 4 × 2,5 m = 40 m³, m<sub>máx</sub> = 0,008 × 40 = **0,32 kg** de R290. Comparado con las cargas de la comparativa (unos 0,8 kg para 10 kW en climatización; ver [base_comparacion.md](base_comparacion.md)), se ve por qué la carga es la barrera principal del R290 en equipos interiores.

**Escalones de carga para refrigerantes inflamables.** Además del criterio simple, la EN 378 y la IEC 60335-2-40 usan escalones calculados a partir del LII y fórmulas que tienen en cuenta la superficie del local y la altura de instalación:

| Escalón | Definición | R290 | Significado |
|---|---|---|---|
| m₁ | 4 m³ × LII | ≈ 0,15 kg | por debajo, prácticamente sin restricciones |
| m₂ | 26 m³ × LII | ≈ 0,99 kg | origen de los ≈ 988 g por split citados en la [reseña histórica](resena_historica.md) |
| m₃ | 130 m³ × LII | ≈ 4,9 kg | máximo en espacios ocupados con medidas adicionales |

*Pendiente: comprobar con el texto de la norma (EN 378-1, anexo C y tablas de límites del anexo E).*

### Clasificación y salud

- Clasificación como refrigerante: **A3**, es decir, baja toxicidad (A) y alta inflamabilidad (3).
- Salud:
  - No es tóxico.
  - En concentraciones altas es asfixiante, porque desplaza el oxígeno, y narcótico.
  - El líquido provoca quemaduras por frío.
  - Valor límite en España (INSST): VLA-ED 1000 ppm (comprobar en la tabla LEP vigente).

## Medio ambiente

- **ODP = 0**.
- **GWP₁₀₀ ≈ 3** (valor AR4, el más citado); según AR6, < 1.
- No es un gas fluorado: no le afectan las prohibiciones ni las cuotas del Reglamento F-Gas 2024/573.
- En la atmósfera se degrada en días, frente a los años o décadas que tardan los HFC.

## Propano comercial frente a R290

- El GLP o propano combustible es una mezcla de propano y butano con odorizante (mercaptanos), humedad e impurezas.
- El **R290** es propano de alta pureza (≥ 99,5 %), seco y sin odorizante (requisitos de pureza según DIN 8960 / ISO 916, AHRI 700).
- **No se debe cargar GLP en un circuito frigorífico.**

## Compatibilidad

- Es compatible con cobre, acero y la mayoría de elastómeros.
- Es miscible con aceites minerales y POE. Como es muy soluble en el aceite, se suelen usar aceites de mayor viscosidad.

## Aplicaciones generales

- Combustible: calefacción, cocina, industria y automoción (autogás).
- Materia prima petroquímica: propileno (por deshidrogenación) y etileno (por craqueo).
- Propelente de aerosoles (aditivo alimentario E944) y agente espumante.
- Refrigerante.

## Aplicaciones como refrigerante (R290)

- Refrigeración comercial autónoma (*plug-in*): vitrinas, arcones de helado, botelleros, máquinas expendedoras y de hielo.
- Bombas de calor aire-agua monobloc, para calefacción y ACS.
- Climatización: equipos portátiles, de ventana y splits pequeños.
- Enfriadoras de agua y bombas de calor de media potencia, en exterior o en sala de máquinas.
- Deshumidificadores, secadoras con bomba de calor y fuentes de agua.
- Componente de mezclas (R290/R600a) y circuitos secundarios en cascada con CO₂.

---

## Recomendaciones para la diapositiva

- **Una sola transparencia** con:
  - la fórmula y una molécula 3D,
  - una tabla breve con Tb, Tc, pc, LII, A3, ODP y GWP,
  - los dos pictogramas de seguridad,
  - una línea de aplicaciones con iconos.
- **Lo que debe recordar el público:** «Excelente termodinámicamente, GWP ≈ 3, pero A3: el diseño gira en torno a la carga». Así se enlaza con las diapositivas de carga y de normativa (IEC 60335-2-40 / 2-89, EN 378).
- **Comparación útil:** sus presiones están en el rango del R22 y algo por debajo del R410A (ver la escala P–T), lo que justifica que se haya propuesto como sustituto del R22.
- **Fuente que citar:** «FDS R290 (proveedor, año); ISO 817:2024; EN 378-1:2016».
