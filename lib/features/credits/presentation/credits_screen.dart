import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/widgets/app_feedback.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  static final Uri _githubUri = Uri.https('github.com', '/johnnygoldsoft');

  Future<void> _openGithub(BuildContext context) async {
    try {
      final launched = await launchUrl(
        _githubUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        showAppSnackBar(
          context,
          'Impossible d\'ouvrir le lien.',
          isError: true,
        );
      }
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(
          context,
          'Impossible d\'ouvrir le lien.',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Crédits')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/icone.png',
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Note ToDo', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(
                    'Une application simple pour organiser vos notes et vos tâches.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Créée avec ❤ par JohnnyGoldSoft',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 20),
                  FilledButton.tonalIcon(
                    onPressed: () => _openGithub(context),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Voir sur GitHub'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
