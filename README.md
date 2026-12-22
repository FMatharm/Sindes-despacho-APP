# SINDES Despacho

Internal Flutter application for **SINDES ECUADOR** used by employees working in the field to list the equipment, machines and tools they use on each job.

When an inspector goes out to a client site, they open the app, select their name and record every piece of equipment dispatched for the job, grouped by inspection technique: magnetic particle (**MT**), ultrasound (**UT**), liquid penetrant (**PT**), visual inspection (**VT**) and **OTRA** (other). This keeps a clear record of which equipment, together with its serial number and quantity, was taken to each location.

The app's UI is in Spanish (`es_EC`).

## Features

- **Inspector selection**: an autocomplete field to pick the inspector in charge of the job from the company's list.
- **Registration date**: the date of the record is filled in automatically (format `yyyy-MM-dd`).
- **Equipment lists by technique**: one section per technique (MT, UT, PT, VT and OTRA), each with its own table.
- **Editable tables**: every row holds the **EQUIPO** (equipment), **SERIE** (serial number) and **CANTIDAD** (quantity). Rows are added with the **Agregar fila** button at the bottom of each table, and cells are edited in place.
- **Equipment suggestions**: in the MT section, the equipment column offers a dropdown with the yugos/bobinas, equipos and UV lamps registered in the company database, plus common accessories (aplicador de partículas, gaussímetro, pie gage).
- **Always-available database**: the equipment catalog is loaded from a company Google Sheet when there is a connection, and falls back to a copy bundled with the app when offline.
- **Database status dialog**: shows a loading indicator while the database is being loaded and offers a **Reintentar** (retry) button if it fails.

## Tech stack

- [Flutter](https://flutter.dev/) (Dart SDK `^3.14.2`)
- [Forui](https://forui.dev/) & `material_ui`: UI components, theme, dialogs and navigation bar
- [Riverpod](https://riverpod.dev/): state management for the database loading
- [Hive CE](https://pub.dev/packages/hive_ce_flutter): local storage of the database on the device
- [Syncfusion Flutter DataGrid](https://pub.dev/packages/syncfusion_flutter_datagrid): editable equipment tables
- [Dio](https://pub.dev/packages/dio) & [csv](https://pub.dev/packages/csv): downloading and parsing the database CSV
- [intl](https://pub.dev/packages/intl): localizations and date formatting

## Project structure

```
lib/
├── main.dart                          # App entry point: Hive init, theme, navigation bar
├── cards/
│   └── despacho_card.dart             # Card for one technique section (MT/UT/PT/VT/OTRA)
├── data_grids/
│   ├── equipo.dart                    # Equipo model: name, serial number, quantity
│   ├── equipo_data_source.dart        # Row data source for the equipment grid
│   └── equipo_table.dart              # Editable grid with the "Agregar fila" footer
├── riverpod/
│   ├── database/
│   │   └── db_provider.dart                 # Loads the database (Google Sheets -> Hive, CSV fallback)
│   └── grid_tables/
│       └── equipo_data_source_provider.dart # Provides each desk's equipment grid data source
├── screens/home/
│   └── home.dart                      # Main screen: inspector, date and equipment sections
├── theme/                             # Colors, typography, icons and light theme
└── utils/
    ├── database/                      # CSV parsing and Hive storage helpers
    └── dialogs/db_status_dialog.dart  # Loading / error dialog for the database

assets/
├── database/database.csv              # Bundled snapshot of the database (offline fallback)
├── imgs/logo.png                      # Company logo
└── fonts/                             # Geist Mono and Instrument Sans fonts
```

## Getting started

### Requirements

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.14.2`)

### Install and run

```bash
flutter pub get
flutter run
```

To run on a specific device, list the available ones with `flutter devices` and then use `flutter run -d <device-id>`.

### Build

```bash
flutter build apk      # Android
flutter build appbundle # Android (App Bundle, for the Play Store)
flutter build ios      # iOS
```

## How the database works

1. On startup, `databaseProvider` (`lib/riverpod/database/db_provider.dart`) downloads the latest database as CSV from the company Google Sheet.
2. The CSV is parsed with `parseDatabaseCSV` and the relevant columns (inspectores, equipos, yugos/bobinas, lamparas de luz negra, etc.) are stored in a local Hive box named `database` by `storeDatabase`.
3. If the download fails (for example, no connection in the field), the app loads the snapshot bundled in `assets/database/database.csv` the first time, or keeps using the data already saved on the device.
4. The status dialog follows this process: it shows *Cargando la base de datos...* while loading, closes when the data is ready and shows *Error al cargar la base de datos* with a **Reintentar** button if something goes wrong.

Because the data is kept in Hive, the app can be opened in the field without an internet connection.

## Flutter resources

If this is your first Flutter project, these resources may help:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)
- [Flutter online documentation](https://docs.flutter.dev/): tutorials, samples, guidance on mobile development, and a full API reference
