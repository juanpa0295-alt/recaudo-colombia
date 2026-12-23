# Réplica: El recaudo tributario en Colombia, 1970-2025
# Paquetes: install.packages(c("readxl", "dplyr", "stringr", "jsonlite"))
library(readxl); library(dplyr); library(stringr)
dir.create("data", showWarnings = FALSE)

# 1. Descarga (solo si los archivos no existen)
zip_dian <- "data/recaudo_anual.zip"
if (!file.exists(zip_dian)) download.file(paste0(
  "https://www.dian.gov.co/dian/cifras/EstadisticasRecaudo/",
  "Recaudo-anual-por-tipo-de-impuesto-1970-2026.zip"), zip_dian, mode = "wb")
unzip(zip_dian, exdir = "data/recaudo_anual")
excel <- list.files("data/recaudo_anual", "\\.xlsx?$", full.names = TRUE)[1]

csv_pib <- "data/pib_banco_mundial.csv"
if (!file.exists(csv_pib)) {
  api <- jsonlite::fromJSON(paste0("https://api.worldbank.org/v2/country/COL/",
    "indicator/NY.GDP.MKTP.CN?format=json&per_page=100"))[[2]]
  write.csv(na.omit(data.frame(anio = as.integer(api$date), pib = api$value)),
            csv_pib, row.names = FALSE)
}

# 2. Limpieza. Columnas del Excel: 1 año, 3 renta, 6 IVA interno,
#    16 CREE, 27 IVA externo, 30 total DIAN (millones de pesos)
num <- function(x) coalesce(suppressWarnings(as.numeric(x)), 0)
crudo <- read_excel(excel, col_names = FALSE)
datos <- tibble(texto = as.character(crudo[[1]]),
                renta = num(crudo[[3]]) + num(crudo[[16]]),
                iva   = num(crudo[[6]]) + num(crudo[[27]]),
                total = num(crudo[[30]])) |>
  filter(str_detect(texto, "^(19|20)\\d{2}"), !str_detect(texto, "p")) |>
  mutate(anio = as.integer(str_sub(texto, 1, 4))) |>
  inner_join(read.csv(csv_pib), by = "anio") |>
  arrange(anio)

# 3. Variables: % del PIB y crecimientos (diferencias de logaritmos x 100)
crec <- function(x) 100 * (log(x) - lag(log(x)))
datos <- datos |> mutate(pct_pib = 100 * total * 1e6 / pib,
                         g_total = crec(total), g_renta = crec(renta),
                         g_iva = crec(iva), g_pib = crec(pib),
                         g_pib_1 = lag(g_pib))

# 4. Modelos
m1 <- lm(g_total ~ g_pib, filter(datos, anio >= 2001))            # ecuación 2
m2 <- lm(g_renta ~ g_pib + g_pib_1, filter(datos, anio >= 2002))  # ecuación 3
m3 <- lm(g_iva   ~ g_pib + g_pib_1, filter(datos, anio >= 2002))  # ecuación 3
lapply(list(total = m1, renta = m2, iva = m3), summary)
lapply(list(total = m1, renta = m2, iva = m3), confint)

# 5. Test de Chow (ecuación 4)
chow <- function(f, d, corte) {
  rss <- function(x) deviance(lm(f, x))
  sep <- rss(filter(d, anio < corte)) + rss(filter(d, anio >= corte))
  k <- length(coef(lm(f, d))); gl <- nrow(d) - 2 * k
  F <- ((rss(d) - sep) / k) / (sep / gl)
  c(F = F, critico = qf(.95, k, gl), p = pf(F, k, gl, lower.tail = FALSE))
}
chow(g_total ~ g_pib, filter(datos, anio >= 2001), 2010)
chow(pct_pib ~ anio,  filter(datos, anio >= 2000), 2010)
