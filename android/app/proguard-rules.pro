# Fix for flutter_local_notifications R8 crash
-keepattributes Signature
-keepattributes *Annotation*

-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class r2.** { *; }
