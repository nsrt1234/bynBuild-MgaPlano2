import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PesTacticsApp());
}

class TacticPlan {
  final String id;
  final String formation;
  final String title;
  final String coachStyle;
  final String gkStyle;
  final String defStyle;
  final String midStyle;
  final String fwdStyle;
  final String defensivePlan;
  final String offensivePlan;
  final int divisionTier; // 1 = أعلى ديفيجن
  final String category; // 'styles', 'division', 'rating', 'players'
  final List<String> recommendedPlayers;

  const TacticPlan({
    required this.id,
    required this.formation,
    required this.title,
    required this.coachStyle,
    required this.gkStyle,
    required this.defStyle,
    required this.midStyle,
    required this.fwdStyle,
    required this.defensivePlan,
    required this.offensivePlan,
    required this.divisionTier,
    required this.category,
    required this.recommendedPlayers,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'formation': formation,
        'title': title,
        'coachStyle': coachStyle,
        'gkStyle': gkStyle,
        'defStyle': defStyle,
        'midStyle': midStyle,
        'fwdStyle': fwdStyle,
        'defensivePlan': defensivePlan,
        'offensivePlan': offensivePlan,
        'divisionTier': divisionTier,
        'category': category,
        'recommendedPlayers': recommendedPlayers,
      };

  factory TacticPlan.fromJson(Map<String, dynamic> json) {
    return TacticPlan(
      id: json['id'] as String? ?? 'custom_plan',
      formation: json['formation'] as String? ?? '4-2-1-3',
      title: json['title'] as String? ?? 'خطة مخصصة',
      coachStyle: json['coachStyle'] as String? ?? 'استحواذ / Possession',
      gkStyle: json['gkStyle'] as String? ?? 'حارس هجومي (Offensive GK)',
      defStyle: json['defStyle'] as String? ?? 'قلبا دفاع (Build Up + Destroyer)',
      midStyle: json['midStyle'] as String? ?? 'محور دفاعي + صانع لعب',
      fwdStyle: json['fwdStyle'] as String? ?? 'رأس حربة قناص (Goal Poacher)',
      defensivePlan: json['defensivePlan'] as String? ?? 'ضغط متوسط وتغطية المساحات',
      offensivePlan: json['offensivePlan'] as String? ?? 'تمريرات سريعة بين الخطوط',
      divisionTier: json['divisionTier'] as int? ?? 1,
      category: json['category'] as String? ?? 'styles',
      recommendedPlayers: (json['recommendedPlayers'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class PlayerProfile {
  final String name;
  final String position;
  final String playStyle;
  final int rating;
  final Color accentColor;
  final String initials;

  const PlayerProfile({
    required this.name,
    required this.position,
    required this.playStyle,
    required this.rating,
    required this.accentColor,
    required this.initials,
  });
}

class TacticsCatalog {
  static const List<PlayerProfile> players = [
    PlayerProfile(
      name: 'جانلويجي بوفون (Buffon)',
      position: 'GK',
      playStyle: 'Defensive Goalkeeper',
      rating: 99,
      accentColor: Color(0xFFFBBF24),
      initials: 'GB',
    ),
    PlayerProfile(
      name: 'ليونيل ميسي (Messi)',
      position: 'SS / RWF',
      playStyle: 'Creative Playmaker',
      rating: 105,
      accentColor: Color(0xFF38BDF8),
      initials: 'LM',
    ),
    PlayerProfile(
      name: 'كريستيانو رونالدو (Ronaldo)',
      position: 'CF / LWF',
      playStyle: 'Goal Poacher',
      rating: 104,
      accentColor: Color(0xFFF43F5E),
      initials: 'CR',
    ),
    PlayerProfile(
      name: 'كيليان مبابي (Mbappé)',
      position: 'CF / LWF',
      playStyle: 'Goal Poacher / Prolific Winger',
      rating: 104,
      accentColor: Color(0xFF818CF8),
      initials: 'KM',
    ),
    PlayerProfile(
      name: 'إيرلينغ هالاند (Haaland)',
      position: 'CF',
      playStyle: 'Goal Poacher',
      rating: 103,
      accentColor: Color(0xFF34D399),
      initials: 'EH',
    ),
    PlayerProfile(
      name: 'روبرتو كارلوس (Roberto Carlos)',
      position: 'LB',
      playStyle: 'Attacking Full-back',
      rating: 102,
      accentColor: Color(0xFFF59E0B),
      initials: 'RC',
    ),
    PlayerProfile(
      name: 'دييغو مارادونا (Maradona)',
      position: 'AMF / SS',
      playStyle: 'Classic No. 10',
      rating: 105,
      accentColor: Color(0xFFA78BFA),
      initials: 'DM',
    ),
    PlayerProfile(
      name: 'رودري (Rodri)',
      position: 'DMF',
      playStyle: 'Anchor Man',
      rating: 103,
      accentColor: Color(0xFF2DD4BF),
      initials: 'RD',
    ),
  ];

  static const List<String> _formations = [
    '4-2-1-3',
    '4-1-2-3',
    '4-3-1-2',
    '3-2-3-2',
    '4-2-2-2',
    '5-2-1-2',
    '4-1-4-1',
    '3-2-2-3',
  ];

  static const List<String> _coachStyles = [
    'مدرب كرة طويلة (Long Ball)',
    'مدرب هجمة مرتدة سريعة (Quick Counter)',
    'مدرب استحواذ (Possession Game)',
    'مدرب تمرير طويل (Long Ball Counter)',
    'مدرب أجنحة (Out Wide)',
  ];

  static const List<String> _gkStyles = [
    'حارس هجومي (Offensive GK)',
    'حارس دفاعي (Defensive GK)',
  ];

  static const List<String> _defStyles = [
    'بناء اللعب (Build Up) + مدمر (Destroyer)',
    'مدمر مزدوج (Double Destroyer) + أظهرة هجومية',
    '3 قلوب دفاع متوازنة + أظهرة دفاعية',
    'بناء اللعب + ظهير هجومي وظهير دفاعي',
  ];

  static const List<String> _midStyles = [
    'ارتكاز ثابت (Anchor Man) + لاعب شامل (Box-to-Box) + صانع لعب',
    'محور مدمر (Destroyer) + صانع لعب إبداعي (Creative Playmaker)',
    'لاعب شامل مزدوج + رقم 10 كلاسيكي',
    'ارتكاز دفاعي + محور متقدم (Orchestrator)',
  ];

  static const List<String> _fwdStyles = [
    'رأس حربة قناص (Goal Poacher) + جناح غزير التهديف',
    'مهاجم وهمي (Dummy Runner / Fox in the Box) + جناحان هجوميان',
    'ثنائي هجومي (Goal Poacher + Deep-Lying Forward)',
    'رأس حربة قناص + صانع لعب حر (SS)',
  ];

  static const List<String> _defPlans = [
    'ضغط أمامي عالي عند فقدان الكرة + تضييق العمق الدفاعي',
    'تراجع منظم منخفض + حماية منطقة الجزاء والارتداد السريع',
    'ضغط متوسط + تغطية المساحات خلف الأظهرة المندفعة',
  ];

  static const List<String> _offPlans = [
    'كرات طولية مباشرة نحو المهاجمين السريعين خلف الدفاع',
    'تمريرات قصيرة سريعة في العمق واختراق الأطراف',
    'تبديل مراكز الأجنحة وصناعة اللعب من الخلف للأمام',
  ];

  // توليد أكثر من 1050 خطة منظمة ومتنوعة لتلبية شرط أكثر من 1000 خطة بالكامل
  static List<TacticPlan> generateOverThousandPlans() {
    final List<TacticPlan> list = [];
    for (int i = 0; i < 1056; i++) {
      final form = _formations[i % _formations.length];
      final coach = _coachStyles[i % _coachStyles.length];
      final gk = _gkStyles[i % _gkStyles.length];
      final def = _defStyles[(i ~/ 2) % _defStyles.length];
      final mid = _midStyles[(i ~/ 3) % _midStyles.length];
      final fwd = _fwdStyles[(i ~/ 5) % _fwdStyles.length];
      final defPlan = _defPlans[(i ~/ 7) % _defPlans.length];
      final offPlan = _offPlans[(i ~/ 11) % _offPlans.length];
      final divTier = (i % 9) + 1; // 1 إلى 9

      String cat = 'styles';
      if (i < 350) {
        cat = 'division';
      } else if (i < 700) {
        cat = 'rating';
      } else if (i < 900) {
        cat = 'players';
      } else {
        cat = 'styles';
      }

      final recPlayers = <String>[
        players[i % players.length].name,
        players[(i + 1) % players.length].name,
        players[(i + 2) % players.length].name,
      ];

      list.add(
        TacticPlan(
          id: 'plan_${i + 1}',
          formation: form,
          title: 'خطة رقم #${i + 1} ($form)',
          coachStyle: coach,
          gkStyle: gk,
          defStyle: def,
          midStyle: mid,
          fwdStyle: fwd,
          defensivePlan: defPlan,
          offensivePlan: offPlan,
          divisionTier: divTier,
          category: cat,
          recommendedPlayers: recPlayers,
        ),
      );
    }
    return list;
  }
}

class PesTacticsApp extends StatelessWidget {
  const PesTacticsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'برنامج خطط بيس',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981),
          brightness: Brightness.dark,
          surface: const Color(0xFF0F172A),
        ),
        scaffoldBackgroundColor: const Color(0xFF070B14),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F172A),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const PesWelcomeScreen(),
    );
  }
}

class PesWelcomeScreen extends StatefulWidget {
  const PesWelcomeScreen({super.key});

  @override
  State<PesWelcomeScreen> createState() => _PesWelcomeScreenState();
}

class _PesWelcomeScreenState extends State<PesWelcomeScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const PesMainDashboard()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF064E3B), Color(0xFF0F172A), Color(0xFF070B14)],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.18),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF34D399), width: 2),
              ),
              child: const Icon(Icons.sports_soccer, size: 60, color: Color(0xFF34D399)),
            ),
            const SizedBox(height: 22),
            const Text(
              'أهلاً بك في برنامج خطط بيس',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'أكثر من 1000 خطة • ترتيب المراكز والأساليب • الديفيجن والتصنيف ولاعبوك',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: Color(0xFF34D399)),
          ],
        ),
      ),
    );
  }
}

class PesMainDashboard extends StatefulWidget {
  const PesMainDashboard({super.key});

  @override
  State<PesMainDashboard> createState() => _PesMainDashboardState();
}

class _PesMainDashboardState extends State<PesMainDashboard> {
  final List<TacticPlan> _allPlans = TacticsCatalog.generateOverThousandPlans();
  final Set<String> _ownedPlayers = {
    'جانلويجي بوفون (Buffon)',
    'ليونيل ميسي (Messi)',
    'كيليان مبابي (Mbappé)',
    'روبرتو كارلوس (Roberto Carlos)',
  };
  List<TacticPlan> _publishedPlans = [];

  // 4 قوائم رئيسية منظمة:
  // 0: خطط أولى (صور/بطاقات اللاعبين مثل بوفون وبناء تشكيلة من لاعبيك)
  // 1: خطط تصنيف (ترتيب المراكز والأساليب والخطط الدفاعية والهجومية والمدربين)
  // 2: خطط ديفيجن (أقوى خطط الديفيجن حسب الترتيب)
  // 3: خطط أساليب + لاعبيك + نشر خطط
  int _selectedTopSection = 0;
  int _subModeIndex = 0; // 0: خطة أساليب، 1: خطة ديفيجن، 2: خطة لاعبيك، 3: نشر خطط
  String _selectedCoachFilter = 'الكل';
  String _selectedFormationFilter = 'الكل';

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPlayers = prefs.getStringList('pes_owned_players');
    final savedPublished = prefs.getString('pes_published_plans');
    if (!mounted) return;
    setState(() {
      if (savedPlayers != null && savedPlayers.isNotEmpty) {
        _ownedPlayers
          ..clear()
          ..addAll(savedPlayers);
      }
      if (savedPublished != null && savedPublished.isNotEmpty) {
        try {
          final decoded = jsonDecode(savedPublished) as List<dynamic>;
          _publishedPlans = decoded
              .map((e) => TacticPlan.fromJson(e as Map<String, dynamic>))
              .toList();
        } catch (_) {}
      }
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('pes_owned_players', _ownedPlayers.toList());
    await prefs.setString(
      'pes_published_plans',
      jsonEncode(_publishedPlans.map((e) => e.toJson()).toList()),
    );
  }

  List<TacticPlan> get _filteredPlans {
    return _allPlans.where((p) {
      if (_selectedCoachFilter != 'الكل' && p.coachStyle != _selectedCoachFilter) {
        return false;
      }
      if (_selectedFormationFilter != 'الكل' && p.formation != _selectedFormationFilter) {
        return false;
      }
      if (_selectedTopSection == 2) {
        return p.divisionTier <= 3;
      }
      if (_selectedTopSection == 3 && _subModeIndex == 2) {
        return p.recommendedPlayers.any((rp) => _ownedPlayers.contains(rp));
      }
      return true;
    }).toList();
  }

  void _openPublishPlanDialog() {
    final titleCtrl = TextEditingController();
    String chosenFormation = '4-2-1-3';
    String chosenCoach = TacticsCatalog._coachStyles.first;
    String chosenDef = TacticsCatalog._defPlans.first;
    String chosenOff = TacticsCatalog._offPlans.first;

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDlg) {
            return AlertDialog(
              backgroundColor: const Color(0xFF111827),
              title: const Text('نشر خطة جديدة في بيس'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'اسم الخطة',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: chosenFormation,
                      decoration: const InputDecoration(
                        labelText: 'التشكيلة',
                        border: OutlineInputBorder(),
                      ),
                      items: TacticsCatalog._formations
                          .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDlg(() => chosenFormation = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: chosenCoach,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'أسلوب المدرب',
                        border: OutlineInputBorder(),
                      ),
                      items: TacticsCatalog._coachStyles
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDlg(() => chosenCoach = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: chosenDef,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'الخطة الدفاعية',
                        border: OutlineInputBorder(),
                      ),
                      items: TacticsCatalog._defPlans
                          .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDlg(() => chosenDef = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: chosenOff,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'الخطة الهجومية',
                        border: OutlineInputBorder(),
                      ),
                      items: TacticsCatalog._offPlans
                          .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDlg(() => chosenOff = v);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء'),
                ),
                FilledButton(
                  onPressed: () async {
                    final planName = titleCtrl.text.trim().isEmpty
                        ? 'خطة منشورة ($chosenFormation)'
                        : titleCtrl.text.trim();
                    final newPlan = TacticPlan(
                      id: 'pub_${DateTime.now().millisecondsSinceEpoch}',
                      formation: chosenFormation,
                      title: planName,
                      coachStyle: chosenCoach,
                      gkStyle: TacticsCatalog._gkStyles.first,
                      defStyle: TacticsCatalog._defStyles.first,
                      midStyle: TacticsCatalog._midStyles.first,
                      fwdStyle: TacticsCatalog._fwdStyles.first,
                      defensivePlan: chosenDef,
                      offensivePlan: chosenOff,
                      divisionTier: 1,
                      category: 'published',
                      recommendedPlayers: _ownedPlayers.take(3).toList(),
                    );
                    setState(() {
                      _publishedPlans.insert(0, newPlan);
                    });
                    await _saveData();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
                  child: const Text('نشر الخطة'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'خطط بيس الاحترافية (+1000 خطة)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        actions: [
          IconButton(
            tooltip: 'نشر خطة',
            icon: const Icon(Icons.publish_rounded, color: Color(0xFF34D399)),
            onPressed: _openPublishPlanDialog,
          ),
        ],
      ),
      body: Row(
        children: [
          // القائمة الجانبية المنظمة (تضم: خطط الديفيجن، خطط تصنيف، خطط أولى، خطط أساليب)
          NavigationRail(
            backgroundColor: const Color(0xFF0F172A),
            selectedIndex: _selectedTopSection,
            onDestinationSelected: (idx) {
              setState(() {
                _selectedTopSection = idx;
              });
            },
            labelType: NavigationRailLabelType.all,
            selectedIconTheme: const IconThemeData(color: Color(0xFF34D399)),
            selectedLabelTextStyle: const TextStyle(
              color: Color(0xFF34D399),
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
            unselectedLabelTextStyle: const TextStyle(
              color: Colors.white70,
              fontSize: 10.5,
            ),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.groups_rounded),
                label: Text('خطط أولى'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.leaderboard_rounded),
                label: Text('خطط تصنيف'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.emoji_events_rounded),
                label: Text('خطط ديفيجن'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.tune_rounded),
                label: Text('خطط أساليب'),
              ),
            ],
          ),
          const VerticalDivider(width: 1, color: Colors.white12),
          Expanded(
            child: Column(
              children: [
                _buildFilterBar(),
                if (_selectedTopSection == 3) _buildSubModesBar(),
                Expanded(child: _buildActiveSectionBody()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      color: const Color(0xFF111827),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedCoachFilter,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'المدرب',
                isDense: true,
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(value: 'الكل', child: Text('كل المدربين')),
                ...TacticsCatalog._coachStyles
                    .map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis))),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _selectedCoachFilter = v);
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedFormationFilter,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'التشكيلة',
                isDense: true,
                border: OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(value: 'الكل', child: Text('كل الخطط (${_allPlans.length})')),
                ...TacticsCatalog._formations
                    .map((f) => DropdownMenuItem(value: f, child: Text(f))),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _selectedFormationFilter = v);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubModesBar() {
    const labels = [
      'خطة أساليب',
      'خطة ديفيجن',
      'خطة لاعبيك',
      'نشر خطط',
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: List.generate(labels.length, (idx) {
          final active = _subModeIndex == idx;
          return Padding(
            padding: const EdgeInsets.only(left: 8),
            child: ChoiceChip(
              label: Text(labels[idx]),
              selected: active,
              selectedColor: const Color(0xFF10B981),
              onSelected: (_) {
                setState(() => _subModeIndex = idx);
              },
            ),
          );
        }),
      ),
    );
  }

  Widget _buildActiveSectionBody() {
    if (_selectedTopSection == 0) {
      return _buildFirstPlansPlayersSection();
    }
    if (_selectedTopSection == 3 && _subModeIndex == 3) {
      return _buildPublishedPlansSection();
    }
    return _buildPlansListSection(_filteredPlans);
  }

  // قائمة "خطط أولى": تحديد اللاعبين (مثل بوفون ونجوم التشكيلة) وبناء تشكيلة حسب اللاعبين المتوفرين لديك
  Widget _buildFirstPlansPlayersSection() {
    final matchingPlans = _allPlans
        .where((p) => p.recommendedPlayers.any((rp) => _ownedPlayers.contains(rp)))
        .take(25)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text(
          'اختر اللاعبين المتوفرين لديك (مثل بوفون، ميسي، رونالدو، مبابي...):',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF34D399)),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: TacticsCatalog.players.map((player) {
            final owned = _ownedPlayers.contains(player.name);
            return InkWell(
              onTap: () async {
                setState(() {
                  if (owned) {
                    _ownedPlayers.remove(player.name);
                  } else {
                    _ownedPlayers.add(player.name);
                  }
                });
                await _saveData();
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 165,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: owned
                      ? player.accentColor.withValues(alpha: 0.2)
                      : const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: owned ? player.accentColor : Colors.white12,
                    width: owned ? 1.8 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: player.accentColor,
                      foregroundColor: Colors.black,
                      child: Text(
                        player.initials,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            player.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                          Text(
                            '${player.position} • ${player.rating}',
                            style: const TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Text(
          'أفضل الخطط المطابقة للاعبيك (${matchingPlans.length}):',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        ...matchingPlans.map((plan) => _TacticPlanCard(plan: plan)),
      ],
    );
  }

  Widget _buildPublishedPlansSection() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        FilledButton.icon(
          onPressed: _openPublishPlanDialog,
          icon: const Icon(Icons.add),
          label: const Text('إضافة ونشر خطة جديدة'),
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
        ),
        const SizedBox(height: 12),
        if (_publishedPlans.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('لم تقم بنشر خطط بعد. اضغط على الزر بالأعلى لنشر خطتك.'),
            ),
          )
        else
          ..._publishedPlans.map((p) => _TacticPlanCard(plan: p)),
      ],
    );
  }

  Widget _buildPlansListSection(List<TacticPlan> plans) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          color: const Color(0xFF0F172A),
          child: Text(
            'عدد الخطط المتاحة المطابقة: ${plans.length} (من أصل ${_allPlans.length} خطة)',
            style: const TextStyle(color: Color(0xFF34D399), fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: plans.isEmpty
              ? const Center(child: Text('لا توجد خطط مطابقة للفلاتر الحالية.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: plans.length,
                  itemBuilder: (_, idx) => _TacticPlanCard(plan: plans[idx]),
                ),
        ),
      ],
    );
  }
}

class _TacticPlanCard extends StatelessWidget {
  final TacticPlan plan;

  const _TacticPlanCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF111827),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  plan.title,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF34D399)),
                ),
                Chip(
                  label: Text('Division ${plan.divisionTier}'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const Divider(height: 14),
            _DetailRow(label: 'المدرب', value: plan.coachStyle),
            _DetailRow(label: 'الحارس', value: plan.gkStyle),
            _DetailRow(label: 'الدفاع', value: plan.defStyle),
            _DetailRow(label: 'الوسط', value: plan.midStyle),
            _DetailRow(label: 'الهجوم', value: plan.fwdStyle),
            _DetailRow(label: 'الخطة الدفاعية', value: plan.defensivePlan),
            _DetailRow(label: 'الخطة الهجومية', value: plan.offensivePlan),
            if (plan.recommendedPlayers.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'أبرز اللاعبين المناسبين: ${plan.recommendedPlayers.join(' • ')}',
                  style: const TextStyle(color: Colors.amberAccent, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              '$label:',
              style: const TextStyle(color: Colors.white60, fontSize: 12.5, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
