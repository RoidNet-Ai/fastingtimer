import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/config.dart';
import '../core/store.dart';
import '../core/strings.dart';
import 'learn_tab.dart';
import 'log_tab.dart';
import 'settings_tab.dart';
import 'timer_tab.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store, this.initialTab = 0});
  final Store store;
  final int initialTab;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late int tab = widget.initialTab;
  DateTime? _lastBackPress;
  Timer? _tick;

  S get s => S(widget.store.locale);

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && tab == 0 && widget.store.activeStart != null) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final st = widget.store;
    final pages = [
      TimerTab(store: st, s: s, onChanged: refresh),
      LogTab(store: st, s: s, onChanged: refresh),
      LearnTab(s: s),
      SettingsTab(store: st, s: s, onChanged: refresh),
    ];
    return Directionality(
      textDirection: s.rtl ? TextDirection.rtl : TextDirection.ltr,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (tab != 0) {
            setState(() => tab = 0);
            return;
          }
          // Double-press back to exit on home (RoidNet standard, all apps).
          final now = DateTime.now();
          if (_lastBackPress == null ||
              now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
            _lastBackPress = now;
            ScaffoldMessenger.of(context)
              ..clearSnackBars()
              ..showSnackBar(
                SnackBar(
                  content: Text(s.t('press_back_again')),
                  duration: const Duration(seconds: 2),
                ),
              );
          } else {
            SystemNavigator.pop();
          }
        },
        child: Scaffold(
        appBar: AppBar(title: Text(s.t('app_name'))),
        body: SafeArea(child: pages[tab]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (v) => setState(() => tab = v),
          destinations: [
            NavigationDestination(
                icon: const Icon(Icons.timer), label: s.t('tab_timer')),
            NavigationDestination(
                icon: const Icon(Icons.water_drop), label: s.t('tab_log')),
            NavigationDestination(
                icon: const Icon(Icons.menu_book), label: s.t('tab_learn')),
            NavigationDestination(
                icon: const Icon(Icons.settings), label: s.t('tab_settings')),
          ],
        ),
      ),
        ),
      ),
    );
  }
}

/// Plan label used by the timer and settings.
String planLabel(S s, String id) => s.t('plan_$id');

String planDesc(S s, String id, int fastHours) => id == 'omad'
    ? s.t('plan_omad_desc')
    : s.f('plan_desc', {'f': fastHours, 'e': 24 - fastHours});

List<String> get planIds => [...AppValues.plans.map((p) => p.id), 'custom'];
