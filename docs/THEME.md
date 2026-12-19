# IOS ADV — Light/Dark тема

## Что сделано

- Добавлена собственная семантическая палитра `AppTheme.Color` в
  `Navigation/Theme/AppTheme.swift`. Все цвета создаются через
  `UIColor.createColor(lightMode:darkMode:)` — фабрику из слайда №10
  презентации «Light/Dark тема».
- Добавлен `ThemeManager` (`Navigation/Theme/ThemeManager.swift`):
  настраивает общие элементы через `UIAppearance` / `UINavigationBarAppearance` /
  `UITabBarAppearance` (навигация, tab bar, таблицы, ячейки, `UISwitch`,
  `UIBarButtonItem`, tint текстовых полей) и предоставляет `Themeable` +
  `refreshTheme(in:)` для обновления `CALayer`-цветов
  (`borderColor`, `shadowColor`), которые не умеют автоматически разрешать
  динамический `UIColor` при смене темы.
- `ThemeManager.shared.applyAppearance()` вызывается в `AppDelegate`
  до создания окна, `applyTheme(to:)` — в `SceneDelegate`.
- В `Info.plist` не задан принудительный `UIUserInterfaceStyle`, поэтому
  приложение следует системной теме и поддерживает обе темы.

## Палитра

| Токен | Light | Dark | Назначение |
|---|---|---|---|
| `background` | `#F1F4F8` | `#0E131A` | Основной фон экранов |
| `groupedBackground` | `#E8EDF3` | `#0A0F15` | Группированные списки |
| `surface` | `#FFFFFF` | `#19212C` | Карточки, ячейки, шапка профиля |
| `elevatedSurface` | `#FFFFFF` | `#222C39` | Приподнятые поля |
| `fieldBackground` | `#F8FAFC` | `#121922` | Поля ввода (логин, статус, пароль) |
| `mutedSurface` | `#E7ECF2` | `#2A3543` | Неактивные элементы и заглушки |
| `textPrimary` | `#1B2430` | `#F2F5F9` | Основной текст |
| `textSecondary` | `#5B6779` | `#A9B4C3` | Вторичный текст |
| `placeholder` | `#748093` | `#7F8B9C` | Placeholder полей |
| `separator` / `border` | `#DCE3EB` / `#CBD4E0` | `#2C3746` / `#3A4758` | Разделители и рамки |
| `primary` | `#2185D0` | `#6CB6FF` | Бренд, ссылки, tint, selection |
| `primaryButton` | `#1B6FBD` | `#2769B3` | Основные кнопки (белый текст) |
| `secondaryButton` | `#E5EDF6` | `#273341` | Вторичные кнопки |
| `positive` / `positiveButton` | `#157A37` / `#1E8548` | `#54D77A` / `#1F7E4D` | Успех |
| `warning` / `warningButton` | `#C96A06` / `#B65A00` | `#FFB454` / `#A65316` | Предупреждение / запись |
| `negative` / `negativeButton` | `#C62828` / `#C42F2F` | `#FF7070` / `#B53434` | Ошибка / удаление / стоп |
| `info`, `accent`, `accentButton` | `#168A9E`, `#5D4FD1`, `#5A4BC2` | `#4DD4E8`, `#B6A8FF`, `#5547B8` | Дополнительные смысловые акценты |
| `barBackground`, `barSeparator` | `#FFFFFF`, `#DCE3EB` | `#111820`, `#283240` | Навигация и tab bar |

Семантика вдохновлена каталогом Semantic UI (primary/secondary/positive/
negative/warning/info + нейтральные поверхности), значения подобраны заново
для светлой и тёмной темы iOS с сохранением читаемого контраста текста.

## Экраны

Задача 1 (основные экраны):
- `LogInViewController`: фон, карточка полей, рамка `CALayer`, разделитель,
  placeholder, текст, tint, основные/вторичные кнопки, activity indicator;
  `traitCollectionDidChange` перекрашивает `CGColor`.
- `PhotosViewController` + `PhotosCollectionViewCell`: фон коллекции и
  контроллера, адаптация под обе темы.
- `ProfileViewController` + `ProfileHeaderView`, `PostTableViewCell`,
  `PhotosTableViewCell`: фон таблицы и ячеек, разделители, текст, поля
  статуса, рамка аватара, тень кнопки, placeholder, полноэкранный просмотр
  аватара (overlay, close button). Цвета `CALayer` обновляются в
  `traitCollectionDidChange` / `layoutSubviews`.

Задача 2* (остальные места приложения):
- `FeedViewController`, `PostViewController`, `InfoViewController`,
  `CoreData/PostsListViewController`;
- `Documents/DocumentsViewController` (ячейки, пустое состояние, миниатюры);
- `Quotes/UI/*` — случайная цитата, список, категории, ячейка;
- `Security/PasswordViewController`, `Settings/SettingsViewController`;
- `Media/*` — медиа-хаб, аудиоплеер, аудиорекордер, YouTube-экран.

В `AppCoordinator` добавлена вкладка «Профиль», ведущая в существующий
`ProfileCoordinator` (Login → Profile → Photos), чтобы основные экраны
задания были доступны в запущенном приложении. Остальные вкладки и данные
сохранены без изменений.

## Ручная проверка

1. Открыть `Navigation.xcodeproj`, схему `Navigation`, любой iPhone Simulator.
2. Запустить приложение в Light Appearance, затем переключить
   Simulator → Features → Toggle Appearance (или Settings → Developer →
   Dark Appearance) и вернуться в приложение без перезапуска.
3. Проверить вкладки «Загрузить», «Цитаты», «Категории», «Лента», «Профиль»:
   фон, карточки, текст, разделители, кнопки и поля должны читаться в обеих темах.
4. На вкладке «Профиль» открыть экран входа: поля и кнопки адаптируются;
   после входа открыть профиль и галерею фото; проверить шапку профиля,
   карточку фото, посты и полноэкранный просмотр аватара.
5. В тёмной теме проверить, что рамки и тени `CALayer` (карточка входа,
   аватар, поле статуса, кнопка установки статуса) не остались светлыми.

## Проверка сборки

```bash
xcodebuild -project Navigation.xcodeproj -scheme Navigation -configuration Debug \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath /tmp/NavigationDerivedData CODE_SIGNING_ALLOWED=NO build

xcodebuild -project Navigation.xcodeproj -scheme Navigation -configuration Debug \
  -sdk iphoneos -destination 'generic/platform=iOS' \
  -derivedDataPath /tmp/NavigationDerivedData CODE_SIGNING_ALLOWED=NO build
```
