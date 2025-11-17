# ProGuard 规则 - 用于保护虚幻引擎 AAR

# ==================== 虚幻引擎相关 ====================
# 保留所有 UE 相关的类
-keep class com.epicgames.** { *; }
-keep class com.YourCompany.** { *; }

# 保留 native 方法
-keepclasseswithmembernames class * {
    native <methods>;
}

# 保留 GameActivity 及其子类
-keep public class * extends com.epicgames.unreal.GameActivity {
    public <init>(...);
    public *;
}

# 保留 GameApplication
-keep public class * extends com.epicgames.unreal.GameApplication {
    public <init>(...);
    public *;
}

# ==================== AIDL 接口 ====================
-keep class * implements android.os.IInterface { *; }

# 保留 ILicensingService 和相关接口
-keep class com.android.vending.licensing.** { *; }

# ==================== Google Play Services ====================
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# ==================== AndroidX ====================
-keep class androidx.lifecycle.** { *; }
-keep class androidx.appcompat.** { *; }

# ==================== 反射使用的类 ====================
# 保留通过反射调用的类和方法
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes EnclosingMethod
-keepattributes InnerClasses

# ==================== 枚举 ====================
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# ==================== Serializable ====================
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# ==================== Parcelable ====================
-keepclassmembers class * implements android.os.Parcelable {
    public static final ** CREATOR;
}

# ==================== View 构造函数 ====================
-keepclasseswithmembers class * {
    public <init>(android.content.Context, android.util.AttributeSet);
}

-keepclasseswithmembers class * {
    public <init>(android.content.Context, android.util.AttributeSet, int);
}

# ==================== WebView ====================
-keepclassmembers class * extends android.webkit.WebViewClient {
    public void *(android.webkit.WebView, java.lang.String, android.graphics.Bitmap);
    public boolean *(android.webkit.WebView, java.lang.String);
}

-keepclassmembers class * extends android.webkit.WebViewClient {
    public void *(android.webkit.WebView, java.lang.String);
}

# ==================== JavaScript 接口 ====================
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# ==================== 优化设置 ====================
# 不优化特定的包
-keep class com.epicgames.unreal.** { *; }

# 保留行号信息（用于调试崩溃日志）
-keepattributes SourceFile,LineNumberTable

# 如果使用了混淆，重命名时保留源文件名
-renamesourcefileattribute SourceFile

