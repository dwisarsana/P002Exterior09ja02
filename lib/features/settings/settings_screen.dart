import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:exterior_ai/src/constant.dart';
import 'package:exterior_ai/widgets/warm_glass_container.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  PremiumGateStatus? _status;
  bool _isDevMode = false;
  int _totalGenerations = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final status = await PremiumGate.currentStatus();
    final devMode = await isDeveloperModeEnabled();
    final totalGen = await getTotalGenerationCount();
    if (mounted) {
      setState(() {
        _status = status;
        _isDevMode = devMode;
        _totalGenerations = totalGen;
      });
    }
  }

  Future<void> _handleUpgrade() async {
    await manageOrUpgrade(context);
    _loadData();
  }

  Future<void> _handleRestore() async {
    await restorePurchases();
    _loadData();
  }

  Future<void> _handleClearData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text('This will delete all your history and tokens. Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await clearAllData();
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All data cleared successfully')),
        );
      }
    }
  }

  Future<void> _toggleDevMode(bool value) async {
    await setDeveloperMode(value);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    if (_status == null) {
      return const Scaffold(
        body: Center(child: CupertinoActivityIndicator()),
      );
    }

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: theme.textTheme.displayMedium?.copyWith(fontSize: 24),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionHeader('Account'),
          WarmGlassContainer(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Status', style: theme.textTheme.bodyLarge),
                    Text(
                      _status!.isPremium ? 'Premium' : 'Free User',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: _status!.isPremium ? theme.colorScheme.tertiary : theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Gap(8),
                if (_status!.isPremium) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Daily Usages', style: theme.textTheme.bodyLarge),
                      Text('${_status!.dailyCount} / ${_status!.dailyLimit}', style: theme.textTheme.bodyLarge),
                    ],
                  ),
                  const Gap(8),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Generations', style: theme.textTheme.bodyLarge),
                    Text('$_totalGenerations', style: theme.textTheme.bodyLarge),
                  ],
                ),
                const Gap(8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Tokens Available', style: theme.textTheme.bodyLarge),
                    Text('${_status!.tokenBalance}',
                        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
                const Gap(16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _handleUpgrade,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: theme.colorScheme.onPrimary,
                    ),
                    child: const Text('Upgrade to Premium', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn().slideY(),
          const Gap(32),

          _buildSectionHeader('Preferences'),
          WarmGlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.restore),
                  title: const Text('Restore Purchases'),
                  onTap: _handleRestore,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                  title: Text('Clear All Data', style: TextStyle(color: theme.colorScheme.error)),
                  onTap: _handleClearData,
                ),
              ],
            ),
          ).animate().fadeIn(delay: 100.ms).slideY(),
          const Gap(32),

          _buildSectionHeader('About'),
          WarmGlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.open_in_new, size: 16),
                  onTap: () => launchUrl(Uri.parse(kPrivacyPolicyUrl)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Terms of Use'),
                  trailing: const Icon(Icons.open_in_new, size: 16),
                  onTap: () => launchUrl(Uri.parse(kTermsOfUseUrl)),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms).slideY(),

          if (kDebugMode) ...[
            const Gap(32),
            _buildSectionHeader('Developer Settings (Debug Only)'),
            WarmGlassContainer(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SwitchListTile(
                title: const Text('Developer / Debug Mode'),
                subtitle: const Text('Bypass generation limits'),
                value: _isDevMode,
                onChanged: _toggleDevMode,
                activeColor: Colors.purpleAccent,
              ),
            ).animate().fadeIn(delay: 300.ms).slideY(),
          ],

          const Gap(40),
          Center(
            child: Text(
              'Exterior AI',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
