import 'package:brocplan/brocplan_app.dart';
import 'package:brocplan/models/category.dart';
import 'package:brocplan/utils/http_utils.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'constants/colors.dart';
import 'l10n/intl.dart';

void main() {
  runApp(const Brocplan());
}

class Brocplan extends StatefulWidget {
  const Brocplan({super.key});

  @override
  State<Brocplan> createState() => _BrocplanState();
}

class _BrocplanState extends State<Brocplan> {
  // Startup only reads local data (cache, then bundled asset) so the first
  // frame never waits for the backend. BrocplanApp refreshes from the server
  // once it is displayed.
  late Future<List<Category>> _categories;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _categories = HttpUtils.getCachedCategories();
  }

  void _retry() {
    setState(() {
      _categories = HttpUtils.getCachedCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Brocplan',
      // not AppLocalizations.localizationsDelegates: the generated list still
      // uses the deprecated flutter_localizations Material delegates
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: BrocplanColor.primary,
        primaryColorDark: BrocplanColor.secondary,
        primaryColorLight: BrocplanColor.light,
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: BrocplanColor.secondary,
          selectionColor: BrocplanColor.selectedColor,
          selectionHandleColor: BrocplanColor.secondary,
        ),
        appBarTheme: const AppBarTheme(scrolledUnderElevation: 0),
        dividerTheme: const DividerThemeData(color: Colors.transparent),
        fontFamily: 'BalooChettan2',
      ),
      home: FutureBuilder<List<Category>>(
        future: _categories,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _StartupError(onRetry: _retry);
          }
          final categories = snapshot.data;
          if (categories == null) {
            return Container(
              color: BrocplanColor.light,
              child: const Center(
                child: CircularProgressIndicator(color: BrocplanColor.primary),
              ),
            );
          }
          return BrocplanApp(allCategories: categories);
        },
      ),
    );
  }
}

class _StartupError extends StatelessWidget {
  final VoidCallback onRetry;

  const _StartupError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return Container(
      color: BrocplanColor.light,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                localization?.startup_error ?? 'Startup error',
                textAlign: TextAlign.center,
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: BrocplanColor.primary,
              ),
              onPressed: onRetry,
              child: Text(localization?.startup_error_retry ?? 'Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
