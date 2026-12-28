# If you want to help me

<a href="https://www.buymeacoffee.com/daboynb" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/default-orange.png" alt="Buy Me A Coffee" height="41" width="174"></a>

# What is it?

Build an empty APK that takes the place of an app you don't want, so that it can't be installed or updated.
The APK is just a manifest, with no code inside, and weighs less than 15 KB.

# Instructions, how to?

1) Fork this repo.
2) Open the **Actions** tab of your fork and enable the workflows.
3) Select **Build placeholder**, then **Run workflow**, and type the package name of the app you want to block.
4) When it finishes, open the run and download **Placeholder** from the artifacts: the APK is inside the zip.
5) Uninstall the real app from your phone, then install the APK.

No files to edit.

# Use your own signing key (optional)

Without a key, every build is signed with a new random one. It works, but to install a newer build you have to
uninstall the previous one first. To avoid that, create a key and keep a backup of it:

```
keytool -genkeypair -keystore release.jks -storetype PKCS12 -alias release -keyalg RSA -keysize 4096 -validity 10950
```

Then, in your fork, go to Settings → Secrets and variables → Actions and add:

- `KEYSTORE_BASE64`: the output of `base64 -w 0 release.jks` (on macOS, `base64 -i release.jks`)
- `KEYSTORE_PASSWORD`: the password you chose

Never commit the key to the repo.

# Build it on your computer

You need a JDK and the Android SDK, with `ANDROID_HOME` pointing at the SDK. On Windows, use Git Bash.

```
sh build.sh com.google.android.safetycore "SafetyCore placeholder"
```

# Thanks

[s1204IT](https://github.com/s1204IT) and [ITESaurabh](https://github.com/ITESaurabh) for the minimal APK,
[YoohPH](https://github.com/YoohPH) for the idea of choosing the package name when running the workflow.
