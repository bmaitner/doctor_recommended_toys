Doctor Recommended Toys publishes posts by academics about toys, action figures and play. If you do research in any field and have something to say about a toy, we'd like to read it.

Posts are plain Markdown files in a GitHub repository. You can write and submit one entirely in your web browser; you don't need to install anything.

## What makes a good post

- **A toy and a lens.** Pick a toy, a toy line or a way of playing, and look at it through what you study.
- **Written for curious non-specialists.** Explain jargon. Around 600 to 1,500 words is typical, but there's no hard limit.
- **Sourced.** Cite the claims a colleague would ask about. Citations work the way they do in R Markdown (see below).
- **Your own.** Use your own photos, or images whose licence allows reuse, and credit them in the caption.

Not sure whether an idea fits? [Open an issue](https://github.com/bmaitner/doctor_recommended_toys/issues/new) and describe it in a sentence or two before you write.

## Submit a post from your browser

You need a free [GitHub account](https://github.com/signup).

1. Open the [post template](https://github.com/bmaitner/doctor_recommended_toys/blob/main/posts/_template/index.md), click **Raw**, and copy everything.
2. Go to the [`posts` folder](https://github.com/bmaitner/doctor_recommended_toys/tree/main/posts) and choose **Add file > Create new file**. GitHub will offer to fork the repository, which gives you your own copy to work in. Accept.
3. In the file name box, type a folder name and then `index.md`, like this:

   ```
   2027-03-14-plastic-dinosaurs/index.md
   ```

   Use today's date and a few words from your title, in lower case with hyphens. Typing the `/` creates the folder.
4. Paste the template, fill in the header at the top, and write your post underneath. The **Preview** tab shows roughly how it will look.
5. Click **Commit changes**, then **Propose changes**, then **Create pull request**. Fill in the short checklist.

That's it. An editor will read your post and may suggest changes as comments on the pull request. Once it's merged, the site rebuilds and your post is live within a few minutes.

### Adding images

After step 5 you have a branch in your fork. Open your post's folder there, choose **Add file > Upload files**, and add your images. Refer to them by file name:

```markdown
![A bag of plastic animals sorted by continent. Photo: your name.](animals.jpg){fig-alt="Plastic animals in rows on a table"}
```

Keep images under about 1 MB each. Always write `fig-alt` text for readers who use screen readers. To show an image next to your post in the list on the home page, set `image:` in the header.

### Adding citations

Put a BibTeX file called `references.bib` in your post's folder (most reference managers and Google Scholar will export one), and keep `bibliography: references.bib` in the header. Then cite with `@key`:

```markdown
The term was coined by @wandersee1999. Children see far more toy animals than toy plants [@wandersee1999, p. 82].
```

The reference list is added to the end of your post automatically.

## The post header

The block between the `---` lines at the top of the template tells the site about your post.

| Field | What to put |
|---|---|
| `title` | Your headline. |
| `description` | One or two sentences. Shown in the post list and in link previews. |
| `author` | Your name, affiliation and, if you like, a link and ORCID. Add a second `- name:` block for a co-author. |
| `date` | The date you submit, as `YYYY-MM-DD`. The editor may update it on publication. |
| `categories` | Two to four, in lower case. Check the home page and reuse existing ones where you can. |
| `image` | Optional. File name of an image in your post's folder. |
| `bibliography` | Delete this line if you have no citations. |
| `license` | Optional. Add `license: "CC BY"` to let others reuse your post. Without it, you keep all rights. |

## Disclosure

Say so in the post if you were given the toy for free, have a financial relationship with its maker, or are using affiliate links. A line at the end is enough.

## Copyright and licence

You keep the copyright in what you write and in the images you make. Posts are "all rights reserved" by default: other people can read, link to and briefly quote your post, but they need your permission to republish it.

By submitting a post you confirm that:

- it is your own work, and you have the right to publish everything in it, including any images;
- you give Doctor Recommended Toys a non-exclusive, royalty-free licence to publish, display and distribute it as part of the site, its feed and its public GitHub repository, and to make minor edits agreed with you during review.

This licence is non-exclusive, so you remain free to publish your post anywhere else. If you later want a post taken down, ask and we'll remove it from the site. Copies may remain in the repository's history and in other people's forks, which we can't recall.

**Want to allow reuse?** Add a Creative Commons licence to your post's header, and a "Reuse" note will appear at the end of the post:

```yaml
license: "CC BY"
```

Code blocks in posts are released under the MIT licence, like the rest of the site's code, so that readers can reuse them. The details for the whole repository are in [LICENSE-CONTENT.md](https://github.com/bmaitner/doctor_recommended_toys/blob/main/LICENSE-CONTENT.md).

## Working on your own computer

If you prefer RStudio, VS Code or Positron, install [Quarto](https://quarto.org/docs/get-started/), clone your fork, and run `quarto preview` in the project folder to see the site as you write.

Posts can include R or Python code: name the file `index.qmd` instead of `index.md`. The site's build server has neither language installed, so render the post on your own machine and include the `_freeze` folder that Quarto creates in your pull request. The saved results are then reused when the site is built.

## What happens to your pull request

- A check builds the whole site with your post in it. If it fails, the message usually points to a typo in the header; an editor will help. The first time you contribute, an editor has to approve the check before it runs.
- The built site is attached to the check as a download called `site-preview`, if you want to look at the finished page.
- An editor reviews for clarity, sourcing and fit. Your argument and your voice stay yours.

## Fixing something in an existing post

Every page has an **Edit this page** link. It opens the file on GitHub, where you can make the change and propose it the same way.
