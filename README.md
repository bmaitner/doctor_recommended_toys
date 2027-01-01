# Doctor Recommended Toys

A blog where academics write about toys, action figures and play. Built with [Quarto](https://quarto.org/) and hosted on GitHub Pages.

**Want to write a post?** See [CONTRIBUTING.md](CONTRIBUTING.md). You only need a web browser.

## Licence

Code is under the [MIT licence](LICENSE). Writing and visuals are not: posts belong to their authors, who may choose to add a Creative Commons licence. See [LICENSE-CONTENT.md](LICENSE-CONTENT.md).

## Layout

| Path | What it is |
|---|---|
| `_quarto.yml` | Site settings: title, navbar, footer, theme |
| `index.qmd` | Home page, which lists the posts |
| `about.qmd`, `contribute.qmd` | Static pages. `contribute.qmd` shows `CONTRIBUTING.md`, so edit that file |
| `posts/YYYY-MM-DD-short-title/` | One folder per post: `index.md` or `index.qmd`, plus its images and `references.bib` |
| `posts/_template/` | Starting point for a new post. Not published |
| `posts/_metadata.yml` | Settings shared by all posts |
| `theme/` | Colours (`palette-light.scss`, `palette-dark.scss`), shared styling (`pegwall.scss`) and the home page post grid (`peg-wall.ejs`) |
| `.github/workflows/` | `publish.yml` builds and publishes on every push to `main`; `check.yml` test-builds pull requests |

Only the files listed under `render:` in `_quarto.yml` become pages. A new top-level `.qmd` file is picked up automatically; a top-level `.md` file is not.

## Preview locally

Install [Quarto](https://quarto.org/docs/get-started/) (recent versions of RStudio include it), then:

```
quarto preview
```

## How publishing works

Pushing to `main` runs `publish.yml`, which renders the site and pushes the result to the `gh-pages` branch. GitHub Pages serves that branch.

One-time setup, after the first successful run: **Settings > Pages > Build and deployment > Source: Deploy from a branch**, branch `gh-pages`, folder `/ (root)`.

Posts with R or Python code are not run on the build server. Authors render locally and commit the `_freeze/` folder.

## Reviewing contributions

- Pull requests from contributors are test-built by `check.yml`. A first-time contributor's check waits for an editor to click **Approve and run**.
- `.github/CODEOWNERS` lists the editors who are asked to review. To require a review before merging, add a branch protection rule or ruleset for `main` under **Settings > Branches**.

## Custom domain

The site is served at `doctorrecommendedtoys.com`. Three things keep that working:

- The `CNAME` file at the top of this repository holds the domain. It is listed under `resources:` in `_quarto.yml` so that every publish copies it to the `gh-pages` branch; without it, GitHub Pages forgets the domain on the next publish.
- `site-url` in `_quarto.yml` is set to the domain, so feeds, sitemaps and link previews use it.
- DNS at the registrar points the domain at GitHub Pages: four `A` records for the bare domain and a `CNAME` record for `www`, as listed in [GitHub's guide](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/managing-a-custom-domain-for-your-github-pages-site).

To change the domain, edit `CNAME` and `site-url`, then update DNS.
