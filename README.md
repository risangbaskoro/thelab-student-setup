
## Student laptop setup

Di Puri, setup laptop Windows dengan run command berikut:

```shell
# Windows
irm https://raw.githubusercontent.com/risangbaskoro/thelab-student-setup/main/setup.ps1 | iex
```

Command itu akan mengubah DNS dari komputer student ke Pi serta mengubah policy dari Chromium-based browsers.

## Chromium-based browsers policies:

1. Disabled password manager dan autofill.
2. Disabled promotional bloat.
3. Disabled Google account & sync.
4. Enforce single browser profile.
5. (TODO) Disable Chrome extensions.
