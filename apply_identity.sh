#!/usr/bin/env bash
# Run in the ROOT of your fork (where settings.gradle is).
# Changes only the Android identity: applicationId, provider authorities, app name.
# Java package names stay as upstream (safe; no JNI/code changes).
set -euo pipefail
NEW_ID="${1:-com.paolsbit.preyrg556}"
NEW_NAME="${2:-Prey RG556 Edition}"
OLD_ID="com.karin.idTech4Amm"

[ -f settings.gradle ] || { echo "Run from the project root"; exit 1; }

# 1) applicationId
sed -i "s/applicationId \"$OLD_ID\"/applicationId \"$NEW_ID\"/" idTech4Amm/build.gradle

# 2) Content provider authorities (must be unique per installed app)
sed -i "s/android:authorities=\"$OLD_ID\./android:authorities=\"$NEW_ID./" idTech4Amm/src/main/AndroidManifest.xml

# 3) Constant used by the launcher for paths/intents
sed -i "s/CONST_PACKAGE_NAME = \"$OLD_ID\"/CONST_PACKAGE_NAME = \"$NEW_ID\"/" Q3E/src/main/java/com/n0n3m4/q3e/Q3EGlobals.java

# 4) Display name
sed -i "s#<string name=\"app_name\" translatable=\"false\">.*</string>#<string name=\"app_name\" translatable=\"false\">$NEW_NAME</string>#" idTech4Amm/src/main/res/values/strings.xml

echo "--- result ---"
grep -n "applicationId" idTech4Amm/build.gradle
grep -n "android:authorities" idTech4Amm/src/main/AndroidManifest.xml
grep -n "CONST_PACKAGE_NAME" Q3E/src/main/java/com/n0n3m4/q3e/Q3EGlobals.java
grep -n "app_name" idTech4Amm/src/main/res/values/strings.xml



# 5) Layouts use a namespace tied to the old package; switch to res-auto
grep -rl "apk/res/$OLD_ID" idTech4Amm/src Q3E/src 2>/dev/null | xargs -r sed -i "s#apk/res/$OLD_ID#apk/res-auto#g"
echo "layouts still using old namespace: $(grep -rl "apk/res/$OLD_ID" idTech4Amm/src Q3E/src 2>/dev/null | wc -l)"
