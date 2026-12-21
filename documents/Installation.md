# Installation

##### Requirements

- For Android, set `minSdkVersion` to 24 or later and `compileSdkVersion` to 34 or later.
- For iOS, set the deployment target to 13.0 or later.
- The SDK supports both the old and new React Native architectures.

The wrapper is verified with these React Native versions:

| React Native | Architecture | Android Gradle Plugin | Kotlin Gradle Plugin |
| --- | --- | --- | --- |
| 0.76.5 | Old and new | 8.6.0 | 2.0.21 |
| 0.72.4, Java-only app module | Old | 7.4.2 | 1.7.22 |
| 0.72.4, app module with Kotlin code | Old | 7.4.2 | 2.0.21 |

##### Upgrading to 1.2.0

Version 1.2.0 uses native SDK 1.1.2-beta.0 on Android and iOS. On iOS, the wrapper now contains `OmniSegmentKit.xcframework` and no longer depends on the `OmniSegmentKit` pod. On Android, the wrapper now includes `androidx.webkit:webkit:1.16.0` and `androidx.lifecycle:lifecycle-process:2.7.0`.

###### Android

1. In `android/build.gradle`, set `minSdkVersion` to 24 or later and `compileSdkVersion` to 34 or later.

2. If your app uses Android Gradle Plugin 7.x (React Native 0.72 and earlier), add a newer R8 to the `buildscript` classpath in `android/build.gradle`. Put the R8 line before the Android Gradle Plugin line.

   ```groovy
   buildscript {
       dependencies {
           classpath("com.android.tools:r8:8.5.35")
           classpath("com.android.tools.build:gradle")
           // ...
       }
   }
   ```

   Without this line, the build fails at `:app:mergeExtDexDebug` with a `NullPointerException` in D8 when D8 processes `webkit-1.16.0`. An app on Android Gradle Plugin 8.6.0 builds without this line.

3. If your app module contains Kotlin code (the React Native 0.73 and later template uses `MainApplication.kt`), use Kotlin Gradle Plugin 2.0 or later. WebKit 1.16.0 depends on Kotlin standard library 2.1.20, and an older Kotlin compiler reports incompatible Kotlin metadata. If your app module contains only Java code, as in the React Native 0.72 template, you do not need to change the Kotlin version.

   To change the Kotlin Gradle Plugin version, edit `android/build.gradle`. Set `kotlinVersion`, and add the version to the `kotlin-gradle-plugin` classpath line:

   ```groovy
   buildscript {
       ext {
           kotlinVersion = "2.0.21"
       }
       dependencies {
           classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
       }
   }
   ```

   If the classpath line has no version, React Native selects the Kotlin Gradle Plugin version, and `kotlinVersion` alone does not change the compiler. We verified this on React Native 0.76.5: with only `kotlinVersion` set, `:app:compileDebugKotlin` still fails.

   Do not add the `-Xskip-metadata-version-check` compiler flag that the Kotlin error message suggests. With this flag, the Kotlin 1.8 compiler stops with an internal error.

   If you cannot upgrade the Kotlin Gradle Plugin, you can pin the Kotlin standard library to 1.8.22 in `android/build.gradle`:

   ```groovy
   allprojects {
       configurations.all {
           resolutionStrategy.eachDependency { details ->
               if (details.requested.group == 'org.jetbrains.kotlin' && details.requested.name.startsWith('kotlin-stdlib')) {
                   details.useVersion('1.8.22')
               }
           }
       }
   }
   ```

   We do not recommend this setting. WebKit 1.16.0 is built for Kotlin standard library 2.1.20. With the pinned library on React Native 0.72.4 and Kotlin Gradle Plugin 1.8.0, we verified only SDK initialization, event tracking, and popups.

   If your app module contains only Java code, the release build can print `Module was compiled with an incompatible version of Kotlin` for `kotlin-stdlib-2.1.20` during `:app:lintVitalAnalyzeRelease`. The build succeeds. Ignore these messages.

4. Rebuild the Android app.

###### iOS

1. In `ios/Podfile`, set `platform :ios` to `'13.0'` or later.
2. If `ios/Podfile` contains a `pod 'OmniSegmentKit'` line, remove the line. The wrapper contains the framework, and a second copy causes duplicate symbols.
3. Run `pod install`. CocoaPods removes the `OmniSegmentKit` pod from `Podfile.lock`.
4. Rebuild the iOS app. Keep `#import <OmniSegmentKit/OmniSegmentKit-Swift.h>` in `AppDelegate`. The import does not change.

### Step 1 - Adding the wrapper

```npm
npm install @bebit-tech/omnisegment
```

### Step 2 - Android Setup

#### Initialize the SDK

In your `MainApplication.java` file, add the following import:

```java
import com.bebittechreactnativeappsdk.OmniSegmentModule;

// ...

@Override
public void onCreate() {
  super.onCreate();
  SoLoader.init(this, /* native exopackage */ false);

  // ...

  OmniSegmentModule.initialize(this, "API-KEY", "TID"); // Add this line

  // ...
}
```

##### Android Permissions

##### INTERNET

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

### Step 3 - iOS Setup

#### Initialize the SDK

In your `AppDelegate.m` file, add the following import:

```objc
#import <OmniSegmentKit/OmniSegmentKit-Swift.h>

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
  //...

  [OmniSegment initialize: @"API-KEY" withTid: @"TID"]; // Add this line

  //...
}
```
