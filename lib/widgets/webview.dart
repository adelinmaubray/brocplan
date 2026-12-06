import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../constants/colors.dart';
import '../l10n/intl.dart';
import '../utils/snackbar_utils.dart';

class WebviewWidget extends StatefulWidget {
  const WebviewWidget({super.key});

  @override
  State<StatefulWidget> createState() => WebviewState();
}

class WebviewState extends State<WebviewWidget> {
  var loadingPercentage = 0;
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() {
              loadingPercentage = 0;
            });
          },
          onProgress: (progress) {
            setState(() {
              loadingPercentage = progress;
            });
          },
          onPageFinished: (url) {
            setState(() {
              loadingPercentage = 100;
            });
          },
          onWebResourceError: (error) {
            // sub-resources (images, scripts) failing is not worth a message
            if (error.isForMainFrame == false || !mounted) return;
            setState(() {
              loadingPercentage = 100;
            });
            SnackBarUtils(context).openSnackBar(
              AppLocalizations.of(context)?.contact_web_issue,
            );
          },
        ),
      )
      ..loadRequest(Uri.parse('https://brocante.maubray.be/'))
      ..setJavaScriptMode(JavaScriptMode.unrestricted);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.goBack();
      },
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.of(context).viewPadding.top),
        child: Stack(
          children: [
            WebViewWidget(controller: controller),
            if (loadingPercentage < 100)
              LinearProgressIndicator(
                value: loadingPercentage / 100.0,
                color: BrocplanColor.secondary,
                backgroundColor: BrocplanColor.primary,
              ),
          ],
        ),
      ),
    );
  }

}
