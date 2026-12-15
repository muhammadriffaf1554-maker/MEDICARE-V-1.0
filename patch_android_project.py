import os
import re
import shutil

def patch_all():
    # 1. Copy AndroidManifest.xml
    manifest_src = os.path.join("android_overrides", "AndroidManifest.xml")
    manifest_dst = os.path.join("android", "app", "src", "main", "AndroidManifest.xml")
    if os.path.exists(manifest_src) and os.path.exists(os.path.dirname(manifest_dst)):
        shutil.copy(manifest_src, manifest_dst)
        print("Patched AndroidManifest.xml")

    # 2. Copy mipmap launcher icons
    res_src = os.path.join("android_overrides", "res")
    res_dst = os.path.join("android", "app", "src", "main", "res")
    if os.path.exists(res_src) and os.path.exists(res_dst):
        for folder in os.listdir(res_src):
            src_icon = os.path.join(res_src, folder, "ic_launcher.png")
            dst_dir = os.path.join(res_dst, folder)
            if os.path.exists(src_icon):
                os.makedirs(dst_dir, exist_ok=True)
                shutil.copy(src_icon, os.path.join(dst_dir, "ic_launcher.png"))
        print("Copied custom MEDICARE launcher icons")

    # 3. Patch Gradle for coreLibraryDesugaring + minSdk 21
    kts_path = os.path.join("android", "app", "build.gradle.kts")
    groovy_path = os.path.join("android", "app", "build.gradle")

    if os.path.exists(kts_path):
        with open(kts_path, "r", encoding="utf-8") as f:
            txt = f.read()
        if "isCoreLibraryDesugaringEnabled" not in txt:
            txt = txt.replace(
                "compileOptions {",
                "compileOptions {\n        isCoreLibraryDesugaringEnabled = true"
            )
        txt = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 21", txt)
        if "desugar_jdk_libs" not in txt:
            txt += '\n\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
        with open(kts_path, "w", encoding="utf-8") as f:
            f.write(txt)
        print("Patched android/app/build.gradle.kts")
    elif os.path.exists(groovy_path):
        with open(groovy_path, "r", encoding="utf-8") as f:
            txt = f.read()
        if "coreLibraryDesugaringEnabled" not in txt:
            txt = txt.replace(
                "compileOptions {",
                "compileOptions {\n        coreLibraryDesugaringEnabled true"
            )
        txt = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 21", txt)
        txt = re.sub(r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 21", txt)
        if "desugar_jdk_libs" not in txt:
            txt += "\n\ndependencies {\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'\n}\n"
        with open(groovy_path, "w", encoding="utf-8") as f:
            f.write(txt)
        print("Patched android/app/build.gradle")

if __name__ == "__main__":
    patch_all()
