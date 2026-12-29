import 'package:flutter/material.dart';
import '../../domain/models/cube_algorithm.dart';
import '../../domain/repositories/algorithm_repository.dart';
import '../widgets/algorithm_card_widget.dart';
import '../../core/theme/app_theme.dart';
import '../../core/i18n/translations.dart';

/// Algorithm Library & CFOP Learning Hub Screen
/// Allows browsing algorithms across Beginner, Intermediate, and Advanced tiers with rich 3D visualization.
class AlgorithmLibraryScreen extends StatefulWidget {
  const AlgorithmLibraryScreen({Key? key}) : super(key: key);

  @override
  State<AlgorithmLibraryScreen> createState() => _AlgorithmLibraryScreenState();
}

class _AlgorithmLibraryScreenState extends State<AlgorithmLibraryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = "";
  String _selectedCategory = "ALL";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _selectedCategory = "ALL");
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<CubeAlgorithm> _getFilteredAlgorithms(AlgorithmLevel level) {
    var list = AlgorithmRepository.getByLevel(level);
    if (_selectedCategory != "ALL") {
      list = list.where((a) => a.category == _selectedCategory).toList();
    }
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      list = list.where((a) =>
        (a.name.toLowerCase().contains(q) || tr(a.name).contains(q)) ||
        a.moveSequenceString.toLowerCase().contains(q) ||
        (a.category.toLowerCase().contains(q) || tr(a.category).contains(q)) ||
        (a.description.toLowerCase().contains(q) || tr(a.description).contains(q))
      ).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        toolbarHeight: 68,
        elevation: 2,
        title: Text(tr("Algorithm Hub & CFOP"), style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: context.accent,
          indicatorWeight: 3,
          labelColor: context.ink,
          unselectedLabelColor: context.ink54,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5),
          tabs: [
            Tab(text: tr("BEGINNER")),
            Tab(text: tr("INTERMEDIATE")),
            Tab(text: tr("ADVANCED")),
            Tab(text: tr("ROADMAP")),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search input (visible for algorithm list tabs)
            if (_tabController.index < 3)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                child: TextField(
                  style: TextStyle(color: context.ink, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: tr("Search algorithm name or notation (e.g. Sune, R U R')..."),
                    hintStyle: TextStyle(color: context.ink38, fontSize: 12.5),
                    prefixIcon: Icon(Icons.search, color: context.ink54, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: context.ink54, size: 18),
                            onPressed: () => setState(() => _searchQuery = ""),
                          )
                        : null,
                    filled: true,
                    fillColor: context.surface,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: context.ink12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: context.accent),
                    ),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
              ),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildLevelTab(AlgorithmLevel.beginner),
                  _buildLevelTab(AlgorithmLevel.intermediate),
                  _buildLevelTab(AlgorithmLevel.advanced),
                  _buildRoadmapTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelTab(AlgorithmLevel level) {
    final categories = ["ALL", ...AlgorithmRepository.getCategoriesForLevel(level)];
    final algs = _getFilteredAlgorithms(level);

    return Column(
      children: [
        // Category Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Row(
            children: categories.map((cat) {
              final isSelected = _selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(tr(cat), style: TextStyle(
                    color: isSelected ? context.onAccent : context.ink70,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  )),
                  selected: isSelected,
                  selectedColor: context.accent,
                  backgroundColor: context.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: isSelected ? context.accent : context.ink12),
                  ),
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedCategory = cat);
                  },
                ),
              );
            }).toList(),
          ),
        ),

        // Algorithms List
        Expanded(
          child: algs.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_off_rounded, color: context.ink24, size: 48),
                      const SizedBox(height: 10),
                      Text(
                        tr("No algorithms found for '{query}'", {'query': _searchQuery}),
                        style: TextStyle(color: context.ink54, fontSize: 13),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 20),
                  itemCount: algs.length,
                  itemBuilder: (_, idx) => AlgorithmCardWidget(algorithm: algs[idx]),
                ),
        ),
      ],
    );
  }

  Widget _buildRoadmapTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr("Rubik's Cube Learning Roadmap"),
            style: TextStyle(color: context.ink, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            tr("Master cubing step-by-step from zero experience to lightning-fast speedcubing."),
            style: TextStyle(color: context.ink70, fontSize: 13),
          ),
          const SizedBox(height: 16),
          _buildStageCard(
            stageNum: "1",
            title: tr("Beginner: Layer-by-Layer (LBL)"),
            targetTime: tr("Avg: 1:30 - 3:00 min"),
            color: context.success,
            description: tr("Solve the cube layer by layer using simple intuitive steps. Focus on White Cross, inserting First Layer corners with Righty/Lefty moves, solving middle edges, and finishing with simple last layer algorithms."),
          ),
          const SizedBox(height: 12),
          _buildStageCard(
            stageNum: "2",
            title: tr("Intermediate: 2-Look CFOP"),
            targetTime: tr("Avg: 30 - 60 sec"),
            color: context.accent,
            description: tr("Upgrade your solving framework into Cross -> F2L (solving corner & edge together) -> 2-Look OLL (7 algorithms to make yellow face) -> 2-Look PLL (6 algorithms to solve all remaining pieces)."),
          ),
          const SizedBox(height: 12),
          _buildStageCard(
            stageNum: "3",
            title: tr("Advanced: Full CFOP & Speedcubing"),
            targetTime: tr("Avg: Sub-20 / Sub-15 sec"),
            color: const Color(0xFFE040FB),
            description: tr("Commit the full 78 algorithms to muscle memory (Full 21 PLLs + Full 57 OLLs), execute ergonomic finger tricks (Sexy Move, Sledgehammer), and build look-ahead tracking."),
          ),
        ],
      ),
    );
  }

  Widget _buildStageCard({
    required String stageNum,
    required String title,
    required String targetTime,
    required Color color,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.4), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: color.withOpacity(0.2),
                child: Text(
                  stageNum,
                  style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(color: context.ink, fontWeight: FontWeight.bold, fontSize: 14.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              targetTime,
              style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: TextStyle(color: context.ink70, fontSize: 12.5, height: 1.35),
          ),
        ],
      ),
    );
  }
}
