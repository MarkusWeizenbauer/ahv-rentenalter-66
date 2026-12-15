# Grafik: OpenAHV vs. BSV-Basismodell 2025 vs. BSV-Finanzperspektiven 2026 (ATLAS)
# Aufruf im Repository-Ordner: Rscript scripts/chart_vergleich.R
suppressMessages(library(tidyverse))
options(readr.show_col_types = FALSE)
oa  <- read_delim("results/openahv/openahv_laeufe.csv")
bsv <- read_delim("results/rentenalter66.csv")
fp  <- read_delim("results/bsv_finanzperspektiven_2026_referenz.csv")

ausg <- bind_rows(
  oa  %>% filter(lauf == "basis", year <= 2040) %>% transmute(year, wert = ausgaben_real2025, modell = "OpenAHV (Preise 2025)"),
  bsv %>% filter(preise == "real") %>% transmute(year, wert = basis, modell = "BSV-Basismodell 2025 (Preise 2024)"),
  fp  %>% transmute(year, wert = ausgaben_real2025, modell = "BSV-Finanzperspektiven 2026, ATLAS (Preise 2025)")) %>%
  mutate(panel = "Ausgaben, Basis (Mrd. Fr., real)", wert = wert / 1000)

spar <- bind_rows(
  oa %>% select(year, lauf, ausgaben_real2025) %>% pivot_wider(names_from = lauf, values_from = ausgaben_real2025) %>%
    filter(year <= 2040) %>% transmute(year, wert = rentenalter66 - basis, modell = "OpenAHV (Preise 2025)"),
  bsv %>% filter(preise == "real") %>% transmute(year, wert = differenz, modell = "BSV-Basismodell 2025 (Preise 2024)")) %>%
  mutate(panel = "Rentenalter 66: Ausgaben-Differenz (Mrd. Fr., real)", wert = wert / 1000)

fonds <- bind_rows(
  oa %>% filter(lauf %in% c("basis", "rentenalter66"), year <= 2040) %>%
    transmute(year, wert = fonds_in_pct_ausgaben,
              modell = ifelse(lauf == "basis", "OpenAHV (Preise 2025)", "OpenAHV, Rentenalter 66")),
  fp %>% transmute(year, wert = fonds_in_pct_ausgaben, modell = "BSV-Finanzperspektiven 2026, ATLAS (Preise 2025)")) %>%
  mutate(panel = "AHV-Fonds in % einer Jahresausgabe")

d <- bind_rows(ausg, spar, fonds) %>%
  mutate(panel = factor(panel, levels = unique(c(ausg$panel[1], spar$panel[1], fonds$panel[1]))))
cols <- c("OpenAHV (Preise 2025)" = "#2a9d8f", "OpenAHV, Rentenalter 66" = "#8ab17d",
          "BSV-Basismodell 2025 (Preise 2024)" = "#1b6ca8",
          "BSV-Finanzperspektiven 2026, ATLAS (Preise 2025)" = "#d1495b")
p <- ggplot(d, aes(year, wert, colour = modell)) + geom_hline(yintercept = 0, colour = "grey70") +
  geom_line(linewidth = .9) + geom_point(size = 1.3) +
  facet_wrap(~ panel, ncol = 3, scales = "free_y") + scale_colour_manual(values = cols) +
  labs(x = NULL, y = NULL, colour = NULL, title = "AHV bis 2040: OpenAHV im Vergleich mit den BSV-Modellen") +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom", strip.text = element_text(face = "bold")) +
  guides(colour = guide_legend(nrow = 2))
ggsave("results/vergleich_openahv_bsv.png", p, width = 14, height = 5.5, dpi = 150)
