# JNI 桥接类与 Native 方法保留
-keep class com.hongen.tv.core.NativeCore { *; }
-keepclasseswithmembernames class * {
    native <methods>;
}
# 数据模型 (kotlinx/JSON 反射)
-keep class com.hongen.tv.data.** { *; }
