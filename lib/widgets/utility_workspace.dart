import 'package:flutter/material.dart';

import '../converters.dart';
import '../features/crypto/crypto_utility_panel.dart';
import '../features/data/json_toml_panel.dart';
import '../features/data/json_yaml_panel.dart';
import '../features/math/percent_change_panel.dart';
import '../features/qr/qr_utility_panel.dart';
import '../features/text/text_utility_panel.dart';
import '../features/text/url_parameter_panel.dart';
import '../features/time/time_utility_panel.dart';
import '../models/utility.dart';
import '../theme/app_theme.dart';

class UtilityWorkspace extends StatelessWidget {
  const UtilityWorkspace({super.key, required this.utility});

  final Utility utility;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080E2433),
            blurRadius: 22,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.greenPale,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(utility.icon, color: AppColors.green, size: 19),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        utility.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        utility.description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Divider(height: 1, color: AppColors.line),
            const SizedBox(height: 22),
            switch (utility) {
              Utility.percentChange => const PercentChangePanel(),
              Utility.qrCode => const QrUtilityPanel(),
              Utility.base64 => const TextUtilityPanel(
                kind: TextUtilityKind.base64,
              ),
              Utility.url => const TextUtilityPanel(kind: TextUtilityKind.url),
              Utility.urlParams => const UrlParameterPanel(),
              Utility.jsonYaml => const JsonYamlPanel(),
              Utility.jsonToml => const JsonTomlPanel(),
              Utility.time => const TimeUtilityPanel(),
              Utility.aes => const CryptoUtilityPanel(
                kind: CryptoUtilityKind.aes,
              ),
              Utility.hashes => const CryptoUtilityPanel(
                kind: CryptoUtilityKind.hashes,
              ),
              Utility.hmac => const CryptoUtilityPanel(
                kind: CryptoUtilityKind.hmac,
              ),
            },
          ],
        ),
      ),
    );
  }
}
