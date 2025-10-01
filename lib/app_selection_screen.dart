import 'package:flutter/material.dart';
import 'package:installed_apps/app_info.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSelectionScreen extends StatefulWidget {
  const AppSelectionScreen({super.key});

  @override
  State<AppSelectionScreen> createState() {
    return _AppSelectionScreenState();
  }
}

class _AppSelectionScreenState extends State<AppSelectionScreen> {
  List<AppInfo> _installedApps = [];
  Set<String> _selectedAppPackages = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllApps();
    _loadSelectedApps();
  }

  Future<void> _loadAllApps() async {
    try {
      final List<AppInfo> apps = await InstalledApps.getInstalledApps(
        true,
        true,
      );
      if (!mounted) {
        return;
      }

      apps.sort((a, b) => a.name.compareTo(b.name));

      setState(() {
        _installedApps = apps;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading apps $e')));
    }
  }

  Future<void> _loadSelectedApps() async {
    final prefs = await SharedPreferences.getInstance();
    final selectedApps = prefs.getStringList('selected_apps') ?? [];

    if (!mounted) {
      return;
    }

    setState(() {
      _selectedAppPackages = selectedApps.toSet();
    });
  }

  Future<void> _saveSelectedApps() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList('selected_apps', _selectedAppPackages.toList());
  }

  void _toggleApp(String packageName) {
    setState(() {
      if (_selectedAppPackages.contains(packageName)) {
        _selectedAppPackages.remove(packageName);
      } else {
        _selectedAppPackages.add(packageName);
      }
    });

    _saveSelectedApps();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text('One Sec - Select Apps'),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _installedApps.length,
              itemBuilder: (ctx, index) {
                final app = _installedApps[index];
                final isSelected = _selectedAppPackages.contains(
                  app.packageName,
                );
                return ListTile(
                  leading: app.icon == null
                      ? Icon(Icons.apps)
                      : Image.memory(app.icon!, width: 40, height: 40),
                  title: Text(app.name),
                  trailing: Checkbox(
                    value: isSelected,
                    onChanged: (bool? value) {
                      _toggleApp(app.packageName);
                    },
                  ),
                  onTap: () {
                    _toggleApp(app.packageName);
                  },
                );
              },
            ),
    );
  }
}
