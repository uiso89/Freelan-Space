<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:c8db0aa1918611ded6f9466039c9e57419c2dcbe9cda8360c17930dbc941c8ef -->

# Public website

The `website/` directory contains the public Freelan Space website. It is a static site; no login or backend is required to view it. To preview locally from the repository root:

```sh
python3 -m http.server 4173 --directory website
```

Open `http://localhost:4173/`. To publish, host the contents of `website/` as static files over HTTPS. The site uses local brand and font assets, so retain the `assets/` directory when deploying.


<!-- /coderabbit-ai-generated:v1 -->
