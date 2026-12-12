import 'package:flutter/material.dart';

import '../data/repositories/cloud_repository.dart';
import 'liquid_glass/liquid_glass_dialog.dart';

void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// Inicia sesión con Google; true si queda dentro.
Future<bool> signInWithFeedback(
  BuildContext context,
  CloudRepository cloud,
) async {
  try {
    if (!await cloud.signIn()) return false;
  } catch (error) {
    debugPrint('Fallo al entrar: $error');
    if (context.mounted) {
      showMessage(context, 'No se pudo iniciar sesión. Inténtalo de nuevo.');
    }
    return false;
  }
  if (!cloud.synced && context.mounted) {
    showMessage(
      context,
      'Entraste, pero el progreso aún no se ha guardado en la nube.',
    );
  }
  return true;
}

/// "Iniciar sesión" o, ya dentro, el nombre con las opciones de la cuenta.
class AccountButton extends StatelessWidget {
  const AccountButton(this.cloud, {super.key});

  final CloudRepository cloud;

  Future<void> _account(BuildContext context) async {
    final action = await showDialog<String>(
      context: context,
      builder: (context) => ListenableBuilder(
        listenable: cloud,
        builder: (context, _) => LiquidGlassDialog(
          icon: const Icon(Icons.account_circle_rounded, size: 48),
          title: Text(cloud.user?.displayName ?? 'Tu cuenta'),
          content: Text(
            '${cloud.user?.email ?? ''}\n\n'
            '${cloud.synced ? 'Progreso guardado en la nube.' : 'Progreso pendiente de guardar en la nube.'}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, 'delete'),
              child: const Text('Borrar cuenta'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, 'out'),
              child: const Text('Cerrar sesión'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Listo'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (action == 'out') await _signOut(context);
    if (action == 'delete' && context.mounted) await _delete(context);
  }

  Future<void> _signOut(BuildContext context) async {
    final ok = await cloud.signOut();
    if (!ok && context.mounted) {
      showMessage(
        context,
        'No se pudo guardar tu progreso en la nube, así que la sesión sigue '
        'abierta. Revisa tu conexión.',
      );
    }
  }

  Future<void> _delete(BuildContext context) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => LiquidGlassDialog(
        title: const Text('¿Borrar tu cuenta?'),
        content: const Text(
          'Se borrarán tu cuenta, tu progreso, tus monedas y tus resultados en '
          'las salas. No se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (sure != true || !context.mounted) return;
    try {
      if (await cloud.deleteAccount() && context.mounted) {
        showMessage(context, 'Cuenta borrada.');
      }
    } catch (error) {
      debugPrint('Fallo al borrar la cuenta: $error');
      if (context.mounted) {
        showMessage(
          context,
          'No se pudo borrar la cuenta. Revisa tu conexión e inténtalo de nuevo.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: cloud,
    builder: (context, _) {
      final user = cloud.user;
      return TextButton.icon(
        icon: Icon(
          user == null ? Icons.login_rounded : Icons.account_circle_rounded,
        ),
        label: Text(
          user == null
              ? 'Iniciar sesión'
              : (user.displayName ?? 'Tu cuenta').split(' ').first,
        ),
        onPressed: () => user == null
            ? signInWithFeedback(context, cloud)
            : _account(context),
      );
    },
  );
}
