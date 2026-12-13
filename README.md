# IconFlex (iOS 16 Rootless / Dopamine)

Твик для SpringBoard, заставляющий иконки на рабочем столе ритмично подпрыгивать и наклоняться («флексить»).
Совместим с iPhone 8 Plus на iOS 16.7.16 (Dopamine, rootless, arm64).

## Как получить готовый .deb файл за 2 минуты без Mac и ПК (через GitHub Actions)

1. Создай бесплатный репозиторий на GitHub (можно приватный).
2. Загрузи в него все файлы из этого архива (включая скрытую папку `.github/workflows/build.yml`).
3. Перейди во вкладку **Actions** в репозитории и запусти workflow **Build Rootless Deb** (если он не запустился автоматически).
4. Через 1–2 минуты внизу страницы сборки в разделе **Artifacts** скачай `IconFlex-rootless-deb` — внутри будет готовый скомпилированный и подписанный `com.gleb.iconflex_0.0.1_iphoneos-arm64.deb`.
5. Открой `.deb` на iPhone через **Поделиться -> Sileo** и сделай Respring.

## Локальная сборка (если есть Mac / Linux с Theos)

```bash
make package FINALPACKAGE=1
```
Готовый пакет появится в папке `packages/`.
