<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:c8db0aa1918611ded6f9466039c9e57419c2dcbe9cda8360c17930dbc941c8ef -->

# Public website

<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:68f26cc59a63a4c8184bd6c9522a21470a1a73ac6047395dd9684fe51a1a6f69 -->

<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:4c9da8e23be14a2fcef7979271aacae6fd93be49e316238e6d3ba204f70068dc -->

The `website/` directory contains the public Freelan Space website. No login is required to view it. The separate tips page reads published content from Supabase. To preview locally from the repository root:

<!-- /coderabbit-ai-generated:v1 -->

<!-- /coderabbit-ai-generated:v1 -->

```sh
python3 -m http.server 4173 --directory website
```

<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:ca6ef627d8ea875a54934c8e5277913c78b98a935b7e97ed48c66181edd1869a -->

Open `http://localhost:4173/`. To publish, host the contents of `website/` as static files over HTTPS. The site uses local brand and font assets, so retain the `assets/` directory when deploying.

<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:99d033ce0d73a83802dda664940009ca4e880f2cdef943bb96abf56950aa1622 -->

## Instagram tips

<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:940bc12cfc30ea104475e17ed79df04cdc34846e3c223e7013afcd0d824d311d -->

Apply `supabase/migrations/20261215000000_website_instagram_tips.sql` after earlier migrations and deploy the updated static website and Windows admin app. In **App management → Website Instagram tips**, an editor can create or edit a tip, add an optional HTTPS source link, save it as a draft, publish it, unpublish it, or delete it. Add a public Instagram reel URL or YouTube Shorts, video, or share URL in the source link field to show the video on the tips page. Other HTTPS sources remain links. Embedding and playback depend on the source platform and the video owner; the source link remains available if playback is restricted. Administrators with viewer access can inspect drafts but cannot change them. The website displays up to 100 published tips, newest publication first. Tip text is entered by the administrator and is shown as entered in every website language. Tips are curated manually; the site does not automatically retrieve Instagram updates. The website uses the public project URL and publishable key configured in `website/app.js`; change these for a different project. Verify published and draft visibility after deployment.

<!-- /coderabbit-ai-generated:v1 -->

## Android download

<!-- /coderabbit-ai-generated:v1 -->

The download button in `website/index.html` points directly to the APK configured as the public referral download when this website was updated. The link is a fixed release URL: publishing a new APK or changing the referral link does not update the website automatically. After publishing and testing a new production-signed universal APK through **Admin → App releases**, replace the button's `href` with its public HTTPS URL and redeploy the website. Verify the link without signing in and test installation on an Android device. Follow `docs/ONE_COMMAND_BUILDS.md` and `docs/APP_UPDATES.md` for signing and publishing; do not distribute a debug APK. If the APK is no longer available, remove or update the link before publishing the site.

<!-- /coderabbit-ai-generated:v1 -->


<!-- /coderabbit-ai-generated:v1 -->
