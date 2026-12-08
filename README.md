# Patch of Exile

Independent, unofficial community patch atlas. Not affiliated with, endorsed, sponsored or operated by Grinding Gear Games. Path of Exile, Path of Exile 2 and related trademarks and game content belong to their respective rights holders. All third-party rights reserved. Community reactions and inferred associations are unofficial. Visual styling is independently created; do not extract game assets or use official logos.

Sources: [Official game website](https://pathofexile2.com/), [patch reference](https://pathofexile2.com/community/post/683), [PoE Ninja](https://poe.ninja/), [PoE2DB](https://poe2db.tw/us/). Verify source version and redistribution permissions before release.

## Voting privacy
The application assigns a random browser identifier in an HttpOnly cookie, lasting up to one year. The database stores that identifier, patch ID, reaction and event timestamps. Public feed displays patch reactions, not voter identifiers. Clearing cookies does not delete historical database records. Operator must establish retention and deletion procedures before public launch.

## Deployment
# Deploy Patch Atlas
1. Create a Supabase project. Run schema.sql in its SQL Editor.
2. Upload this directory to a new GitHub repository (do not include secrets).
3. Import that repository in Vercel, framework preset Other, no build command.
4. Set SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY in Vercel project environment variables. Use the project URL and server-only service role key. Redeploy.
5. Open the assigned vercel.app domain. Vote in one browser and check another within three seconds. Test switching and removing a vote, reload persistence and ticker navigation.

Anonymous browser cookie identity, one current reaction per patch entry per cookie. Clearing cookies bypasses identity; not a verified-person poll. Server rate limit is per cookie. Public launch at scale needs stronger anti-abuse, pagination/caching and load testing. Feed polls every three seconds; not a WebSocket subscription. No historical local votes imported. Do not expose the service key. Database setup and hosted integration have not been tested here.

## Community contributions
Fork the [community repository](https://github.com/angstyaeriion/patch-of-exile/fork) and read [CONTRIBUTING.md](CONTRIBUTING.md). Only complete, functional, previewable builds or adjustments will be reviewed for integration. Trusted, passionate Ezomytes may be invited to share repository moderation and maintenance at the project owner's discretion.

## Site build version
The website version is independent of the Path of Exile 2 patch version. Update `version.json` for each release and keep the footer fallback version in both HTML pages aligned. Initial site version: 0.1.0.
