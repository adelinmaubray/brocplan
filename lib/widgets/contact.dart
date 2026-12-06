import 'dart:io';

import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mailto/mailto.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../constants/colors.dart';
import '../l10n/intl.dart';
import '../utils/snackbar_utils.dart';

/// Map apps offered in the "directions" picker. Keep in sync with the
/// Android `<queries>` in AndroidManifest.xml and the iOS
/// `LSApplicationQueriesSchemes` in Info.plist.
const _supportedMapApps = <MapApp>[
  MapApp.apple,
  MapApp.google,
  MapApp.waze,
  MapApp.here,
  MapApp.tomtomgo,
  MapApp.osmand,
  MapApp.osmandplus,
  MapApp.mapswithme,
  MapApp.citymapper,
];

class ContactWidget extends StatelessWidget {
  const ContactWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final snackBarUtils = SnackBarUtils(context);

    mailTo() async {
      HapticFeedback.lightImpact();
      final mailto = Mailto(
        to: ['brocante@maubray.be'],
        subject: AppLocalizations.of(context)?.contact_email_subject,
      );
      final mailCreationIssueMessage = AppLocalizations.of(
        context,
      )!.contact_email_issue;
      if (!await launchUrlString(mailto.toString())) {
        snackBarUtils.openSnackBar(mailCreationIssueMessage);
      }
    }

    phoneTo() async {
      HapticFeedback.lightImpact();
      Uri phoneNumber = Uri.parse('tel:+32 494 47 66 55');
      final phoneDialerIssueMessage = AppLocalizations.of(
        context,
      )!.contact_phone_issue;
      if (!await launchUrl(phoneNumber)) {
        snackBarUtils.openSnackBar(phoneDialerIssueMessage);
      }
    }

    mapTo() async {
      HapticFeedback.lightImpact();
      // Directions (not marker): Waze and Citymapper only support navigation
      // to coordinates, so a marker request would hide them from the list.
      final directions = MapLauncher.directions(
        LocationCoords(50.551497, 3.502374, title: "Maubray"),
      );

      showModalBottomSheet(
        context: context,
        builder: (context) {
          return FutureBuilder(
            future: directions.getSupportedMaps(_supportedMapApps),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text("No maps available"));
              }

              final availableMaps = snapshot.data!.where((app) => app.isInstalled);

              return SafeArea(
                child: SingleChildScrollView(
                  child: Wrap(
                    children: [
                      for (var map in availableMaps)
                        ListTile(
                          onTap: () => map.show(),
                          title: Text(map.name),
                          leading: Image.memory(
                            map.iconBytes,
                            height: 30,
                            width: 30,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    }

    webTo() async {
      HapticFeedback.lightImpact();
      final webIssueMessage = AppLocalizations.of(context)?.contact_web_issue;
      if (!await launchUrl(
        Uri.https('brocante.maubray.be', '/contact.html'),
        mode: LaunchMode.externalApplication,
      )) {
        snackBarUtils.openSnackBar(webIssueMessage);
      }
    }

    instagramFallback() async {
      final instagramIssue = AppLocalizations.of(
        context,
      )!.contact_instagram_issue;
      if (!await launchUrl(
        Uri.https('www.instagram.com', '/brocantedumarais'),
        mode: LaunchMode.externalApplication,
      )) {
        snackBarUtils.openSnackBar(instagramIssue);
      }
    }

    launchInstagram() async {
      HapticFeedback.lightImpact();
      try {
        Uri nativeUrl = Uri.parse('instagram://user?username=brocantedumarais');

        // iOS
        if (Platform.isIOS) {
          // Check if Instagram app can be opened
          if (await canLaunchUrl(nativeUrl)) {
            await launchUrl(nativeUrl);
          } else {
            instagramFallback();
          }

          // Android
        } else {
          await launchUrl(nativeUrl);
        }
      } catch (e) {
        // Fallback for Android or if something else wrong happened
        instagramFallback();
      }
    }

    facebookFallback() async {
      final facebookIssue = AppLocalizations.of(
        context,
      )!.contact_facebook_issue;
      if (!await launchUrl(
        Uri.https('www.facebook.com', '/brocantedumarais'),
        mode: LaunchMode.externalApplication,
      )) {
        snackBarUtils.openSnackBar(facebookIssue);
      }
    }

    launchFacebook() async {
      HapticFeedback.lightImpact();
      try {
        // iOS
        if (Platform.isIOS) {
          Uri iOSNativeUri = Uri.parse('fb://profile/1773378096230772');

          // Check if Facebook app can be opened
          if (await canLaunchUrl(iOSNativeUri)) {
            await launchUrl(iOSNativeUri);

            //  Otherwise, open the browser
          } else {
            facebookFallback();
          }

          // Android
        } else {
          const androidNativeUri = 'fb://page/1773378096230772';
          await launchUrl(Uri.parse(androidNativeUri));
        }
      } catch (e) {
        // Fallback for Android or if something else wrong happened
        facebookFallback();
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          color: BrocplanColor.light,
          child: Center(
            child: GridView.count(
              primary: false,
              shrinkWrap: true,
              crossAxisCount: 2,
              childAspectRatio: 1 / 1,
              children: [
                getIconButton(constraints, Icons.email_outlined, mailTo),
                getIconButton(constraints, Icons.phone_in_talk, phoneTo),
                getIconButton(constraints, Icons.pin_drop_outlined, mapTo),
                getIconButton(constraints, Icons.web, webTo),
                getIconButton(
                  constraints,
                  FontAwesomeIcons.instagram.data,
                  launchInstagram,
                ),
                getIconButton(
                  constraints,
                  FontAwesomeIcons.facebookF.data,
                  launchFacebook,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget getIconButton(
    BoxConstraints constraints,
    IconData icon,
    VoidCallback onPressedAction,
  ) {
    return Container(
      padding: EdgeInsets.all(constraints.maxWidth / 20),
      child: OutlinedButton(
        onPressed: onPressedAction,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(width: 8, color: BrocplanColor.primaryDark),
          foregroundColor: BrocplanColor.primaryDark,
        ),
        child: Icon(icon, size: constraints.biggest.width / 3.8),
      ),
    );
  }
}
