# Bitácora del proyecto R290_prestaciones

Registro de lo que se hace en el repositorio y en la preparación de la presentación, de la entrada más reciente a la más antigua.

## Índice

- [2026-12-04](#2026-12-04)
- [2026-12-03](#2026-12-03)
- [2026-12-01 / 02](#2026-12-01--02)
- [Pendiente](#pendiente)

---

## 2026-12-04

- Recuperadas las conversaciones anteriores (sesión abierta desde `C:\Users\Usuario`). Los textos que solo estaban en el chat se guardan en `docs/`:
  - [`docs/base_comparacion.md`](docs/base_comparacion.md): párrafo del criterio de presiones y nota sobre la carga de refrigerante;
  - [`docs/resena_historica.md`](docs/resena_historica.md): reseña histórica, texto para la diapositiva, datos por comprobar y fuentes;
  - [`docs/que_es_el_propano.md`](docs/que_es_el_propano.md): contenidos de la transparencia «¿Qué es el propano?».
- `BITACORA.md` subida a `main` (commit `76d46b2`); `docs/` subida en `9de0870`.
- `docs/que_es_el_propano.md`: añadido un apartado sobre el límite práctico de la EN 378 (0,008 kg/m³ = 20 % del LII, m<sub>máx</sub> = PL × V, ejemplo de 40 m³) y los escalones de carga m₁, m₂ y m₃. *Pendiente: comprobar con el texto de la norma.*
- Instaladas las extensiones de VS Code **Markdown All in One** (atajos, índice automático, vista previa) y **Markdown Preview Mermaid Support** (diagramas en la vista previa).
- Creada esta bitácora (`BITACORA.md`).
- Presentación: contenidos para la transparencia «¿Qué es el propano?»:
  - identificación (C₃H₈, CAS 74-98-6, UN 1978, R290);
  - propiedades (Tb −42,1 °C, Tc 96,7 °C, pc 42,5 bar);
  - seguridad según FDS (GHS02/GHS04, H220/H280, LII ≈ 2,1 % vol, A3);
  - ODP 0 y GWP ≈ 3;
  - diferencia entre R290 y GLP;
  - aplicaciones.
  - *Pendiente: contrastar con la FDS del proveedor.*

## 2026-12-03

- Presentación: reseña histórica del R290 con búsqueda bibliográfica:
  - años 20;
  - CFC (1930) y R22 (1936);
  - Montreal 1987 y Greenfreeze 1993;
  - estudios como sustituto del R22 en los 2000: Granryd 2001, UPV ~2004 y Palm 2008;
  - reconversión de líneas en China (2011–);
  - normas IEC 60335-2-89:2019 y 2-40:2022 y Reglamento F-Gas 2024/573.
- `comparativa_R290.m`: el PDF se imprime primero a un fichero temporal y luego se mueve al destino. Si el PDF está abierto en el visor, se guarda con la fecha y hora en el nombre y aparece un aviso. Este era el motivo de que `comparativa_R290.pdf` no se actualizara.
- `comparativa_R290.pdf` regenerado (18 páginas).
- Commit `98fd774` subido a `main`.

## 2026-12-01 / 02

- Creada la carpeta `matlab/` con `refpropm.m` y `ciclo_simple.m`. Commit `3bc9fac`.
- `ciclo_simple.m`:
  - adaptado al criterio de presiones (`criterio_presiones_ciclo_simple.pdf`): evaporador en rocío; condensador en burbuja (modo `'ref'`) o en rocío (modo `'bc'`);
  - corregido el orden de las variables de entrada de `refpropm`;
  - validado frente a la hoja Excel CHILLERS.
- Búsqueda de los refrigerantes sintéticos que puede sustituir el R290 en climatización, bomba de calor, refrigeración y congelación.
- `comparativa_R290.m` y `comentarios_comparativa.m`:
  - tablas y figuras de po, pk, VCC, VCH, COP, Tdis, volumen específico de aspiración y diámetros de tubería;
  - velocidades de diseño: 10 m/s en aspiración, 10 m/s en descarga y 1 m/s en líquido;
  - columna de límite F-Gas (Reg. 2024/573) por refrigerante y aplicación;
  - carga de refrigerante estimada con una geometría sencilla para 10 kW.
- `escala_PT.m`: escalas de saturación P→T y T→P por aplicación (`escalas_PT.pdf`, `escalas_TP.pdf`).
- `graficos_relativos.m`: COP relativo frente a capacidad volumétrica relativa, y Δpk frente a ΔTdis, con el R290 como centro (`graficos_relativos.pdf`).
- `graficos_diametros.m`: círculos de diámetro de tubería con escala común a las tres líneas (`diametros_tuberia.pdf`).
- Consulta: el R1233zd(E) no encaja en las aplicaciones del R290. Evapora en vacío y su VCC es 6–7 veces menor; sirve para enfriadoras centrífugas y bombas de calor de alta temperatura.

---

## Pendiente

- [ ] Añadir al método del PDF el párrafo sobre la base de comparación (texto en `docs/base_comparacion.md`).
- [ ] Añadir, si se quiere, la reseña histórica como introducción del PDF (texto en `docs/resena_historica.md`).
- [ ] Comprobar los datos dudosos de la reseña histórica (lista en `docs/resena_historica.md`).
- [ ] Revisar los GWP (tomados de AR4 de memoria) con el Anexo I del Reglamento 2024/573.
- [ ] Comprobar en la EN 378-1 el límite práctico y los escalones m₁, m₂ y m₃ del R290.
- [ ] Contrastar los datos de la FDS con la ficha del proveedor de R290.
- [ ] Borrar el clon antiguo `C:\Users\Usuario\R290_prestaciones` (redundante).
