##########################################################################################
# Szenario «Rentenalter 66» mit dem BSV-Basismodell (Stand 09/2025)                     #
# Aufruf: Rscript run_refage.R <Pfad zum Ordner basismodell_092025> <Ausgabeordner>       #
##########################################################################################

args <- commandArgs(trailingOnly = TRUE)
proj <- normalizePath(args[1])
outd <- normalizePath(args[2], mustWork = FALSE)
dir.create(outd, showWarnings = FALSE, recursive = TRUE)
setwd(proj)

invisible(lapply(c("tidyverse", "simputation", "readxl", "rsample", "broom", "strucchange"),
                 library, character.only = TRUE))
options(readr.show_col_types = FALSE)

source("scripts/other/aux_fun.R")
source("scripts/model/1_initialize_parameters.R")
PAR_BASE <- PAR

# Referenzalter-Tabellen. ----------------------------------------------------------------

# BSV-Standard: AHV 21 (Frauen auf 65 bis 2028), Männer 65.
REF_BSV <- PAR_BASE$reftab

# Szenario: ab 2030 beide Geschlechter in Schritten von 3 Monaten pro Jahr auf 66 (2033).
REF_66 <- tribble(
  ~ year, ~ sex, ~ refage,
  2024, "f", 64,
  2025, "f", 64 + 1/4, 2026, "f", 64 + 2/4, 2027, "f", 64 + 3/4, 2028, "f", 65,
  2030, "f", 65 + 1/4, 2031, "f", 65 + 2/4, 2032, "f", 65 + 3/4, 2033, "f", 66,
  2024, "m", 65,
  2030, "m", 65 + 1/4, 2031, "m", 65 + 2/4, 2032, "m", 65 + 3/4, 2033, "m", 66)

# Ein Lauf der Referenzprojektion (Skripte 2, 3, 5 unverändert). --------------------------

run_projection <- function(reftab, real) {
  PAR <<- PAR_BASE
  PAR$reftab <<- reftab
  PAR$real   <<- real
  PAR$write  <<- FALSE
  # 'bands = TRUE' überspringt die Schlussausgabe in Skript 5, die auf eine nicht
  # vorhandene Spalte 's' zugreift; Skript 6 wird hier nicht ausgeführt.
  PAR$bands  <<- TRUE
  # Rundung in Skript 5 neutralisieren, damit Differenzen nicht auf 100 Mio. springen.
  assign("round", function(x, digits = 0) x, envir = globalenv())
  on.exit(rm("round", envir = globalenv()))
  source("scripts/model/2_prepare_inputs.R")
  source("scripts/model/3_adjust_scenarios.R")
  source("scripts/model/5_reference_projection.R")
  RES_TAB %>% select(year, ref)
}

res <- list()
for (real in c(TRUE, FALSE)) {
  lab <- ifelse(real, "real", "nominal")
  base <- run_projection(REF_BSV, real) %>% rename(basis = ref)
  scen <- run_projection(REF_66,  real) %>% rename(rentenalter66 = ref)
  res[[lab]] <- left_join(base, scen, by = "year") %>%
    mutate(differenz = rentenalter66 - basis,
           differenz_pct = 100 * differenz / basis,
           preise = lab)
}

OUT <- bind_rows(res)
write_delim(OUT, file.path(outd, "rentenalter66.csv"), delim = ";")

# Abgleich mit der publizierten Referenz (gerundete Werte). -------------------------------

PUB <- read_delim("data/output/proj_exp_real.csv")
CHECK <- res$real %>% select(year, basis) %>%
  left_join(PUB, by = "year") %>%
  mutate(basis_gerundet = ifelse(year >= 2035, round(basis, -2), round(basis)),
         gleich = basis_gerundet == ref)
write_delim(CHECK, file.path(outd, "abgleich_publikation.csv"), delim = ";")

# Test der vermuteten Fehlerstelle (Spalte 's') in Skript 5. ------------------------------

PAR <- PAR_BASE; PAR$write <- FALSE; PAR$bands <- FALSE
bug <- tryCatch({
  source("scripts/model/2_prepare_inputs.R")
  source("scripts/model/3_adjust_scenarios.R")
  source("scripts/model/5_reference_projection.R", echo = FALSE, print.eval = TRUE)
  "kein Fehler"
}, error = function(e) conditionMessage(e))
writeLines(bug, file.path(outd, "test_spalte_s.txt"))

print(CHECK, n = Inf)
print(OUT, n = Inf, width = Inf)
cat("\nTest Spalte 's':", bug, "\n")
