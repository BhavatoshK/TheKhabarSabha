#!/usr/bin/env python3
"""`flutter create` se bane android/ folder me TKS ki settings lagata hai:
applicationId, app ka naam, release signing, permissions."""
import pathlib
import re
import sys

APP_ID = "com.thekhabarsabha.app"
LABEL = "The Khabar Sabha"

root = pathlib.Path(__file__).resolve().parent.parent / "android" / "app"


def fail(msg):
    print("PATCH ERROR:", msg)
    sys.exit(1)


# ---- build.gradle(.kts) ----
kts = root / "build.gradle.kts"
groovy = root / "build.gradle"
if kts.exists():
    g = kts.read_text()
    g, n = re.subn(r'applicationId\s*=\s*"[^"]+"', f'applicationId = "{APP_ID}"', g)
    if n != 1:
        fail("applicationId not found")
    signing = '''
    signingConfigs {
        create("release") {
            val ks = System.getenv("TKS_KEYSTORE_PATH")
            if (ks != null && ks.isNotEmpty()) {
                storeFile = file(ks)
                storePassword = System.getenv("TKS_STORE_PASSWORD")
                keyAlias = System.getenv("TKS_KEY_ALIAS")
                keyPassword = System.getenv("TKS_KEY_PASSWORD")
            }
        }
    }

    buildTypes {'''
    g, n = re.subn(r"\n\s*buildTypes\s*\{", signing, g, count=1)
    if n != 1:
        fail("buildTypes not found")
    # flutter_local_notifications ke liye Java desugaring
    if "isCoreLibraryDesugaringEnabled" not in g:
        g, n = re.subn(r"compileOptions\s*\{", "compileOptions {\n        isCoreLibraryDesugaringEnabled = true", g, count=1)
        if n != 1:
            fail("compileOptions not found")
    if "desugar_jdk_libs" not in g:
        g += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
    if 'signingConfigs.getByName("debug")' not in g:
        fail("release signingConfig line not found")
    g = g.replace(
        'signingConfigs.getByName("debug")',
        'if (System.getenv("TKS_KEYSTORE_PATH").isNullOrEmpty()) signingConfigs.getByName("debug") else signingConfigs.getByName("release")',
    )
    kts.write_text(g)
elif groovy.exists():
    g = groovy.read_text()
    g = re.sub(r'applicationId\s*=?\s*"[^"]+"', f'applicationId "{APP_ID}"', g)
    signing = '''
    signingConfigs {
        release {
            if (System.getenv("TKS_KEYSTORE_PATH")) {
                storeFile file(System.getenv("TKS_KEYSTORE_PATH"))
                storePassword System.getenv("TKS_STORE_PASSWORD")
                keyAlias System.getenv("TKS_KEY_ALIAS")
                keyPassword System.getenv("TKS_KEY_PASSWORD")
            }
        }
    }

    buildTypes {'''
    g = re.sub(r"\n\s*buildTypes\s*\{", signing, g, count=1)
    g = g.replace("signingConfig signingConfigs.debug", "signingConfig signingConfigs.release")
    groovy.write_text(g)
else:
    fail("no app build.gradle found")

# ---- AndroidManifest.xml ----
mf = root / "src" / "main" / "AndroidManifest.xml"
m = mf.read_text()
m = re.sub(r'android:label="[^"]*"', f'android:label="{LABEL}"', m, count=1)
perms = '''
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
'''
m = re.sub(r"(<manifest[^>]*>)", r"\1" + perms, m, count=1)
queries = '''
        <intent>
            <action android:name="android.intent.action.TTS_SERVICE" />
        </intent>
        <intent>
            <action android:name="android.intent.action.VIEW" />
            <data android:scheme="https" />
        </intent>
        <intent>
            <action android:name="android.intent.action.SENDTO" />
            <data android:scheme="mailto" />
        </intent>
'''
if "<queries>" in m:
    m = m.replace("<queries>", "<queries>" + queries, 1)
else:
    m = m.replace("</manifest>", "    <queries>" + queries + "    </queries>\n</manifest>")
mf.write_text(m)
print("Android patched OK ->", APP_ID)
