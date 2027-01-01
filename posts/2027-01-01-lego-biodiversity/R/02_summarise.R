# Turn the raw Brickset download into the small summary tables the post plots.
# Run from the repository root, after 01_fetch_brickset.R:
#   Rscript posts/2027-01-01-lego-biodiversity/R/02_summarise.R
#
# Reads  data-raw/sets.rds, data-raw/set_tags.rds  (not committed)
#        data/tag_taxonomy.csv                     (hand-made: tag -> taxon)
# Writes data/*.csv                                (committed; the post reads these)

suppressPackageStartupMessages({library(dplyr); library(tidyr)})

post_dir <- "posts/2027-01-01-lego-biodiversity"
sets <- readRDS(file.path(post_dir, "data-raw/sets.rds"))
tags <- readRDS(file.path(post_dir, "data-raw/set_tags.rds"))
taxa <- read.csv(file.path(post_dir, "data/tag_taxonomy.csv"), na.strings = "")

# Scope: ordinary sets only (no key rings, books, bundles, or other gear), from
# 1970, when most sets start to carry tags, to 2026, the last complete year.
# Untagged sets are dropped: no tags means "not described", not "no animals".
scope <- sets |>
  filter(category == "Normal", year >= 1970, year <= 2026,
         set_id %in% tags$set_id)
tags <- semi_join(tags, scope, by = "set_id")
bio  <- inner_join(tags, taxa, by = "tag") |> left_join(select(scope, set_id, year), by = "set_id")

# 1. Per year: how many sets, and how many carry at least one tag of each kind.
any_of_kind <- function(rows, name) rows |> distinct(set_id, year) |> count(year, name = name)
yearly <- scope |>
  group_by(year) |>
  summarise(sets = n(), median_pieces = as.integer(median(pieces, na.rm = TRUE)), .groups = "drop") |>
  left_join(tags |> left_join(select(scope, set_id, year), by = "set_id") |> count(year, name = "tags"), by = "year") |>
  left_join(any_of_kind(bio, "any_organism"), by = "year") |>
  left_join(any_of_kind(filter(bio, kingdom == "Animalia"), "animal"), by = "year") |>
  left_join(any_of_kind(filter(bio, kingdom == "Plantae"), "plant"), by = "year") |>
  left_join(any_of_kind(filter(bio, kingdom == "Fungi"), "fungus"), by = "year") |>
  left_join(any_of_kind(filter(bio, kingdom == "Animalia", group != "Unspecified animals"), "named_animal"), by = "year") |>
  left_join(count(bio, year, name = "organism_tags"), by = "year") |>
  mutate(across(everything(), \(x) coalesce(x, 0L)))
write.csv(yearly, file.path(post_dir, "data/yearly.csv"), row.names = FALSE)

# 2. Per year and group: sets with at least one tag in the group.
bio |> distinct(set_id, year, group) |> count(year, group, name = "sets") |>
  complete(year = 1970:2026, group, fill = list(sets = 0L)) |>
  write.csv(file.path(post_dir, "data/yearly_groups.csv"), row.names = FALSE)

# 3. Per tag: how many sets, and the first year it appears.
bio |> group_by(tag) |> summarise(sets = n_distinct(set_id), first_year = min(year), .groups = "drop") |>
  right_join(taxa, by = "tag") |> mutate(sets = coalesce(sets, 0L)) |> arrange(desc(sets)) |>
  write.csv(file.path(post_dir, "data/tag_summary.csv"), row.names = FALSE)

# 4. Per year: how many different organism tags and families appear at all.
named <- filter(bio, group != "Unspecified animals")
richness <- named |> group_by(year) |>
  summarise(tags = n_distinct(tag), families = n_distinct(family, na.rm = TRUE),
            orders = n_distinct(order, na.rm = TRUE), .groups = "drop")
first_seen <- named |> group_by(tag) |> summarise(year = min(year)) |> count(year, name = "new_tags")
richness |> left_join(first_seen, by = "year") |>
  mutate(new_tags = coalesce(new_tags, 0L), cumulative_tags = cumsum(new_tags)) |>
  write.csv(file.path(post_dir, "data/richness.csv"), row.names = FALSE)

# 5. Headline numbers quoted in the text.
overall <- tibble(
  sets_in_database = nrow(sets),
  normal_sets_1970_2026 = sum(sets$category == "Normal" & sets$year >= 1970 & sets$year <= 2026, na.rm = TRUE),
  sets_analysed = nrow(scope),
  distinct_tags = n_distinct(tags$tag),
  organism_tags = n_distinct(bio$tag),
  sets_any_organism = n_distinct(bio$set_id),
  sets_animal = n_distinct(bio$set_id[bio$kingdom == "Animalia"]),
  sets_plant = n_distinct(bio$set_id[bio$kingdom == "Plantae"]),
  sets_fungus = n_distinct(bio$set_id[bio$kingdom == "Fungi"]),
  sets_minifig = sum(coalesce(scope$minifigs, 0L) > 0)
)
write.csv(overall, file.path(post_dir, "data/overall.csv"), row.names = FALSE)
print(t(overall))
