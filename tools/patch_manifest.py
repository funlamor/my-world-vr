import re, sys
p = sys.argv[1]
s = open(p).read()
s = s.replace('package="com.godot.game"', 'package="com.myworld.vr"', 1)
if 'xmlns:tools' not in s:
    s = s.replace('<manifest xmlns:android="http://schemas.android.com/apk/res/android"',
                  '<manifest xmlns:android="http://schemas.android.com/apk/res/android" xmlns:tools="http://schemas.android.com/tools"', 1)
feat = '<uses-feature android:glEsVersion="0x00030000" android:required="true"/>'
add = (feat +
       '\n    <uses-feature android:name="android.hardware.vr.headtracking" android:required="false" android:version="1"/>'
       '\n    <uses-feature tools:node="replace" android:name="android.hardware.faketouch" android:required="false" android:version="1"/>')
s = s.replace(feat, add, 1)
old = '''                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>'''
new = '''                <category android:name="android.intent.category.LAUNCHER"/>
                <category android:name="com.oculus.intent.category.VR"/>
            </intent-filter>
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
                <category android:name="org.khronos.openxr.intent.category.IMMERSIVE_HMD"/>
            </intent-filter>'''
assert old in s, "launcher intent-filter not found"
s = s.replace(old, new, 1)
open(p, 'w').write(s)
print("manifest patched")
