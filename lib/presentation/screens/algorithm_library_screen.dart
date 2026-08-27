import 'package:flutter/material.dart';
import '../../domain/models/cube_algorithm.dart';
import '../../domain/repositories/algorithm_repository.dart';
import '../widgets/algorithm_card_widget.dart';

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
        a.name.toLowerCase().contains(q) ||
        a.moveSequenceString.toLowerCase().contains(q) ||
        a.category.toLowerCase().contains(q) ||
        a.description.toLowerCase().contains(q)
      ).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF12121D),
      appBar: AppBar(
        toolbarHeight: 68,
        elevation: 2,
        title: const Text("Algorithm Hub & CFOP", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1E1E2C),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF6C63FF),
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5),
          tabs: const [
            Tab(text: "BEGINNER"),
            Tab(text: "INTERMEDIATE"),
            Tab(text: "ADVANCED"),
            Tab(text: "ROADMAP"),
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
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: "Search algorithm name or notation (e.g. Sune, R U R')...",
                    hintStyle: const TextStyle(color: Colors.white38, fontSize: 12.5),
                    prefixIcon: const Icon(Icons.search, color: Colors.white54, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.white54, size: 18),
                            onPressed: () => setState(() => _searchQuery = ""),
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFF1E1E2C),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF6C63FF)),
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
                  label: Text(cat, style: TextStyle(
                    color: isSelected ? Colors.black : Colors.white70,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  )),
                  selected: isSelected,
                  selectedColor: Colors.amberAccent,
                  backgroundColor: const Color(0xFF1E1E2C),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: isSelected ? Colors.amberAccent : Colors.white12),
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
                      const Icon(Icons.search_off_rounded, color: Colors.white24, size: 48),
                      const SizedBox(height: 10),
                      Text(
                        "No algorithms found for '$_searchQuery'",
                        style: const TextStyle(color: Colors.white54, fontSize: 13),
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
          const Text(
            "Rubik's Cube Learning Roadmap",
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            "Master cubing step-by-step from zero experience to lightning-fast speedcubing.",
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 16),
          _buildStageCard(
            stageNum: "1",
            title: "Beginner: Layer-by-Layer (LBL)",
            targetTime: "Avg: 1:30 - 3:00 min",
            color: const Color(0xFF00E676),
            description: "Solve the cube layer by layer using simple intuitive steps. Focus on White Cross, inserting First Layer corners with Righty/Lefty moves, solving middle edges, and finishing with simple last layer algorithms.",
          ),
          const SizedBox(height: 12),
          _buildStageCard(
            stageNum: "2",
            title: "Intermediate: 2-Look CFOP",
            targetTime: "Avg: 30 - 60 sec",
            color: const Color(0xFFFFB300),
            description: "Upgrade your solving framework into Cross -> F2L (solving corner & edge together) -> 2-Look OLL (7 algorithms to make yellow face) -> 2-Look PLL (6 algorithms to solve all remaining pieces).",
          ),
          const SizedBox(height: 12),
          _buildStageCard(
            stageNum: "3",
            title: "Advanced: Full CFOP & Speedcubing",
            targetTime: "Avg: Sub-20 / Sub-15 sec",
            color: const Color(0xFFE040FB),
            description: "Commit the full 78 algorithms to muscle memory (Full 21 PLLs + Full 57 OLLs), execute ergonomic finger tricks (Sexy Move, Sledgehammer), and build look-ahead tracking.",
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
        color: const Color(0xFF1E1E2C),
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
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14.5),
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
            style: const TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.35),
          ),
        ],
      ),
    );
  }
}
