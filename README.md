# Bioinformatics, Data Science, and Biomedical Research Lab website

(Kabir's Research Group)

Static site for GitHub Pages.

## Edit

1. Change the text in `_pages/` (not the HTML files in the main folder, which are generated).
2. Run `powershell -ExecutionPolicy Bypass -File build.ps1`.
3. Open `index.html` to check the result.

The lab name is set once, near the top of `build.ps1`. Lab members go in `_pages/people.html`, where a template is ready to copy. The header, footer and profile links are in `_pages/_layout.html`. Colours are at the top of `assets/style.css`. The downloadable CV is `assets/Md_Humaun_Kabir_CV.pdf`; replace that file, keeping its name, when the CV changes.

## Update the citation figures

Run `powershell -ExecutionPolicy Bypass -File update-citations.ps1`. It reads Google Scholar, updates the Publications page and rebuilds the site. Publish afterwards as usual.

## Publish

1. On GitHub, create a public repository named `MdHumaunKabir.github.io`.
2. Choose **Add file > Upload files**, drag in everything in this folder, and commit.
3. In **Settings > Pages**, set the source to **Deploy from a branch**, branch `main`, folder `/ (root)`.
4. The site appears at `https://mdhumaunkabir.github.io` after a few minutes.
