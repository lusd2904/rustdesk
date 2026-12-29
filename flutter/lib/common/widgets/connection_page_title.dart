import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

import 'package:flutter_hbb/desktop/theme/modern_theme.dart';

import '../../common.dart';

Widget getConnectionPageTitle(BuildContext context, bool isWeb) {
  final isModernDesktop = isDesktop && !isWeb;
  final modern = ModernThemeExtension.of(context);
  return Row(
    children: [
      Expanded(
          child: Row(
        children: [
          Flexible(
            child: AutoSizeText(
              translate('Control Remote Desktop'),
              maxLines: 1,
              style: isModernDesktop
                  ? TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      height: 1.15,
                      color: modern.textPrimary,
                    )
                  : Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.merge(TextStyle(height: 1)),
            ),
          ),
          const SizedBox(width: 6),
          Tooltip(
            waitDuration: Duration(milliseconds: 300),
            message: translate(isWeb ? "web_id_input_tip" : "id_input_tip"),
            child: Icon(
              isModernDesktop
                  ? Icons.help_outline_rounded
                  : Icons.help_outline_outlined,
              size: 16,
              color: isModernDesktop
                  ? modern.textTertiary
                  : Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.color
                      ?.withOpacity(0.5),
            ),
          ),
        ],
      )),
    ],
  );
}
