# My World VR (Meta Quest 3S)

Простая VR-сцена на Godot 4.7 / OpenXR: площадка-настил, трава, деревья, небо, две руки перед глазами и ходьба стиком.

![preview](screenshots/preview.png)

## Скачать и установить на Quest 3S

Готовый APK: см. раздел **Releases** (файл `MyWorldVR.apk`, ~27 МБ, ARM64, debug-подпись).

1. Meta Horizon на телефоне → Устройства → Quest 3S → включить **режим разработчика**.
2. Шлем по USB → в шлеме подтвердить «Разрешить отладку».
3. `adb install -r MyWorldVR.apk` (или перетащить APK в Meta Quest Developer Hub).
4. В шлеме: Библиотека → **Неизвестные источники** → **My World VR**.

Управление: левый стик — ходьба относительно взгляда, правый стик — поворот рывками по 30°.

Подробная инструкция: [README_QUEST.md](README_QUEST.md).

## Сборка из исходников

Нужен Godot 4.7.2, Android SDK (build-tools 35), JDK 17+ и export-шаблоны Android.

```
godot --headless --path . --export-debug "Quest 3S (APK)" build/MyWorldVR.apk
```

Godot 4.7 при экспорте без Gradle-сборки не вписывает в манифест VR-категории,
поэтому после экспорта манифест патчится (см. `tools/patch_manifest.py` в истории проекта):
добавляются `com.oculus.intent.category.VR`, `org.khronos.openxr.intent.category.IMMERSIVE_HMD`
и `uses-feature android.hardware.vr.headtracking`.

## Что дальше

Телепорт-луч, hand tracking вместо упрощённых мешей рук, деревня вокруг площадки, звук шагов.
