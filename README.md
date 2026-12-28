# Besiktningssystem – BRF Umeälven

Första prototypen för lägenhetsbesiktning.

## Innehåll
- Lägenhetsuppgifter och besiktningsdatum
- Rumsval och ytor: Vägg 1–4, tak och golv
- Anmärkningsfält med möjlighet till svensk taligenkänning där webbläsaren stöder det
- Fotoval via enhetens kamera eller bildbibliotek
- Tillfälligt testprotokoll och JSON-export

## Viktigt
Denna första version är en fristående prototyp. Den är **inte ansluten till Supabase**, lagrar inte besiktningsuppgifter permanent och har ingen inloggning eller behörighetsstyrning. Använd endast påhittade testuppgifter tills säker autentisering, RLS-policyer och privat Storage-åtkomst har byggts och testats.

## Publicering
GitHub Pages behöver aktiveras i repositoryts Settings → Pages. Välj Deploy from a branch, branch `main`, folder `/ (root)`.
