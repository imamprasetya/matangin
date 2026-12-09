import 'package:flutter/material.dart';
import '../models/detection_result.dart';
import '../services/history_service.dart';
import '../theme.dart';
import 'detect_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({super.key, this.initialIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final HistoryService _historyService = HistoryService();
  late int _currentIndex;
  List<DetectionResult> _historyList = [];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _loadInitialHistory();
  }

  Future<void> _loadInitialHistory() async {
    final items = await _historyService.loadHistory();
    if (!mounted) return;
    setState(() {
      _historyList = items;
    });
  }

  Future<void> _addHistory(DetectionResult item) async {
    final updated = await _historyService.addDetection(item);
    if (!mounted) return;
    setState(() {
      _historyList = updated;
      _currentIndex = 2; // Pindah ke tab Riwayat setelah disimpan
    });
  }

  Future<void> _deleteHistory(String id) async {
    final updated = await _historyService.deleteById(id);
    if (!mounted) return;
    setState(() {
      _historyList = updated;
    });
  }

  Future<void> _clearAllHistory() async {
    await _historyService.clearAll();
    if (!mounted) return;
    setState(() {
      _historyList = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onStartDetect: () => setState(() => _currentIndex = 1),
        onClearHistory: _clearAllHistory,
      ),
      DetectScreen(
        onBackToHome: () => setState(() => _currentIndex = 0),
        onSaveResult: _addHistory,
      ),
      HistoryScreen(
        historyList: _historyList,
        onDeleteItem: _deleteHistory,
        onDetectAgain: () => setState(() => _currentIndex = 1),
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.borderLight)),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 68,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  label: 'Beranda',
                  isSelected: _currentIndex == 0,
                  onTap: () => setState(() => _currentIndex = 0),
                ),
                GestureDetector(
                  onTap: () => setState(() => _currentIndex = 1),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryDark,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.center_focus_weak_rounded,
                          color: AppColors.accentOrange,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Deteksi',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: _currentIndex == 1
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: _currentIndex == 1
                              ? AppColors.primaryDark
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                _NavItem(
                  icon: Icons.history_rounded,
                  activeIcon: Icons.history_rounded,
                  label: 'Riwayat',
                  isSelected: _currentIndex == 2,
                  onTap: () => setState(() => _currentIndex = 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? AppColors.primaryDark : AppColors.textMuted,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.primaryDark : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
