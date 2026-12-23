# Internal translation table for theme_ltsummary_language(), extracted from
# gtsummary 2.7.0 (gtsummary:::lst_translations). gtsummary is MIT-licensed
# and its authors hold copyright in this package (see DESCRIPTION and
# decisions/0015). Re-run after a gtsummary upgrade changes the table.
stopifnot(packageVersion("gtsummary") >= "2.7.0")

lst_translations <- lapply(gtsummary:::lst_translations, function(e) {
  keys <- ls(e, all.names = TRUE)
  vapply(keys, function(k) get(k, envir = e), character(1))
})
lst_translations <- lst_translations[sort(names(lst_translations))]

usethis::use_data(lst_translations, internal = TRUE, overwrite = TRUE)
