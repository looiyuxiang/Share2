# ML Kit text recognition: only the Latin model is shipped (BM and English).
# The plugin refers to the other scripts' options, which are left out on
# purpose, so the shrinker must not stop on them.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
