import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sindes_despacho/riverpod/database/db_provider.dart';

/// Opens the database status dialog.
///
/// The barrier is not dismissible while the database is loading; when an
/// error occurs, the dialog's content shows a "Cerrar" button that closes it,
/// making it dismissible. The caller (HomeState) closes the dialog as soon as
/// the data arrives.
Future<void> showDatabaseStatusDialog(BuildContext context) {
  return showFDialog(
    context: context,
    barrierDismissible: false,
    builder: (context, style, anim) => FDialog(
      animation: anim,
      builder: (context, style) => const DatabaseStatusDialogContent(),
    ),
  );
}

/// The content of the database status dialog.
///
/// It watches [databaseProvider], so the same open dialog can transition from
/// the loading UI to the error UI without being closed and reopened.
class DatabaseStatusDialogContent extends ConsumerWidget {
  const DatabaseStatusDialogContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hiveDB = ref.watch(databaseProvider);
    final style = context.theme.dialogStyle;

    return Padding(
      padding: EdgeInsets.all(24),
      child: hiveDB.when(
        loading: () => Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const FCircularProgress(),
            Text(
              'Cargando la base de datos...',
              style: style.bodyTextStyle,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        error: (error, _) => Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: 8,
              children: [
                Icon(
                  FLucideIcons.circleAlert,
                  color: context.theme.colors.error,
                  size: 20,
                ),
                Expanded(
                  child: Text(
                    'Error al cargar la base de datos',
                    style: style.titleTextStyle,
                  ),
                ),
              ],
            ),
            Text(error.toString(), style: style.bodyTextStyle),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 8,
              children: [
                FButton(
                  variant: FButtonVariant.outline,
                  onPress: () => ref.invalidate(databaseProvider),
                  child: const Text('Reintentar'),
                ),
                FButton(
                  onPress: () => Navigator.of(context).pop(),
                  child: const Text('Cerrar'),
                ),
              ],
            ),
          ],
        ),
        // The dialog is closed as soon as the data arrives, so this is only a
        // fallback in case the dialog is still visible.
        data: (_) => Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              FLucideIcons.circleCheck,
              color: context.theme.colors.primary,
              size: 20,
            ),
            Text('Base de datos lista', style: style.bodyTextStyle),
          ],
        ),
      ),
    );
  }
}

/// Keeps the database status dialog in sync with [databaseProvider] for the
/// entire app, regardless of which screen is on top.
///
/// Mount it once, as high as possible inside the home route (below the
/// Navigator), and leave it mounted while the user navigates. Because
/// [databaseProvider] is a global FutureProvider, its result is cached:
/// revisiting screens does NOT re-show the dialog; it only appears when the
/// provider is actually (re)loading or has failed.
class DbStatusDialogObserver extends ConsumerStatefulWidget {
  const DbStatusDialogObserver({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DbStatusDialogObserver> createState() =>
      _DbStatusDialogObserverState();
}

class _DbStatusDialogObserverState
    extends ConsumerState<DbStatusDialogObserver> {
  /// Whether the database status dialog is currently on the navigator.
  bool _dbDialogOpen = false;

  @override
  void initState() {
    super.initState();

    // React to every state change of databaseProvider — including the current
    // one (fireImmediately), which is the initial loading state — to keep the
    // status dialog in sync. The subscription is closed automatically when
    // this widget is disposed.
    ref.listenManual(
      databaseProvider,
      (_, next) => _syncDatabaseDialog(next),
      fireImmediately: true,
    );
  }

  /// Shows the status dialog while [databaseProvider] is loading, closes it
  /// when the data arrives, and lets it switch to a dismissible error UI when
  /// it fails.
  void _syncDatabaseDialog(AsyncValue<String> hiveDB) {
    // Routes must never be pushed or popped while a frame is building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      hiveDB.when(
        loading: _showDatabaseDialog,
        data: (_) => _hideDatabaseDialog(),
        // The dialog is already open from the loading state; its content
        // rebuilds itself and shows the error together with a "Cerrar"
        // button, which makes it dismissible.
        error: (_, _) => _showDatabaseDialog(),
      );
    });
  }

  Future<void> _showDatabaseDialog() async {
    if (_dbDialogOpen) return;
    _dbDialogOpen = true;
    try {
      await showDatabaseStatusDialog(context);
    } finally {
      // Runs when the route is popped, either because the data arrived or
      // because the user dismissed the error dialog.
      _dbDialogOpen = false;
    }
  }

  void _hideDatabaseDialog() {
    if (!_dbDialogOpen) return;
    _dbDialogOpen = false;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
