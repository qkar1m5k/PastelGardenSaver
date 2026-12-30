# PastelGarden Screen Saver

Генеративная пастельная ASCII-заставка для macOS (семя → рост → цветение с мерцанием → угасание и смена палитры), включая **новогоднее обновление v1.1.0** с 15 праздничными артами и падающим снегом.

---

## Быстрая установка (macOS 12+, Apple Silicon & Intel)

### Способ 1: В одну команду в Терминале (самый простой)
Скачивает последний универсальный релиз, снимает quarantine и устанавливает заставку в `~/Library/Screen Savers/`:
```zsh
curl -fsSL https://raw.githubusercontent.com/qkar1m5k/PastelGardenSaver/main/install.sh | zsh
```

### Способ 2: Из GitHub Releases
1. Скачайте `PastelGarden-macOS-Universal.zip` со страницы [Releases](https://github.com/qkar1m5k/PastelGardenSaver/releases/latest).
2. Распакуйте архив и скопируйте `PastelGarden.saver` в `~/Library/Screen Savers/` (или запустите `Install PastelGarden.command`).
3. Если macOS предупреждает о неподписанном разработчике, выполните в Терминале:
   ```zsh
   xattr -dr com.apple.quarantine ~/Library/Screen\ Savers/PastelGarden.saver
   codesign --force --deep --sign - ~/Library/Screen\ Savers/PastelGarden.saver
   ```
4. Откройте **Системные настройки → Заставка** (`System Settings → Screen Saver`) и выберите **PastelGarden**.

### Способ 3: Сборка из исходников
Требуются Xcode Command Line Tools (`xcode-select --install`):
```zsh
git clone https://github.com/qkar1m5k/PastelGardenSaver.git
cd PastelGardenSaver
./build.sh              # нативная сборка под текущий Mac
./build.sh --universal  # универсальная сборка arm64 + x86_64
./build.sh --release    # сборка + архив build/PastelGarden-macOS-Universal.zip
```

---

## Новогоднее обновление (v1.1.0)

В настройках заставки (**Параметры… / Options…**) доступны:
- **New Year Mode — Enable 15 holiday artworks**: отдельный переключатель, включающий коллекцию из **15 новогодних ASCII-артов**:
  1. Festive Pine Tree (новогодняя ёлка с гирляндой и звездой)
  2. Spiral Garland Tree (спиральная ёлка-гирлянда)
  3. Crystal Snowflake (кристаллическая снежинка)
  4. Frost Lace Snowflake (кружевная морозная снежинка)
  5. Snowflake Cluster (созвездие снежинок)
  6. Winter Snowman (снеговик в шарфе и цилиндре)
  7. Midnight Clock (часы в полночь 12:00)
  8. Midnight Fireworks (новогодний салют)
  9. Champagne Flutes (бокалы шампанского с пузырьками)
  10. Wrapped Gift Box (подарочная коробка с бантом)
  11. Holiday Wreath (новогодний венок с ягодами)
  12. Hanging Ornaments (ёлочные шары на ветке)
  13. Winter Snow Globe (снежный шар с ёлкой)
  14. Snowy Winter Cabin (заснеженный домик с дымком)
  15. New Year Candle (новогодняя свеча на хвое)
- **Add falling snowflakes onto artworks**: отдельный переключатель, который добавляет мягко падающие снежинки поверх **любых** артов (как новогодних, так и классических).
- **Новые зимние палитры**: `Winter Frost` и `Evergreen & Champagne` (в дополнение к 4 классическим палитрам и режиму `Cycle All Palettes`).

---

## Все настройки

### Через интерфейс macOS
**Системные настройки → Заставка → PastelGarden → Параметры… (Options…)**:
- **New Year Mode**: переключение между 15 новогодними артами и 14 классическими ботаническими/космическими артами.
- **Falling Snowflakes**: добавление анимированного снегопада поверх артов.
- **Color Palette**: выбор палитры или `Cycle All Palettes`.
- **Detail Density**: `Minimal`, `Balanced`, `Lush`.
- **Art Styles**: выбор отдельных артов во вкладках `New Year (15)` и `Classic (14)`.
- **Growth Speed**: скорость роста (`0.4x` – `2.5x`).
- **Bloom Pause**: длительность фазы цветения (`2.0s` – `15.0s`).
- **ASCII Scale**: размер шрифта (`11 pt` – `24 pt`).
- **Soft pastel shimmer while blooming**: мягкое мерцание.

### Через Терминал
Настройки хранятся в `ScreenSaverDefaults` для домена `com.pastelgarden.screensaver`:
```zsh
# Посмотреть текущие настройки
defaults -currentHost read com.pastelgarden.screensaver

# Включить/выключить новогодний режим и снежинки поверх артов
defaults -currentHost write com.pastelgarden.screensaver newYearMode -bool true
defaults -currentHost write com.pastelgarden.screensaver snowflakesEnabled -bool true
```

---

## Информация для ИИ-агента (Machine-Readable Summary)

```yaml
name: PastelGarden.saver
bundle_id: com.pastelgarden.screensaver
principal_class: PastelGardenView
min_macos: "12.0"
architectures: [arm64, x86_64]
install_path: ~/Library/Screen Savers/PastelGarden.saver
build_command: ./build.sh --universal
release_command: ./build.sh --release
defaults_domain: com.pastelgarden.screensaver
```

- **Важно**: НЕ перезапускать `WindowServer`, `Dock` или `SystemUIServer` — это может заморозить интерфейс macOS.

---

## Проверка и удаление

```zsh
# Проверить архитектуры и подпись
lipo -info ~/Library/Screen\ Savers/PastelGarden.saver/Contents/MacOS/PastelGarden
codesign -dv ~/Library/Screen\ Savers/PastelGarden.saver

# Удалить заставку
rm -rf ~/Library/Screen\ Savers/PastelGarden.saver
```
