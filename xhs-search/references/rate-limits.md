# Rate limits

Default wrapper delays:

- `list-feeds`: at least 5 seconds after the previous browser command.
- `search-feeds`: at least 8 seconds after the previous browser command.
- `get-feed-detail`: at least 12 seconds after the previous browser command.
- `user-profile`: at least 12 seconds after the previous browser command.

The wrapper adds 0-4 seconds of random jitter by default and stores timing state in `%USERPROFILE%\.xhs\search_rate_limit.json`.

Optional environment variables:

- `XHS_SEARCH_DELAY_SECONDS`: override the minimum delay for testing or stricter throttling.
- `XHS_SEARCH_JITTER_SECONDS`: override random jitter.
- `XHS_SEARCH_STATE_FILE`: use a different rate-limit state file.
- `XHS_SEARCH_DISABLE_DELAY=1`: disable delay only for local wrapper debugging, not for real Xiaohongshu searching.
