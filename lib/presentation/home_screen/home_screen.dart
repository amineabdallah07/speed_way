import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import './widgets/car_section_widget.dart';
import './widgets/hero_slider_widget.dart';
import './widgets/home_header_widget.dart';

// TODO: Replace with Riverpod/Bloc for production

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  // TODO: Replace with Riverpod/Bloc for production
  bool _isDarkTheme = true;
  String _selectedLanguage = 'FR';
  bool _isLoading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Mock car data
  final List<Map<String, dynamic>> _allCarsMaps = [
    {
      'id': 'car-001',
      'brand': 'Volkswagen',
      'model': 'Golf 7',
      'year': 2022,
      'pricePerDay': 85.0,
      'transmission': 'Manuelle',
      'fuel': 'Essence',
      'seats': 5,
      'isAvailable': true,
      'category': 'Budget',
      'location': 'Tunis Centre',
      'rating': 4.8,
      'totalRentals': 142,
      'imageUrl':
          'https://images.unsplash.com/photo-1692991801421-6ba3c9a44ea9',
      'semanticLabel': 'Silver Volkswagen Golf hatchback parked on city street',
      'description':
          'La Volkswagen Golf 7 est un choix populaire pour explorer la Tunisie. Économique en carburant, confortable et fiable pour tous vos déplacements.',
    },
    {
      'id': 'car-002',
      'brand': 'Mercedes-Benz',
      'model': 'C 200',
      'year': 2023,
      'pricePerDay': 220.0,
      'transmission': 'Automatique',
      'fuel': 'Essence',
      'seats': 5,
      'isAvailable': true,
      'category': 'Premium',
      'location': 'Aéroport Tunis-Carthage',
      'rating': 4.9,
      'totalRentals': 87,
      'imageUrl':
          'https://img.rocket.new/generatedImages/rocket_gen_img_117edcf5f-1765205180346.png',
      'semanticLabel': 'White Mercedes-Benz C-Class luxury sedan on open road',
      'description':
          'Découvrez la Tunisie avec élégance à bord de la Mercedes C 200. Intérieur luxueux, technologie avancée et performance exceptionnelle.',
    },
    {
      'id': 'car-003',
      'brand': 'Renault',
      'model': 'Clio 5',
      'year': 2023,
      'pricePerDay': 65.0,
      'transmission': 'Manuelle',
      'fuel': 'Essence',
      'seats': 5,
      'isAvailable': false,
      'category': 'Budget',
      'location': 'Sousse',
      'rating': 4.6,
      'totalRentals': 198,
      'imageUrl':
          'https://img.rocket.new/generatedImages/rocket_gen_img_1e3071194-1772450277011.png',
      'semanticLabel': 'Red Renault Clio compact hatchback in urban parking',
      'description':
          'La Renault Clio 5 est idéale pour les petits budgets. Maniable en ville, économique sur route et disponible dans tout le pays.',
    },
    {
      'id': 'car-004',
      'brand': 'BMW',
      'model': 'X5 xDrive',
      'year': 2023,
      'pricePerDay': 320.0,
      'transmission': 'Automatique',
      'fuel': 'Diesel',
      'seats': 7,
      'isAvailable': true,
      'category': 'Premium',
      'location': 'Hammamet',
      'rating': 5.0,
      'totalRentals': 54,
      'imageUrl':
          'https://img.rocket.new/generatedImages/rocket_gen_img_1ea323f47-1772094888963.png',
      'semanticLabel':
          'Black BMW X5 SUV parked in front of luxury hotel entrance',
      'description':
          'Le BMW X5 incarne le luxe et la puissance. Parfait pour les familles et les voyages longue distance à travers les paysages tunisiens.',
    },
    {
      'id': 'car-005',
      'brand': 'Peugeot',
      'model': '208',
      'year': 2022,
      'pricePerDay': 60.0,
      'transmission': 'Manuelle',
      'fuel': 'Essence',
      'seats': 5,
      'isAvailable': true,
      'category': 'Budget',
      'location': 'Sfax',
      'rating': 4.5,
      'totalRentals': 215,
      'imageUrl':
          'https://images.unsplash.com/photo-1630860544644-91b6f177d0cf',
      'semanticLabel': 'Blue Peugeot 208 compact car in motion on highway',
      'description':
          'La Peugeot 208 est parfaite pour découvrir les villes tunisiennes. Compacte, stylée et très économique au quotidien.',
    },
    {
      'id': 'car-006',
      'brand': 'Audi',
      'model': 'A6 Quattro',
      'year': 2023,
      'pricePerDay': 280.0,
      'transmission': 'Automatique',
      'fuel': 'Diesel',
      'seats': 5,
      'isAvailable': true,
      'category': 'Premium',
      'location': 'Monastir',
      'rating': 4.9,
      'totalRentals': 63,
      'imageUrl':
          'https://img.rocket.new/generatedImages/rocket_gen_img_1dc7d7ea0-1778105193651.png',
      'semanticLabel': 'Graphite grey Audi A6 executive sedan on coastal road',
      'description':
          "L'Audi A6 Quattro offre une expérience de conduite inégalée. Technologie de pointe, confort absolu pour vos déplacements d'affaires ou de loisirs.",
    },
    {
      'id': 'car-007',
      'brand': 'Dacia',
      'model': 'Sandero Stepway',
      'year': 2022,
      'pricePerDay': 55.0,
      'transmission': 'Manuelle',
      'fuel': 'Essence',
      'seats': 5,
      'isAvailable': true,
      'category': 'Budget',
      'location': 'Djerba',
      'rating': 4.4,
      'totalRentals': 267,
      'imageUrl':
          'https://images.unsplash.com/photo-1526252978047-1236f90083d9',
      'semanticLabel':
          'Orange Dacia Sandero Stepway crossover on sandy road near beach',
      'description':
          'La Dacia Sandero Stepway est le choix parfait pour Djerba. Robuste, spacieuse et économique pour explorer les ruelles et les plages.',
    },
    {
      'id': 'car-008',
      'brand': 'Toyota',
      'model': 'Land Cruiser',
      'year': 2022,
      'pricePerDay': 350.0,
      'transmission': 'Automatique',
      'fuel': 'Diesel',
      'seats': 7,
      'isAvailable': false,
      'category': 'Premium',
      'location': 'Tozeur',
      'rating': 4.8,
      'totalRentals': 41,
      'imageUrl':
          'https://images.unsplash.com/photo-1675765041356-6d4a90073c90',
      'semanticLabel':
          'White Toyota Land Cruiser SUV on desert sand dunes at sunset',
      'description':
          'Le Toyota Land Cruiser est indispensable pour explorer le Sahara tunisien. Puissance hors-route exceptionnelle et confort premium pour vos aventures désertiques.',
    },
  ];

  List<Map<String, dynamic>> get _availableNow =>
      _allCarsMaps.where((c) => c['isAvailable'] == true).take(4).toList();
  List<Map<String, dynamic>> get _premiumCars =>
      _allCarsMaps.where((c) => c['category'] == 'Premium').toList();
  List<Map<String, dynamic>> get _budgetCars =>
      _allCarsMaps.where((c) => c['category'] == 'Budget').toList();
  List<Map<String, dynamic>> get _mostRented {
    final sorted = List<Map<String, dynamic>>.from(_allCarsMaps);
    sorted.sort(
      (a, b) => (b['totalRentals'] as int).compareTo(a['totalRentals'] as int),
    );
    return sorted.take(4).toList();
  }

  List<Map<String, dynamic>> get _heroFeatured => _allCarsMaps.take(3).toList();

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
    _simulateLoading();
  }

  void _simulateLoading() {
    // TODO: Replace with real Supabase data fetch
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() => _isLoading = false);
        _fadeController.forward();
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onCarTap(Map<String, dynamic> car) {
    context.push(AppRoutes.carDetailScreen, extra: car);
  }

  void _toggleTheme() {
    setState(() => _isDarkTheme = !_isDarkTheme);
  }

  void _changeLanguage(String lang) {
    setState(() => _selectedLanguage = lang);
    // TODO: Integrate with flutter_intl for real localization
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: SafeArea(
        child: _isLoading
            ? _buildLoadingState()
            : FadeTransition(
                opacity: _fadeAnimation,
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: HomeHeaderWidget(
                        selectedLanguage: _selectedLanguage,
                        isDarkTheme: _isDarkTheme,
                        onLanguageChanged: _changeLanguage,
                        onThemeToggle: _toggleTheme,
                        onSearchTap: () {},
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: HeroSliderWidget(
                        cars: _heroFeatured,
                        onCarTap: _onCarTap,
                      ),
                    ),
                    SliverToBoxAdapter(child: _buildSearchBar(theme)),
                    SliverToBoxAdapter(
                      child: CarSectionWidget(
                        title: _sectionTitle(
                          'Disponibles Maintenant',
                          'Available Now',
                          'متاح الآن',
                        ),
                        cars: _availableNow,
                        onCarTap: _onCarTap,
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: CarSectionWidget(
                        title: _sectionTitle(
                          'Voitures Premium',
                          'Premium Cars',
                          'سيارات فاخرة',
                        ),
                        cars: _premiumCars,
                        onCarTap: _onCarTap,
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: CarSectionWidget(
                        title: _sectionTitle(
                          'Petits Budgets',
                          'Budget Cars',
                          'ميزانية محدودة',
                        ),
                        cars: _budgetCars,
                        onCarTap: _onCarTap,
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: CarSectionWidget(
                        title: _sectionTitle(
                          'Les Plus Loués',
                          'Most Rented',
                          'الأكثر استئجاراً',
                        ),
                        cars: _mostRented,
                        onCarTap: _onCarTap,
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 32)),
                  ],
                ),
              ),
      ),
    );
  }

  String _sectionTitle(String fr, String en, String ar) {
    switch (_selectedLanguage) {
      case 'EN':
        return en;
      case 'AR':
        return ar;
      default:
        return fr;
    }
  }

  Widget _buildSearchBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariantDark,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: AppTheme.outlineDark, width: 1),
        ),
        child: Row(
          children: [
            const SizedBox(width: 16),
            const Icon(
              Icons.search_rounded,
              color: AppTheme.onSurfaceMuted,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppTheme.onSurfaceDark,
                ),
                decoration: InputDecoration(
                  hintText: _selectedLanguage == 'AR'
                      ? 'ابحث عن سيارة...'
                      : _selectedLanguage == 'EN'
                      ? 'Search for a car...'
                      : 'Rechercher une voiture...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppTheme.onSurfaceMuted,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                  filled: false,
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ),
            Container(
              margin: const EdgeInsets.all(6),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.tune_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 80),
          _shimmerBox(height: 220, radius: 20),
          const SizedBox(height: 16),
          _shimmerBox(height: 50, radius: 25),
          const SizedBox(height: 24),
          Row(children: [_shimmerBox(height: 14, width: 120, radius: 4)]),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, __) =>
                  _shimmerBox(height: 200, width: 160, radius: 16),
            ),
          ),
          const SizedBox(height: 24),
          Row(children: [_shimmerBox(height: 14, width: 140, radius: 4)]),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, __) =>
                  _shimmerBox(height: 200, width: 160, radius: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shimmerBox({
    required double height,
    double? width,
    required double radius,
  }) {
    return _ShimmerBox(height: height, width: width, radius: radius);
  }
}

class _ShimmerBox extends StatefulWidget {
  final double height;
  final double? width;
  final double radius;

  const _ShimmerBox({required this.height, this.width, required this.radius});

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _anim = Tween<double>(
      begin: -1.0,
      end: 2.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOutSine));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: const [
              Color(0xFF2A2A2A),
              Color(0xFF3A3A3A),
              Color(0xFF2A2A2A),
            ],
            stops: [
              (_anim.value - 0.3).clamp(0.0, 1.0),
              _anim.value.clamp(0.0, 1.0),
              (_anim.value + 0.3).clamp(0.0, 1.0),
            ],
          ),
        ),
      ),
    );
  }
}
