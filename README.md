# caelestia-shell-ru

Русская локализация (`ru.po`) для [caelestia-shell](https://github.com/caelestia-dots/shell) (версия **2.6.0**, 829 переведённых строк интерфейса).

> **Примечание:** Английский язык никуда не удаляется — он встроен в исходный код `caelestia-shell` как базовый язык. Вы всегда можете переключиться обратно на английский в настройках (`Nexus → Language & region`) или в `~/.config/caelestia/shell.json`.

## Быстрая установка (Arch Linux)

Требуются зависимости для сборки (`cmake`, `ninja`, `gettext`, `fish`, `qt6-shadertools`, а также уже установленный `caelestia-shell` 2.6.0).

```bash
git clone https://github.com/SomeoneStoleMyFood/caelestia-shell-ru.git
cd caelestia-shell-ru
chmod +x install.sh
./install.sh
```

После установки перезапустите оболочку:

```bash
pkill -x quickshell; caelestia shell -d
```

И убедитесь, что в `~/.config/caelestia/shell.json` задан русский язык (или пустая строка для автоопределения по `LANG=ru_RU.UTF-8`):

```json
{
  "general": {
    "language": "ru"
  }
}
```

## Ручная установка

1. Скачайте и распакуйте исходники `caelestia-shell` v2.6.0:
   ```bash
   curl -L -o caelestia-shell-v2.6.0.tar.gz https://github.com/caelestia-dots/shell/releases/download/v2.6.0/caelestia-shell-v2.6.0.tar.gz
   tar -xzf caelestia-shell-v2.6.0.tar.gz
   cd caelestia-shell-v2.6.0
   ```
2. Скопируйте `ru.po` в `plugin/src/Caelestia/I18n/trs/ru.po`.
3. Добавьте `trs/ru.po` в `set(po_files ...)` в файле `plugin/src/Caelestia/I18n/CMakeLists.txt`:
   ```cmake
   set(po_files
       trs/ru.po
   )
   ```
4. Соберите модуль `caelestia-i18n`:
   ```bash
   cmake -B build -G Ninja \
       -DCMAKE_BUILD_TYPE=RelWithDebInfo \
       -DCMAKE_INSTALL_PREFIX=/ \
       -DVERSION=2.6.0 \
       -DGIT_REVISION="$(cat REVISION)"
   cmake --build build --target caelestia-i18n caelestia-i18nplugin
   ```
5. Установите собранные библиотеки:
   ```bash
   sudo install -m 755 build/plugin/src/Caelestia/I18n/libcaelestia-i18n.so /usr/lib/qt6/qml/Caelestia/lib/libcaelestia-i18n.so
   sudo install -m 755 build/qml/Caelestia/I18n/libcaelestia-i18nplugin.so /usr/lib/qt6/qml/Caelestia/I18n/libcaelestia-i18nplugin.so
   ```

## Переключение языка

- **Русский:** `"language": "ru"` (или `""` при системной локали `ru_RU.UTF-8`)
- **Английский:** `"language": "en"` в `~/.config/caelestia/shell.json`
