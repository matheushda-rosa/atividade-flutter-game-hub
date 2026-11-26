import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../theme/app_theme.dart';
import '../utils/url_opener.dart';

class SourceLink extends StatelessWidget {
  const SourceLink({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: InkWell(
        onTap: () => UrlOpener.open(ApiConfig.sourceSite),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: compact ? 6 : 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.public_rounded, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Text(
                'Dados fornecidos por ',
                style: TextStyle(color: AppColors.textMuted, fontSize: compact ? 11 : 12),
              ),
              Text(
                ApiConfig.sourceLabel,
                style: TextStyle(
                  color: AppColors.accent,
                  fontSize: compact ? 11 : 12,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
