# El recaudo tributario en Colombia, 1970-2025

¿El recaudo de cada impuesto responde a la economía al mismo tiempo, o alguno llega tarde?

**Hallazgo:** entre 2002 y 2025, cada punto de crecimiento del PIB se asoció con 1,29 puntos más de recaudo de renta al año siguiente (intervalo del 95%: 0,55 a 2,03). En el IVA ese efecto rezagado no se distingue de cero.

- [Leer el estudio](https://juanpa0295-alt.github.io/recaudo-colombia/)
- [Descargar el PDF](recaudo-colombia.pdf)

## Cómo repetirlo

1. Instala los paquetes: `install.packages(c("readxl", "dplyr", "stringr", "jsonlite"))`
2. Descarga este repositorio y ejecuta `replica.R` desde su carpeta.

El script usa los archivos de `data/`. Si los borras, los descarga de nuevo desde las fuentes.

## Datos

| Archivo | Fuente |
| --- | --- |
| `data/recaudo_anual.zip` | [DIAN, Estadísticas de recaudo](https://www.dian.gov.co/dian/cifras/Paginas/EstadisticasRecaudo.aspx), corte del 26 de noviembre de 2026 |
| `data/pib_banco_mundial.csv` | [Banco Mundial, NY.GDP.MKTP.CN](https://api.worldbank.org/v2/country/COL/indicator/NY.GDP.MKTP.CN?format=json&per_page=100), actualizado el 11 de noviembre de 2026 |

## Límites

Son 24 observaciones anuales y el resultado es una asociación, no una prueba de causa. No está revisado por pares. Si encuentras un error, abre un *issue*.

## Autor

Juan Pablo Ospina Correa, estudiante de Economía, Universidad de Antioquia.
