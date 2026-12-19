# Signing / keystore

Android only installs an update over an existing app when both APKs are
signed with the same key. If every CI build generated a fresh debug
keystore, each new build would fail to install over the previous one and
uninstalling would delete save data.

So this project uses **one fixed debug keystore** for playtest builds,
stored as GitHub repository secrets (never committed):

| Secret | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | base64 of the keystore file |
| `ANDROID_KEYSTORE_USER` | key alias |
| `ANDROID_KEYSTORE_PASSWORD` | keystore/key password |

Until those secrets exist, the workflow falls back to a throwaway keystore
and prints a warning. That first APK is only an install proof; set the
secrets before M1 so playtest builds update cleanly.

The original keystore file must also be kept by the project owner outside
GitHub. Losing it means future builds cannot update installed copies.

A separate release keystore will be created before any public release /
Play Store submission.
