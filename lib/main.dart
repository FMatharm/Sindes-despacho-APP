import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:sindes_despacho/screens/home/home.dart';
import 'package:sindes_despacho/utils/dialogs/db_status_dialog.dart';
import 'package:sindes_despacho/theme/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox("database");
  runApp(const ProviderScope(child: Application()));
}

class Application extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('es', 'EC'),
      supportedLocales: FLocalizations.supportedLocales,
      localizationsDelegates: const [...FLocalizations.localizationsDelegates],
      // Force the light theme; the app does not use a dark theme.
      themeMode: ThemeMode.light,
      theme: lightTheme.toApproximateMaterialTheme(),
      builder: (context, child) => FTheme(
        data: lightTheme,
        child: FToaster(
          child: FTooltipGroup(
            // App-wide default text: body.xs instead of Forui's body.sm.
            child: DefaultTextStyle(
              style: lightTheme.typography.body.xs.copyWith(
                color: lightTheme.colors.foreground,
              ),
              child: child!,
            ),
          ),
        ),
      ),
      // You can also replace FScaffold with Material Scaffold.
      // childPad is disabled so the login card sits flush against the bottom.
      home: FScaffold(
        childPad: false,
        footer: Container(
          padding: EdgeInsetsGeometry.all(10),
          color: Colors.white,
          child: Row(
            mainAxisAlignment: .spaceAround,
            children: [
              MouseRegion(
                cursor: WidgetStateMouseCursor.clickable,
                child: FButton.icon(
                  onPress: () {},
                  variant: .ghost,
                  size: .xs,
                  child: Column(
                    mainAxisSize: .min,
                    spacing: 4,
                    children: [
                      Icon(FLucideIcons.layoutList),
                      Text('Listado', style: context.theme.typography.body.xs3),
                    ],
                  ),
                ),
              ),
              MouseRegion(
                cursor: WidgetStateMouseCursor.clickable,
                child: FButton.icon(
                  onPress: () {},
                  variant: .ghost,
                  size: .xs,
                  child: Column(
                    mainAxisSize: .min,
                    spacing: 4,
                    children: [
                      Icon(FLucideIcons.mic),
                      Text(
                        'Micrófono',
                        style: context.theme.typography.body.xs3,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        child: const DbStatusDialogObserver(child: Home()),
      ),
    );
  }
}
