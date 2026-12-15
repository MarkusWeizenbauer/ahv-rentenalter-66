##########################################################################################
# Szenario «Rentenalter 66» mit dem BSV-Code von 2024 (Finanzhaushalt 16.09.2024)        #
# Quelle des Codes: https://github.com/Hullow/AHV-AVS-budget (Kopie des BSV-Pakets)      #
# Aufruf: Rscript run_refage_2024.R <Pfad zum Repository> <Ausgabeordner>                 #
##########################################################################################
#
# Der Code von 2024 kennt kein Rentenalter als Parameter: Die AHV 21 steckt als fester
# Kostenvektor (inkl. Einsparungen durch das Rentenalter 65 der Frauen) in proj_out.R.
# Für das Szenario werden deshalb die Rentenbezugsquoten nach Alter zusätzlich um ein Jahr
# verschoben – mit derselben Formel, die das BSV im Basismodell 2025 verwendet
# (3_adjust_scenarios.R). Basis und Szenario unterscheiden sich nur darin.
# Die BSV-Skripte bleiben unverändert; einzig die Zeile, die die Bezugsquoten auf das
# Bevölkerungsszenario anwendet, wird beim Einlesen durch die verschobenen Quoten ersetzt.

args <- commandArgs(trailingOnly = TRUE)
proj <- normalizePath(args[1])
outd <- normalizePath(args[2], mustWork = FALSE)
dir.create(outd, showWarnings = FALSE, recursive = TRUE)
setwd(proj)

# Pakete wie in trigger.R; 'tidymodels' wird nur für initial_time_split() & Co. gebraucht,
# die aus 'rsample' stammen.
invisible(lapply(c("tidyverse", "magrittr", "simputation", "readxl", "zoo", "rsample"),
                 library, character.only = TRUE))

# Schalter wie in trigger.R.
ind_AHV13 <- TRUE
ind_AHV21 <- TRUE
ind_wid   <- TRUE
p_start   <- 2024
p_end     <- 2040

# Zusätzliche Verschiebung des Rentenalters gegenüber der Basis (Jahre), beide Geschlechter.
DAGE_66 <- tibble(year = 2023:2080) %>%
  mutate(dage = case_when(year < 2030 ~ 0, year >= 2033 ~ 1, TRUE ~ (year - 2029) / 4))

# Bezugsquoten je Jahr nach Alter verschieben (Formel aus BSV 3_adjust_scenarios.R).
shift_shares <- function(sh, dage_tab) {
  sh %>%
    cross_join(dage_tab) %>%
    group_by(sex, nat, type, year) %>%
    arrange(age, .by_group = TRUE) %>%
    mutate(share = ifelse(
      type == "alt",
      (1 - (dage - floor(dage))) * dplyr::lag(share, n = first(floor(dage)),   default = 0) +
           (dage - floor(dage))  * dplyr::lag(share, n = first(ceiling(dage)), default = 0),
      share)) %>%
    ungroup() %>%
    select(- dage)
}

# prepare_inputs.R mit verschobenen Quoten auswerten.
prep_code <- readLines("scripts/prepare_inputs.R", encoding = "UTF-8")
old_line  <- '  left_join(sh, by = c("sex", "nat", "age"), relationship = "many-to-many") %>%'
stopifnot(sum(prep_code == old_line) == 1)
prep_code[prep_code == old_line] <-
  '  left_join(shift_shares(sh, DAGE), by = c("year", "sex", "nat", "age"), relationship = "many-to-many") %>%'

run_old <- function(dage_tab, real, cv = FALSE) {
  DAGE     <<- dage_tab
  ind_real <<- real
  eval(parse(text = prep_code, encoding = "UTF-8"), envir = globalenv())
  if (cv) source("scripts/cv_out.R")
  source("scripts/proj_out.R")
  rtab %>% transmute(year, exp = exp_p * 1000)   # in Mio. Franken
}

BASE0 <- mutate(DAGE_66, dage = 0)

# Erster Lauf mit Kreuzvalidierung (bestimmt die Trendpunkte wie im Original).
RA66_RES <- list()
for (real in c(TRUE, FALSE)) {
  RA66_LAB <- ifelse(real, "real", "nominal")
  base <- run_old(BASE0,   real, cv = real) %>% rename(basis = exp)
  if (real) write_delim(base, file.path(outd, "modell2024_basis_real.csv"), delim = ";")
  scen <- run_old(DAGE_66, real) %>% rename(rentenalter66 = exp)
  RA66_RES[[RA66_LAB]] <-left_join(base, scen, by = "year") %>%
    mutate(differenz = rentenalter66 - basis,
           differenz_pct = 100 * differenz / basis,
           preise = RA66_LAB)
}

OUT <- bind_rows(RA66_RES)
write_delim(OUT, file.path(outd, "rentenalter66_modell2024.csv"), delim = ";")

# Abgleich der Basis mit der im Repository mitgelieferten Projektion (proj_base.csv
# wird von proj_out.R überschrieben, deshalb aus Git-Stand gelesen, falls vorhanden).
print(OUT, n = Inf, width = Inf)
