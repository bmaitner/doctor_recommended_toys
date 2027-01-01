# Download every set in the Brickset database, with its tags, through the
# Brickset API (v3): https://brickset.com/article/52664/api-version-3-documentation
#
# Needs a free API key (https://brickset.com/tools/webservices/requestkey)
# saved as BRICKSET_KEY in a .Renviron file at the top of the repository:
#   BRICKSET_KEY=your-key-here
#
# Run from the repository root:
#   Rscript posts/2027-01-01-lego-biodiversity/R/01_fetch_brickset.R
#
# Each page of results is cached in data-raw/pages/, so a run that stops
# (for example at the daily API limit) picks up where it left off.
# data-raw/ is not committed: it is Brickset's data, not ours to republish.

library(httr2)
library(jsonlite)
library(dplyr)
library(purrr)
library(tidyr)

post_dir <- "posts/2027-01-01-lego-biodiversity"
raw_dir  <- file.path(post_dir, "data-raw")
page_dir <- file.path(raw_dir, "pages")
dir.create(page_dir, recursive = TRUE, showWarnings = FALSE)

if (file.exists(".Renviron")) readRenviron(".Renviron")
key <- Sys.getenv("BRICKSET_KEY")
if (key == "") stop("BRICKSET_KEY is not set. See the comment at the top of this script.")

api <- function(method, ...) {
  resp <- request("https://brickset.com/api/v3.asmx") |>
    req_url_path_append(method) |>
    req_body_form(apiKey = key, ...) |>
    req_user_agent("doctorrecommendedtoys.com blog analysis (httr2)") |>
    req_retry(max_tries = 3) |>
    req_perform()
  out <- resp_body_json(resp, simplifyVector = FALSE)
  if (!identical(out$status, "success")) stop(method, ": ", out$message)
  out
}

# Sets per year, used to group years into a few large queries.
years_file <- file.path(raw_dir, "years.rds")
if (!file.exists(years_file)) saveRDS(api("getYears", Theme = ""), years_file)
years <- readRDS(years_file)$years |>
  map_dfr(\(y) tibble(year = as.integer(y$year), n = as.integer(y$setCount))) |>
  arrange(year)
message(sum(years$n), " sets listed, ", min(years$year), "-", max(years$year))

# Every call counts against the key's daily limit (100 when this was written),
# including calls that come back empty, so ask only for what is missing.
# Queries spanning many years often came back empty; one year, or a few small
# neighbouring years of up to 500 sets together, is reliable.
cached_years <- function() {
  list.files(page_dir, full.names = TRUE) |>
    map(\(f) readRDS(f)$sets) |> list_flatten() |>
    map_dfr(\(s) tibble(set_id = s$setID, year = as.integer(s$year))) |>
    distinct() |> count(year, name = "have")
}
have <- cached_years()
todo <- years |> left_join(have, by = "year") |>
  mutate(have = coalesce(have, 0L)) |> filter(have < n)
message(nrow(todo), " years still incomplete, ", sum(todo$n - todo$have), " sets missing")

batch <- integer(nrow(todo)); b <- 0; running <- Inf
for (i in seq_len(nrow(todo))) {
  if (running + todo$n[i] > 500) { b <- b + 1; running <- 0 }
  batch[i] <- b; running <- running + todo$n[i]
}
batches <- split(todo, batch)

# The API sometimes answers "success" with no sets. Treat that as a failure:
# wait, retry once, and never cache it.
get_page <- function(yrs, page) {
  for (attempt in 1:2) {
    res <- api("getSets", userHash = "", params = toJSON(
      list(year = yrs, pageSize = 500, pageNumber = page, extendedData = 1),
      auto_unbox = TRUE))
    if (length(res$sets) > 0) return(res)
    message("  empty reply for ", yrs, " page ", page, ", waiting 150 s")
    Sys.sleep(150)
  }
  stop("Still no sets for ", yrs, " page ", page,
       ". Run the script again later; cached pages are kept.")
}

for (bt in batches) {
  yrs     <- paste(bt$year, collapse = ",")
  label   <- paste0(min(bt$year), "-", max(bt$year))
  n_pages <- ceiling(sum(bt$n) / 500)
  for (page in seq_len(n_pages)) {
    f <- file.path(page_dir, sprintf("y%s_p%02d.rds", label, page))
    if (file.exists(f)) next
    res <- get_page(yrs, page)
    saveRDS(res, f)
    message(label, " page ", page, "/", n_pages, ": ", length(res$sets), " of ", res$matches)
    Sys.sleep(15)
  }
}

# Flatten to two tables: one row per set, and one row per set-tag pair.
sets_raw <- list.files(page_dir, full.names = TRUE) |>
  map(\(f) readRDS(f)$sets) |>
  list_flatten()

chr <- function(x) if (is.null(x)) NA_character_ else as.character(x)
int <- function(x) if (is.null(x)) NA_integer_ else as.integer(x)

sets <- map_dfr(sets_raw, \(s) tibble(
  set_id = int(s$setID), number = chr(s$number), variant = int(s$numberVariant),
  name = chr(s$name), year = int(s$year), theme = chr(s$theme),
  theme_group = chr(s$themeGroup), subtheme = chr(s$subtheme),
  category = chr(s$category), pieces = int(s$pieces), minifigs = int(s$minifigs),
  packaging = chr(s$packagingType), url = chr(s$bricksetURL)
)) |> distinct(set_id, .keep_all = TRUE)

set_tags <- map_dfr(sets_raw, \(s) tibble(
  set_id = int(s$setID), tag = as.character(unlist(s$extendedData$tags))
)) |> distinct()

saveRDS(sets, file.path(raw_dir, "sets.rds"))
saveRDS(set_tags, file.path(raw_dir, "set_tags.rds"))

# Every tag with how many sets carry it: the input for the taxonomy mapping.
set_tags |> count(tag, name = "n_sets", sort = TRUE) |>
  write.csv(file.path(raw_dir, "tag_counts.csv"), row.names = FALSE)

if (nrow(sets) < sum(years$n)) warning("Got ", nrow(sets), " sets but Brickset lists ", sum(years$n))
message(nrow(sets), " sets, ", n_distinct(set_tags$tag), " distinct tags, ",
        n_distinct(set_tags$set_id), " sets with at least one tag")
