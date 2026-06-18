# Быстрый старт

```bash
unzip FocusDock.zip
open FocusDock/FocusDock.xcodeproj
```

В Xcode нажми `Cmd + R`.

Если Xcode попросит Team для подписи:

1. Открой target `FocusDock`.
2. Перейди в `Signing & Capabilities`.
3. Выбери свой Apple ID / Personal Team.
4. Запусти снова.

Первый запуск создаст локальный файл состояния:

```text
~/Library/Application Support/FocusDock/state.json
```

Чтобы сбросить приложение полностью, удали эту папку:

```bash
rm -rf ~/Library/Application\ Support/FocusDock
```
