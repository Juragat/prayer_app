import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';
import 'package:the_app/database.dart';
import 'package:the_app/theme/theme_controller.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => SettingsPageState();
}

class SettingsPageState extends State<SettingsPage> {
  ThemeMode _selected = themeController.mode.value;
  final Box<dynamic> _box = Hive.box('mybox');
  final DataBase _db = DataBase();
  late String _selectedMethod;
  bool _isSavingMethod = false;

  static const List<Map<String, String>> _methodOptions = <Map<String, String>>[
    {'id': '0', 'label': 'Shia Ithna-Ashari, Leva Institute'},
    {'id': '1', 'label': 'University of Islamic Sciences, Karachi'},
    {'id': '2', 'label': 'Islamic Society of North America'},
    {'id': '3', 'label': 'Muslim World League (Default)'},
    {'id': '4', 'label': 'Umm Al-Qura University, Makkah'},
    {'id': '5', 'label': 'Egyptian General Authority of Survey'},
    {'id': '6', 'label': 'Institute of Geophysics, University of Tehran'},
    {'id': '7', 'label': 'Gulf Region'},
    {'id': '8', 'label': 'Kuwait'},
    {'id': '9', 'label': 'Qatar'},
    {'id': '10', 'label': 'Majlis Ugama Islam Singapura, Singapore'},
    {'id': '11', 'label': 'Union des Organisations Islamiques de France (UOIF)'},
    {'id': '12', 'label': 'Diyanet Isleri Baskanligi, Turkey'},
    {'id': '13', 'label': 'Spiritual Administration of Muslims of Russia'},
    {'id': '14', 'label': 'Moonsighting Committee Worldwide'},
    {'id': '15', 'label': 'Dubai (UAE)'},
    {'id': '16', 'label': 'Jabatan Kemajuan Islam Malaysia (JAKIM)'},
    {'id': '17', 'label': 'Tunisia'},
    {'id': '18', 'label': 'Algeria'},
    {'id': '19', 'label': 'Ministry of Religious Affairs, Indonesia'},
  ];

  static const Map<ThemeMode, String> _themeLabels = <ThemeMode, String>{
    ThemeMode.system: 'System',
    ThemeMode.light: 'Light',
    ThemeMode.dark: 'Dark',
  };

  static const Map<ThemeMode, IconData> _themeIcons = <ThemeMode, IconData>{
    ThemeMode.system: Icons.brightness_auto_rounded,
    ThemeMode.light: Icons.light_mode_rounded,
    ThemeMode.dark: Icons.dark_mode_rounded,
  };

  @override
  void initState() {
    super.initState();
    final String? storedMethod = _box.get('selectedMethod')?.toString();
    if (storedMethod != null && _isValidMethod(storedMethod)) {
      _selectedMethod = storedMethod;
    } else {
      _selectedMethod = '3';
    }
  }

  void _setMode(ThemeMode mode) {
    setState(() => _selected = mode);
    themeController.setMode(mode);
  }

  bool _isValidMethod(String methodId) {
    return _methodOptions.any((Map<String, String> method) => method['id'] == methodId);
  }

  Future<void> _handleMethodChange(String methodId) async {
    if (_selectedMethod == methodId) {
      return;
    }
    final String previous = _selectedMethod;

    setState(() {
      _selectedMethod = methodId;
      _isSavingMethod = true;
    });

    try {
      await _persistMethodSelection(methodId);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _selectedMethod = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Could not update calculation method. Please try again.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (!mounted) {
        return;
      }
      setState(() => _isSavingMethod = false);
    }
  }

  Future<void> _persistMethodSelection(String methodId) async {
    await _box.put('selectedMethod', methodId);
    await _db.fetchData();
  }

  @override
  Widget build(BuildContext context) {
      final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text('Settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        scrolledUnderElevation: 0,              
        backgroundColor: colorScheme.onSecondary,
        foregroundColor: colorScheme.onSurface,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        children: <Widget>[
          _buildSectionCard(
            icon: Icons.auto_fix_high_rounded,
            title: 'Prayer Calculation',
            subtitle: 'Update the method used to compute your daily times.',
            child: _buildPrayerMethodSection(),
          ),
          const SizedBox(height: 16),
          _buildSectionCard(
            icon: Icons.palette_rounded,
            title: 'Appearance',
            subtitle: 'Choose how the app responds to your system theme.',
            child: _buildThemeSection(),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSection() {
    return Column(
      children: ThemeMode.values.map((ThemeMode mode) {
        final bool isLast = mode == ThemeMode.values.last;
        return Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
          child: _ThemeChoiceTile(
            label: _themeLabels[mode] ?? '',
            icon: _themeIcons[mode] ?? Icons.brightness_6_rounded,
            selected: _selected == mode,
            onTap: () => _setMode(mode),
          ),
        );
      }).toList(),
    );
  }

Widget _buildPrayerMethodSection() {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;

  final methodItems = _methodOptions
      .map(
        (method) => DropdownMenuItem<String>(
          value: method['id'],
          child: Text(
            method['label'] ?? '',
            overflow: TextOverflow.ellipsis,
          ),
        ),
      )
      .toList();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      DropdownButtonFormField<String>(
        isExpanded: true,
        value: _isValidMethod(_selectedMethod) ? _selectedMethod : '3',
        items: methodItems,
        onChanged: _isSavingMethod
            ? null
            : (String? value) {
                if (value == null) return;
                unawaited(_handleMethodChange(value));
              },
        decoration: InputDecoration(
          labelText: 'Calculation method',
          hintText: 'Select your preferred calculation method',
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: colorScheme.outlineVariant),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: colorScheme.outline.withOpacity(0.5)),
          ),
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.3),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
      const SizedBox(height: 12),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: _isSavingMethod
            ? Row(
                key: const ValueKey<String>('saving'),
                children: [
                  SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Updating method...',
                    style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.primary),
                  ),
                ],
              )
            : Text(
                'Prayer times refresh automatically when you change this setting.',
                key: const ValueKey<String>('helper'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
      ),
    ],
  );
}


  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final TextStyle titleStyle = theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ) ??
        TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        );

    final TextStyle? subtitleStyle = theme.textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colorScheme.onSecondary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: titleStyle),
                      if (subtitle != null) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(subtitle, style: subtitleStyle),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}

class _ThemeChoiceTile extends StatelessWidget {
  const _ThemeChoiceTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final Color backgroundColor = selected
        ? colorScheme.primary.withValues(alpha: 0.08)
        : colorScheme.onPrimaryContainer.withValues(alpha: 0.04)  ;
    final Color borderColor = selected ? colorScheme.primary : colorScheme.outlineVariant;
    final Color iconBackground = selected ? colorScheme.primary : colorScheme.secondaryContainer;
    final Color iconColor = selected ? colorScheme.onPrimary : colorScheme.onSecondaryContainer;

    return AnimatedScale(
      duration: const Duration(milliseconds: 180),
      scale: selected ? 1.02 : 1,
      curve: Curves.easeOut,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 1.2),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: colorScheme.primary.withOpacity(0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 0),
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: Row(
            children: <Widget>[
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      label,
                      style: theme.textTheme.titleMedium?.copyWith(
                            color: selected ? colorScheme.primary : colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ) ??
                          TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: selected ? colorScheme.primary : colorScheme.onSurface,
                          ),
                    ),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: selected
                    ? Icon(
                        Icons.check_circle_rounded,
                        key: const ValueKey<String>('selected'),
                        color: colorScheme.primary,
                      )
                    : Icon(
                        Icons.radio_button_unchecked,
                        key: const ValueKey<String>('unselected'),
                        color: colorScheme.outlineVariant,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
