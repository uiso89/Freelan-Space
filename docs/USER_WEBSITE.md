<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:c8db0aa1918611ded6f9466039c9e57419c2dcbe9cda8360c17930dbc941c8ef -->

# Public website

The `website/` directory contains the public Freelan Space website. It is a static site; no login or backend is required to view it. To preview locally from the repository root:

```sh
python3 -m http.server 4173 --directory website
```

<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:ca6ef627d8ea875a54934c8e5277913c78b98a935b7e97ed48c66181edd1869a -->

Open `http://localhost:4173/`. To publish, host the contents of `website/` as static files over HTTPS. The site uses local brand and font assets, so retain the `assets/` directory when deploying.

## Android download

The download button in `website/index.html` points directly to the APK configured as the public referral download when this website was updated. The link is a fixed release URL: publishing a new APK or changing the referral link does not update the website automatically. After publishing and testing a new production-signed universal APK through **Admin → App releases**, replace the button's `href` with its public HTTPS URL and redeploy the website. Verify the link without signing in and test installation on an Android device. Follow `docs/ONE_COMMAND_BUILDS.md` and `docs/APP_UPDATES.md` for signing and publishing; do not distribute a debug APK. If the APK is no longer available, remove or update the link before publishing the site.

<!-- /coderabbit-ai-generated:v1 -->


<!-- /coderabbit-ai-generated:v1 -->
