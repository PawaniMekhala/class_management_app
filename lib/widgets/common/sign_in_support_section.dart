import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';
import '../../widgets/dialogs/app_message_dialog.dart';
import '../../screens/contact_us_screen.dart';

class SignInSupportSection extends StatelessWidget {
  final VoidCallback onDownloadUserGuide;
  final bool isDownloadingGuide;

  const SignInSupportSection({
    super.key,
    required this.onDownloadUserGuide,
    this.isDownloadingGuide = false,
  });

  Future<void> _showError(BuildContext context, String message) async {
    await AppMessageDialog.show(
      context,
      title: 'Unable to Open',
      message: message,
      type: AppMessageType.error,
    );
  }

  Future<void> _openExternalLink(BuildContext context, String url) async {
    final uri = Uri.parse(url);

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

      if (!opened && context.mounted) {
        await _showError(
          context,
          'Unable to open this link. Please try again.',
        );
      }
    } catch (error) {
      if (!context.mounted) return;

      await _showError(context, 'Unable to open this link.');
    }
  }

  Widget _buildSupportAction({
    required Widget icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 66,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(height: 7),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Download User Guide
        SizedBox(
          width: double.infinity,
          height: 46,
          child: OutlinedButton.icon(
            onPressed: isDownloadingGuide ? null : onDownloadUserGuide,
            icon: isDownloadingGuide
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_outlined, size: 19),
            label: Text(
              isDownloadingGuide ? 'Downloading...' : 'Download User Guide',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Support heading
        Text(
          'Need assistance?',
          style: theme.textTheme.titleSmall?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.authHeading,
          ),
        ),

        const SizedBox(height: 12),

        // Support actions
        Wrap(
          alignment: WrapAlignment.start,
          spacing: 2,
          runSpacing: 2,
          children: [
            _buildSupportAction(
              icon: const FaIcon(
                FontAwesomeIcons.whatsapp,
                color: Color(0xFF25D366),
                size: 24,
              ),
              label: 'WhatsApp',
              onTap: () =>
                  _openExternalLink(context, 'https://wa.me/94716690690'),
            ),
            _buildSupportAction(
              icon: const Icon(
                Icons.phone_in_talk_rounded,
                size: 24,
                color: Color(0xFF1877F2),
              ),
              label: 'Call',
              onTap: () => _openExternalLink(context, 'tel:+94716690690'),
            ),
            _buildSupportAction(
              icon: const Icon(
                Icons.sms_rounded,
                size: 24,
                color: Color(0xFF0097A7),
              ),
              label: 'SMS',
              onTap: () => _openExternalLink(context, 'sms:+94716690690'),
            ),
            _buildSupportAction(
              icon: const Icon(
                Icons.email_rounded,
                size: 24,
                color: Color(0xFFEA6A24),
              ),
              label: 'Email',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ContactUsScreen()),
                );
              },
            ),
            _buildSupportAction(
              icon: const Icon(
                Icons.language_rounded,
                size: 24,
                color: Color(0xFF7047C6),
              ),
              label: 'Web',
              onTap: () =>
                  _openExternalLink(context, 'https://www.theclass.lk'),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Contact details
        Text(
          '0716 690690  |  info@theclass.lk',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 12,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),

        const SizedBox(height: 18),

        // Copyright
        Text(
          '© The Class',
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 11,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
