import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mailto/mailto.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../constants/colors.dart';
import '../utils/snackbar_utils.dart';

class ContactWidget extends StatelessWidget {
  late SnackBarUtils snackBarUtils;

  ContactWidget({super.key});

  @override
  Widget build(BuildContext context) {
    snackBarUtils = SnackBarUtils(context);

    return LayoutBuilder(builder: (context, constraints) {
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
              getIconButton(
                constraints,
                Icons.pin_drop_outlined,
                () => mapTo(context),
              ),
              getIconButton(constraints, Icons.web, webTo),
              getIconButton(
                constraints,
                FontAwesomeIcons.instagram,
                launchInstagram,
              ),
              getIconButton(
                constraints,
                FontAwesomeIcons.facebookF,
                launchFacebook,
              ),
            ],
          ),
        ),
      );
    });
  }

  static getIconButton(
      BoxConstraints constraints,
      IconData icon,
      VoidCallback onPressedAction,
      ) {
    return Container(
      padding: EdgeInsets.all(constraints.maxWidth / 20),
      child: OutlinedButton(
        onPressed: onPressedAction,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(
            width: 8,
            color: BrocplanColor.primaryDark,
          ),
          foregroundColor: BrocplanColor.primaryDark,
        ),
        child: Icon(
          icon,
          size: constraints.biggest.width / 3.8,
        ),
      ),
    );
  }

  mailTo() async {
    HapticFeedback.vibrate();
    final mailto = Mailto(
      to: ['brocante@maubray.be'],
      subject: translate('contact.email.subject'),
    );
    if (!await launchUrlString(mailto.toString())) {
      snackBarUtils.openSimpleSnackBar(translate('contact.email.issue'));
    }
  }

  phoneTo() async {
    HapticFeedback.vibrate();
    if (!await launchUrlString('tel:+32 494 47 66 55')) {
      snackBarUtils.openSimpleSnackBar(translate('contact.phone.issue'));
    }
  }

  mapTo(BuildContext context) async {
    HapticFeedback.vibrate();
    final coords = Coords(50.551497, 3.502374);
    const title = "Maubray";
    const zoom = 15;
    final availableMaps = await MapLauncher.installedMaps;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Wrap(
              children: [
                for (var map in availableMaps)
                  ListTile(
                    onTap: () => map.showMarker(
                      coords: coords,
                      title: title,
                      zoom: zoom,
                    ),
                    title: Text(map.mapName),
                    leading: SvgPicture.asset(
                      map.icon,
                      height: 30,
                      width: 30,
                    ),
                  )
              ],
            ),
          ),
        );
      },
    );
  }

  webTo() async {
    HapticFeedback.vibrate();
    if (!await launchUrl(Uri.https('brocante.maubray.be', '/contact.html'),
        mode: LaunchMode.externalApplication)) {
      snackBarUtils.openSimpleSnackBar(translate('contact.web.issue'));
    }
  }

  launchInstagram() async {
    HapticFeedback.vibrate();
    try {
      const nativeUrl = "instagram://user?username=brocantedumarais";
      await launchUrlString(
        nativeUrl,
        mode: LaunchMode.externalNonBrowserApplication,
      );
    } catch (e) {
      if (await launchUrl(
        Uri.https('www.instagram.com', '/brocantedumarais'),
        mode: LaunchMode.externalApplication,
      )) {
        snackBarUtils.openSimpleSnackBar(translate('contact.instagram.issue'));
      }
    }
  }

  launchFacebook() async {
    HapticFeedback.vibrate();
    try {
      if (Platform.isIOS) {
        const nativeUrl = "fb://profile/1773378096230772";

        if (await canLaunchUrl(Uri.parse(nativeUrl))) {
          await launchUrl(Uri.parse(nativeUrl));
        } else {
          facebookFallback();
        }

      } else {
        const nativeUrl = "fb://page/1773378096230772";
        await launchUrl(Uri.parse(nativeUrl));
      }

    } catch (e) {
      facebookFallback();
    }
  }

  facebookFallback() async{
    if (!await launchUrl(
      Uri.https('www.facebook.com', '/brocantedumarais'),
      mode: LaunchMode.externalApplication,
    )) {
      snackBarUtils.openSimpleSnackBar(translate('contact.facebook.issue'));
    }
  }
}
