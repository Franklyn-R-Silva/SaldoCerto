# R8/ProGuard keep rules for SaldoCerto (release builds).
#
# Only the Android/Java layer is shrunk/obfuscated — the Flutter/Dart code is
# AOT-compiled and untouched. Most plugins ship their own consumer rules; the
# entries below cover the ones that rely on reflection at runtime.

# --- flutter_local_notifications ------------------------------------------
# Serializes scheduled-notification details via Gson (reflection), so its model
# classes and Gson's generic machinery must survive shrinking.
-keep class com.dexterous.** { *; }
-keep class com.google.gson.** { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes InnerClasses,EnclosingMethod

# --- androidx biometric (local_auth) --------------------------------------
-keep class androidx.biometric.** { *; }

# --- Flutter embedding (belt-and-suspenders; the Flutter plugin also keeps it) --
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugin.** { *; }

# Flutter's embedding references Play Core (deferred components / split install)
# classes that this app doesn't use, so they're absent at build time. We don't
# ship deferred components, so it's safe to ignore the missing references.
-dontwarn com.google.android.play.core.**

# Silence warnings from optional deps referenced but not present on device.
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**
