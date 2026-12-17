# ML Kit text recognition: only the Latin reader is bundled. The plugin
# refers to the Chinese, Devanagari, Japanese and Korean readers, which are
# left out to keep the app small, so R8 must not fail on them.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
