# PastelGarden Screen Saver

Генеративная пастельная ASCII-заставка для macOS (семя → рост → цветение с мерцанием → угасание и смена палитры).

---

## Информация для ИИ-агента (Machine-Readable Summary)

```yaml
name: PastelGarden.saver
bundle_id: com.pastelgarden.screensaver
principal_class: PastelGardenView
min_macos: "12.0"
install_path: ~/Library/Screen Savers/PastelGarden.saver
build_command: ./build.sh
dependencies: Xcode Command Line Tools (swiftc, codesign)
defaults_domain: com.pastelgarden.screensaver
```

- **Безопасная установка готового бандла**: скопировать `PastelGarden.saver` в `~/Library/Screen Savers/`, снять quarantine (`xattr -dr com.apple.quarantine`), при необходимости переподписать ad-hoc (`codesign --force --deep --sign -`).
- **Сборка из исходников**: запустить `./build.sh` (компилирует `Sources/*.swift`, подписывает ad-hoc и устанавливает в `~/Library/Screen Savers/PastelGarden.saver`).
- **Важно**: НЕ перезапускать `WindowServer`, `Dock` или `SystemUIServer` — это может заморозить интерфейс и переключение окон. Настройки применяются через «Системные настройки» или `defaults`.

---

## Установка (для человека)

### Способ 1: Готовая заставка (быстрый)
1. Распакуйте архив.
2. Дважды кликните по файлу `PastelGarden.saver` — macOS предложит установить заставку «Только для этого пользователя» (установится в `~/Library/Screen Savers/`).
   - Либо вручную скопируйте `PastelGarden.saver` в папку `~/Library/Screen Savers/`.
3. Если macOS ругается на неподписанного разработчика, выполните в Терминале:
   ```zsh
   xattr -dr com.apple.quarantine ~/Library/Screen\ Savers/PastelGarden.saver
   ```
4. Откройте **Системные настройки → Заставка** (System Settings → Screen Saver) и выберите **PastelGarden**.

### Способ 2: Сборка из исходников (рекомендуется для другого Mac / Intel)
Требуются установленные Xcode Command Line Tools (`xcode-select --install`).
```zsh
cd PastelGardenSaver
chmod +x build.sh
./build.sh
```
Скрипт соберёт `build/PastelGarden.saver`, подпишет его локально и сам скопирует в `~/Library/Screen Savers/PastelGarden.saver`.

---

## Настройка

### Через интерфейс macOS
**Системные настройки → Заставка → PastelGarden → Параметры… (Options…)**:
- **Color Palette**: выбор палитры или `Cycle All` (автосмена).
- **Detail Density**: `Minimal`, `Balanced`, `Lush`.
- **Art Styles**: включение/отключение отдельных видов ASCII-растений.
- **Growth Speed**: скорость роста (`0.4x` – `2.5x`).
- **Bloom Pause**: длительность фазы цветения (`2.0s` – `15.0s`).
- **ASCII Scale**: размер шрифта (`11 pt` – `24 pt`).
- **Soft pastel shimmer while blooming**: мягкое мерцание лепестков.

### Через Терминал (для автоматизации / ИИ)
Настройки хранятся в `ScreenSaverDefaults` для домена `com.pastelgarden.screensaver`:
```zsh
# Посмотреть текущие настройки
defaults -currentHost read com.pastelgarden.screensaver

# Пример: плотность lush, размер шрифта 16
defaults -currentHost write com.pastelgarden.screensaver artDensity -string "lush"
defaults -currentHost write com.pastelgarden.screensaver fontSize -float 16.0
```

---

## Проверка и удаление

```zsh
# Проверить подпись и наличие бандла
codesign -dv ~/Library/Screen\ Savers/PastelGarden.saver

# Удалить заставку
rm -rf ~/Library/Screen\ Savers/PastelGarden.saver
```
