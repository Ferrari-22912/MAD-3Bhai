import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:three_bhai/core/config/app_config.dart';
import 'package:three_bhai/core/error/failures.dart';
import 'package:three_bhai/core/theme/app_colors.dart';
import 'package:three_bhai/core/theme/app_theme_cubit.dart';
import 'package:three_bhai/features/auth/domain/repositories/auth_repository.dart';
import 'package:three_bhai/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:three_bhai/features/legal/legal_content.dart';
import 'package:three_bhai/features/legal/presentation/pages/legal_page.dart';
import 'package:three_bhai/features/recipe/data/datasources/cached_recipe_remote_data_source.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.onSignedOut});

  final VoidCallback onSignedOut;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _working = false;

  Future<void> _clearRecipeCache() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear cached recipes?'),
        content: const Text(
          'This removes recipe results stored on this device. Your account and '
          'saved recipe history will not be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear cache'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _working = true);
    try {
      final count = await CachedRecipeRemoteDataSource.clearCache();
      if (!mounted) return;
      _showMessage('Cleared $count cached recipe ${count == 1 ? 'search' : 'searches'}.');
    } catch (_) {
      if (mounted) _showMessage('Could not clear the recipe cache. Try again.');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _deleteAccount() async {
    final confirmed = await _confirmAccountDeletion();
    if (confirmed != true || !mounted) return;

    setState(() => _working = true);
    try {
      await context.read<AuthRepository>().deleteAccount();
      await context.read<AuthCubit>().signOut();
      try {
        await CachedRecipeRemoteDataSource.clearCache();
      } catch (_) {
        // The cloud account is already deleted; cache cleanup is best-effort.
      }
      if (!mounted) return;
      widget.onSignedOut();
    } on Failure catch (failure) {
      if (mounted) _showMessage(failure.message);
    } catch (_) {
      if (mounted) {
        _showMessage('Could not delete your account. Check your connection.');
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<bool?> _confirmAccountDeletion() async {
    final confirmation = TextEditingController();
    var canDelete = false;
    try {
      return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            icon: Icon(Icons.warning_amber_rounded, color: AppColors.error),
            title: const Text('Delete your account?'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConfig.hasSupabase
                      ? 'This permanently deletes your account and associated '
                          'cloud history and chat. This cannot be undone.'
                      : 'This removes this demo profile and its saved local '
                          'history and chat. This cannot be undone.',
                ),
                const SizedBox(height: 16),
                const Text('Type DELETE to confirm.'),
                const SizedBox(height: 8),
                TextField(
                  controller: confirmation,
                  autofocus: true,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (value) => setDialogState(
                    () => canDelete = value.trim().toUpperCase() == 'DELETE',
                  ),
                  decoration: const InputDecoration(
                    hintText: 'DELETE',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: canDelete
                    ? () => Navigator.pop(dialogContext, true)
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Delete account'),
              ),
            ],
          ),
        ),
      );
    } finally {
      confirmation.dispose();
    }
  }

  Future<void> _logOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You can sign in again at any time.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<AuthCubit>().signOut();
    if (mounted) widget.onSignedOut();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openLegal(LegalDocument document) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LegalPage(document: document)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Text('Theme colour', style: textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Choose one of 12 palettes. Your choice is saved on this device.',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          BlocBuilder<AppThemeCubit, AppPalette>(
            builder: (context, selected) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: AppPalette.options.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.22,
              ),
              itemBuilder: (context, index) {
                final palette = AppPalette.options[index];
                final isSelected = palette.id == selected.id;
                return Semantics(
                  button: true,
                  selected: isSelected,
                  label: '${palette.name} theme',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: _working
                        ? null
                        : () => context.read<AppThemeCubit>().select(palette),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? palette.surface : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected ? palette.primary : AppColors.outline,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [palette.sky, palette.deep],
                              ),
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 18,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            palette.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight:
                                  isSelected ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 26),
          Text('Storage', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.cleaning_services_outlined),
              title: const Text('Clear cached recipes'),
              subtitle: const Text(
                'Remove recipe results saved on this device. History stays.',
              ),
              trailing: _working
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.chevron_right_rounded),
              onTap: _working ? null : _clearRecipeCache,
            ),
          ),
          const SizedBox(height: 18),
          Text('Account', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.logout_rounded),
                  title: const Text('Log out'),
                  subtitle: const Text('Sign out of this device.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _working ? null : _logOut,
                ),
                Divider(height: 1, color: AppColors.outline),
                ListTile(
                  leading: Icon(Icons.delete_forever_outlined,
                      color: AppColors.error),
                  title: Text(
                    'Delete account',
                    style: TextStyle(color: AppColors.error),
                  ),
                  subtitle: Text(
                    AppConfig.hasSupabase
                        ? 'Permanently remove your account and cloud data.'
                        : 'Remove this demo profile and local data.',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _working ? null : _deleteAccount,
                ),
              ],
            ),
          ),
          if (_working) ...[
            const SizedBox(height: 14),
            const LinearProgressIndicator(),
          ],
          const SizedBox(height: 18),
          Text('Legal', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.shield_outlined),
                  title: const Text('Privacy Policy'),
                  subtitle: const Text('What we collect and how to delete it.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _openLegal(LegalDocument.privacy),
                ),
                Divider(height: 1, color: AppColors.outline),
                ListTile(
                  leading: const Icon(Icons.article_outlined),
                  title: const Text('Terms & Conditions'),
                  subtitle: const Text('The rules for using Recipe Bhai.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _openLegal(LegalDocument.terms),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: Text(
              'Recipe Bhai · Three brothers. One kitchen. Zero food waste.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}
