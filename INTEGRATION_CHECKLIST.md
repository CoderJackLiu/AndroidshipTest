# 虚幻引擎 AAR 集成检查清单 ✅

## 📦 AAR 信息

- **AAR 路径**: `E:\AndroidAPP\AndroidShipping1\Android\arm64\gradle\app\build\outputs\aar\app-release.aar`
- **AAR 大小**: 92.77 MB
- **支持架构**: arm64-v8a only

---

## ✅ 集成前准备

### 1. 环境要求
- [ ] Android Studio Arctic Fox (2020.3.1) 或更高版本
- [ ] Gradle 7.0+
- [ ] Android SDK API Level 21-34
- [ ] NDK r25 或更高（如果需要重新编译）

### 2. 项目配置检查
- [ ] `minSdkVersion >= 21`
- [ ] `compileSdk >= 33`
- [ ] `targetSdkVersion >= 33`

---

## 📥 步骤 1: 添加 AAR 文件

### 选择一种方式：

#### A. 本地文件方式 (最简单)
- [ ] 创建 `app/libs/` 目录
- [ ] 复制 `app-release.aar` 到 `app/libs/`
- [ ] 在 `app/build.gradle` 添加：
  ```gradle
  dependencies {
      implementation files('libs/app-release.aar')
  }
  ```

#### B. Maven 本地仓库方式 (推荐)
- [ ] 参考 `AAR_INTEGRATION_GUIDE.md` 中的 Maven 发布步骤
- [ ] 发布 AAR 到本地 Maven 仓库
- [ ] 在项目中通过坐标引用

---

## ⚙️ 步骤 2: 配置 build.gradle

### 2.1 基本配置
```gradle
android {
    compileSdk 34
    
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
        
        ndk {
            abiFilters 'arm64-v8a'  // ✅ 必需
        }
        
        multiDexEnabled true  // ✅ 推荐
    }
    
    compileOptions {
        sourceCompatibility JavaVersion.VERSION_1_8
        targetCompatibility JavaVersion.VERSION_1_8
    }
    
    packagingOptions {
        pickFirst 'lib/arm64-v8a/*.so'  // ✅ 必需
    }
}
```

- [ ] 已配置 `compileSdk 34`
- [ ] 已配置 `minSdkVersion 21`
- [ ] 已配置 `ndk.abiFilters`
- [ ] 已配置 `packagingOptions`

### 2.2 依赖配置
```gradle
dependencies {
    implementation files('libs/app-release.aar')
    
    // 必需依赖
    implementation 'androidx.appcompat:appcompat:1.6.1'
    implementation 'androidx.lifecycle:lifecycle-extensions:2.2.0'
    annotationProcessor 'androidx.lifecycle:lifecycle-compiler:2.6.1'
    
    // MultiDex
    implementation 'androidx.multidex:multidex:2.0.1'
}
```

- [ ] 已添加 AAR 依赖
- [ ] 已添加 androidx.appcompat
- [ ] 已添加 lifecycle
- [ ] 已添加 multidex（如果需要）

---

## 📝 步骤 3: 配置 AndroidManifest.xml

### 3.1 必需权限
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" 
    android:maxSdkVersion="28" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"
    android:maxSdkVersion="32" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
```

- [ ] 已添加 INTERNET 权限
- [ ] 已添加 ACCESS_NETWORK_STATE 权限
- [ ] 已添加存储权限（如果需要）
- [ ] 已添加其他必需权限

### 3.2 Activity 配置
```xml
<activity
    android:name=".MainActivity"
    android:exported="true"
    android:screenOrientation="landscape"
    android:configChanges="orientation|keyboardHidden|screenSize">
    <intent-filter>
        <action android:name="android.intent.action.MAIN" />
        <category android:name="android.intent.category.LAUNCHER" />
    </intent-filter>
</activity>
```

- [ ] MainActivity 继承自 `GameActivity`
- [ ] 已设置 `android:screenOrientation`
- [ ] 已设置 `android:configChanges`

---

## 💻 步骤 4: 编写代码

### 4.1 MainActivity
```java
import com.epicgames.unreal.GameActivity;

public class MainActivity extends GameActivity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
    }
}
```

- [ ] 创建 MainActivity
- [ ] 继承 GameActivity
- [ ] 调用 super.onCreate()

### 4.2 Application 类（推荐）
```java
import com.epicgames.unreal.GameApplication;

public class MyApplication extends GameApplication {
    @Override
    public void onCreate() {
        super.onCreate();
        MultiDex.install(this);  // 如果启用了 MultiDex
    }
}
```

- [ ] 创建 Application 类
- [ ] 继承 GameApplication
- [ ] 在 Manifest 中声明

---

## 🔒 步骤 5: ProGuard 配置（如果启用混淆）

将 `sample-proguard-rules.pro` 的内容添加到 `app/proguard-rules.pro`

- [ ] 已添加 UE 类保留规则
- [ ] 已添加 native 方法保留规则
- [ ] 已添加反射相关规则

---

## 🧪 步骤 6: 测试

### 6.1 编译测试
```bash
./gradlew assembleDebug
```

- [ ] ✅ Gradle 同步成功
- [ ] ✅ 编译成功，无错误
- [ ] ✅ APK 生成成功

### 6.2 安装测试
```bash
./gradlew installDebug
```

- [ ] ✅ 安装到设备成功
- [ ] ✅ 应用启动正常
- [ ] ✅ UE 引擎初始化成功

### 6.3 功能测试
- [ ] ✅ 触摸/输入响应正常
- [ ] ✅ 屏幕旋转正常
- [ ] ✅ 应用切换到后台/前台正常
- [ ] ✅ 退出应用正常
- [ ] ✅ 权限申请正常

### 6.4 性能测试
- [ ] ✅ FPS 正常
- [ ] ✅ 内存使用正常
- [ ] ✅ CPU 使用正常
- [ ] ✅ 无明显卡顿

---

## ⚠️ 常见问题排查

### 问题 1: 找不到 .so 文件
```
Error: couldn't find libUnreal.so
```

**解决方案**:
- [ ] 检查 `ndk.abiFilters` 是否设置为 `'arm64-v8a'`
- [ ] 检查设备是否支持 arm64-v8a
- [ ] 清理重新构建: `./gradlew clean assembleDebug`

### 问题 2: 方法数超过 64K
```
Error: Cannot fit requested classes in a single dex file
```

**解决方案**:
- [ ] 启用 MultiDex: `multiDexEnabled true`
- [ ] 添加 MultiDex 依赖
- [ ] 在 Application 中调用 `MultiDex.install(this)`

### 问题 3: 资源冲突
```
Error: Duplicate resources
```

**解决方案**:
- [ ] 在 `packagingOptions` 中使用 `pickFirst` 或 `exclude`

### 问题 4: 内存不足
```
Error: OutOfMemoryError
```

**解决方案**:
- [ ] 在 `gradle.properties` 中增加内存:
  ```properties
  org.gradle.jvmargs=-Xmx4096m
  ```

### 问题 5: APK 太大
**解决方案**:
- [ ] 使用 Android App Bundle (AAB) 代替 APK
- [ ] 启用 ProGuard/R8 代码压缩
- [ ] 考虑动态加载 .so 文件

---

## 📦 步骤 7: 打包发布

### 7.1 生成 Release APK
```bash
./gradlew assembleRelease
```

- [ ] ✅ Release APK 生成成功
- [ ] ✅ 已签名（如果配置了签名）

### 7.2 生成 AAB（推荐）
```bash
./gradlew bundleRelease
```

- [ ] ✅ AAB 生成成功
- [ ] ✅ 已签名

### 7.3 测试 Release 版本
- [ ] ✅ 在真机上测试 Release 版本
- [ ] ✅ ProGuard 混淆后功能正常
- [ ] ✅ 性能符合预期

---

## 📚 参考文档

- [ ] 阅读 `AAR_INTEGRATION_GUIDE.md` - 完整集成指南
- [ ] 查看 `sample-integration-build.gradle` - 示例配置
- [ ] 查看 `sample-proguard-rules.pro` - ProGuard 规则

---

## ✅ 最终检查

- [ ] 所有必需配置已完成
- [ ] 应用能正常编译和运行
- [ ] 功能测试全部通过
- [ ] 性能符合预期
- [ ] 已准备好发布

---

## 🎉 集成完成！

恭喜！你已成功集成虚幻引擎 AAR。

如有问题，请参考 `AAR_INTEGRATION_GUIDE.md` 中的详细说明。

