# Email signature

HTML signature of `hello@maxime-lenne.fr`: `assets/signature.html`, served at
<https://maxime-lenne.fr/assets/signature.html>. White Wood Tech, N8Ninja and HashQuiz have their own version in their
website repository, with the same layout.

## Install it

Install it after the first production deployment: its images are loaded from maxime-lenne.fr.

- **Gmail:** open the page, select all, copy, then paste in Settings › General › Signature.
- **Apps with an HTML signature field (Airmail…):** paste the source of `assets/signature.html`.

## Dynamic call to action

The signature holds two URLs that never change, so it is installed once:

| URL | Content | Source |
|---|---|---|
| `/signature/cta.png` | Image of the call to action | `signature/cta-image.html`, captured by `scripts/export-signature-cta.sh` |
| `/signature/cta/` | Redirect to its target | `signature/cta.html` |

Both are rebuilt on every deployment. The first one available is shown:

1. `campaign` in `_data/signature.yml`, when it is set (event, launch…)
2. the latest French blog article
3. `default` in `_data/signature.yml`

Titles are cut after two lines. The image only exists in deployed sites: run `make production` then
`scripts/export-signature-cta.sh` to see it locally.

Emails already sent follow the change too, but mail clients may keep the previous image in cache for a while. When a client
blocks images, the link stays, with the alternative text.

## Kept away from robots

These pages are for the owner only, never for search engines or AI assistants. `robots.txt` disallows `/signature/` and
`/assets/signature.html`, each page carries a `noindex` meta tag, and the sitemap leaves them out. Googlebot and Bingbot
may still read `/assets/signature.html`: it was online without `noindex`, and a blocked robot never sees that tag. Once
the page is out of their results, delete their group from `robots.txt`. Mail clients still load the images: they do not
read `robots.txt`.
