import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../screens/shared/tukar_kata_laluan_screen.dart';

/// Accounts created or reset by an admin start with a temporary password.
/// Until the user chooses their own, this keeps asking, so the admin never needs
/// to know a user's real password. The server is the source of truth for the flag.
Future<void> ensurePasswordChanged(BuildContext context) async {
  final auth = context.read<AuthProvider>();
  await auth.refreshPenggunaFromServer();

  while (auth.pengguna?['wajib_tukar_kata_laluan'] == true) {
    if (!context.mounted) return;
    final change = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: const Text('Tukar kata laluan sementara'),
          content: const Text(
            'Anda log masuk menggunakan kata laluan sementara. '
            'Sila tukar kepada kata laluan peribadi anda.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Log keluar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Tukar sekarang'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;

    if (change != true) {
      await auth.logout();
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil('/login', (_) => false);
      }
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TukarKataLaluanScreen()),
    );
    if (!context.mounted) return;
    await auth.refreshPenggunaFromServer();
  }
}
