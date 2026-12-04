# Base de comparación de refrigerantes

Párrafo para el apartado de método del informe [comparativa_R290.pdf](../matlab/comparativa_R290.pdf). Describe el criterio de presiones de `ciclo_simple.m`.

---

La comparación entre refrigerantes se hace a igualdad de temperaturas de trabajo, no de presiones. Para cada fluido, las presiones de evaporación y condensación se obtienen de REFPROP como presiones de saturación a las temperaturas de referencia t<sub>o</sub> y t<sub>k</sub>. En los fluidos puros y en las mezclas azeotrópicas la temperatura de saturación es única, pero en las mezclas zeotrópicas el cambio de fase se produce con un deslizamiento de temperatura (glide), y hay que fijar a qué punto de saturación se refiere cada temperatura. En el evaporador se toma siempre la temperatura de rocío (vapor saturado, Q = 1), de modo que p<sub>o</sub> = P(t<sub>o</sub>, Q = 1). En el condensador el criterio depende de la aplicación. En refrigeración, climatización y congelación, t<sub>k</sub> es la temperatura de burbuja a la salida del condensador (líquido saturado, Q = 0), con p<sub>k</sub> = P(t<sub>k</sub>, Q = 0). En bomba de calor, t<sub>k</sub> es la temperatura de rocío (Q = 1), con p<sub>k</sub> = P(t<sub>k</sub>, Q = 1), porque así es como se dan las condiciones de funcionamiento de los compresores y porque así la comparación se hace a la misma temperatura de entrega de calor al sumidero. Fijadas las presiones, el recalentamiento útil se mide desde la temperatura de rocío a p<sub>o</sub> y el subenfriamiento desde la temperatura de burbuja a p<sub>k</sub>, ambos iguales para todos los fluidos, al igual que el rendimiento global del compresor. La expansión es isentálpica. En los fluidos puros ambos criterios de condensación dan el mismo resultado. En las mezclas con glide de varios kelvin, el criterio de burbuja da una presión de condensación mayor que el de rocío y, por tanto, más relación de compresión y menor COP, de modo que es la opción conservadora; por eso cada tabla indica qué criterio se ha usado.

---

## Nota sobre la carga de refrigerante

Con la velocidad fijada, la carga de una línea es ṁ·L/w y la densidad se cancela. Por eso la línea de líquido (10 m a 1 m/s) pesa justo 10 veces la de aspiración (10 m a 10 m/s).

Geometría supuesta para la carga (10 kW), igual para todos los fluidos:

- **Líneas:** diámetros calculados a 10/10/1 m/s; 10 m de aspiración, 3 m de descarga y 10 m de líquido.
- **Intercambiadores:** tubo liso de 8 mm interior (3/8"), con 4 m de tubo por kW intercambiado (0,20 L/kW).
- **Reparto en cada intercambiador:** cada zona ocupa una fracción de tubo igual a su fracción de calor.
- **Densidades:** en las zonas bifásicas, fracción de huecos de Zivi; en las monofásicas, media de entrada y salida.
- **No se incluyen** el compresor ni el recipiente de líquido.

| Aplicación | Carga del R290 | Carga específica del R290 | Rango del resto |
|---|---|---|---|
| Climatización | 0,82 kg | 82 g/kW | 1,28 kg (R32) – 1,73 kg (R410A) |
| Bomba de calor | 0,63 kg | 63 g/kW | 0,93 kg (R32) – 1,38 kg (R513A) |
| Refrigeración | 0,80 kg | 80 g/kW | 1,55 kg (R134a) – 2,07 kg (R507A) |
| Congelación | 0,87 kg | 87 g/kW | 1,72 kg (R407F) – 2,39 kg (R452A) |

El R290 necesita la menor carga en las cuatro aplicaciones: entre la mitad y dos tercios de la del R32, y unas 2,5 veces menos que el R404A. Hay dos motivos: su líquido es menos denso y su caudal másico es menor, porque su efecto frigorífico por kg es casi el doble. Los valores absolutos dependen mucho del equipo real; la comparación relativa entre refrigerantes es más fiable.
