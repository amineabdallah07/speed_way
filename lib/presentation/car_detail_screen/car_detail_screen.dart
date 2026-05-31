import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import './widgets/bottom_action_bar_widget.dart';
import './widgets/detail_hero_widget.dart';
import './widgets/detail_info_panel_widget.dart';
import './widgets/detail_specs_widget.dart';

// TODO: Replace with Riverpod/Bloc for production

class CarDetailScreen extends StatefulWidget {
  final Map<String, dynamic> carData;

  const CarDetailScreen({super.key, required this.carData});

  @override
  State<CarDetailScreen> createState() => _CarDetailScreenState();
}

class _CarDetailScreenState extends State<CarDetailScreen>
    with TickerProviderStateMixin {
  // TODO: Replace with Riverpod/Bloc for production
  bool _isBookmarked = false;
  int _currentImageIndex = 0;
  late AnimationController _entranceController;
  late Animation<double> _entranceFade;
  late Animation<Offset> _entranceSlide;

  List<String> get _imageUrls {
    final base = widget.carData['imageUrl'] as String? ?? '';
    // Show multiple angles — in production these come from Supabase storage
    return [base, base, base];
  }

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _entranceFade = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );
    _entranceSlide =
        Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: Curves.easeOutCubic,
          ),
        );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _onReserveNow() {
    final car = widget.carData;
    context.push(AppRoutes.reservationFormScreen, extra: {'car': car});
  }

  void _onBookmark() {
    setState(() => _isBookmarked = !_isBookmarked);
    Fluttertoast.showToast(
      msg: _isBookmarked ? 'Ajouté aux favoris' : 'Retiré des favoris',
      backgroundColor: AppTheme.surfaceElevated,
      textColor: AppTheme.onSurfaceDark,
      fontSize: 13,
    );
  }

  void _onShare() {
    Fluttertoast.showToast(
      msg: 'Partage en cours...',
      backgroundColor: AppTheme.surfaceElevated,
      textColor: AppTheme.onSurfaceDark,
      fontSize: 13,
    );
  }

  @override
  Widget build(BuildContext context) {
    final car = widget.carData;
    final isAvailable = car['isAvailable'] as bool? ?? true;

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: DetailHeroWidget(
                  imageUrls: _imageUrls,
                  semanticLabel: car['semanticLabel'] as String? ?? 'Car image',
                  carId: car['id'] as String? ?? 'car',
                  isBookmarked: _isBookmarked,
                  onBack: () => context.pop(),
                  onBookmark: _onBookmark,
                  onShare: _onShare,
                  onPageChanged: (i) => setState(() => _currentImageIndex = i),
                  currentIndex: _currentImageIndex,
                ),
              ),
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _entranceFade,
                  child: SlideTransition(
                    position: _entranceSlide,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppTheme.backgroundDark,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          // Drag handle
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppTheme.outlineDark,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          DetailInfoPanelWidget(car: car),
                          const SizedBox(height: 8),
                          DetailSpecsWidget(car: car),
                          const SizedBox(height: 24),
                          _buildDescription(car),
                          const SizedBox(height: 16),
                          _buildLocationSection(car),
                          const SizedBox(height: 120),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Fixed bottom action bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: BottomActionBarWidget(
              pricePerDay: (car['pricePerDay'] as double?) ?? 0.0,
              isAvailable: isAvailable,
              onReserve: isAvailable ? _onReserveNow : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription(Map<String, dynamic> car) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurfaceDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            car['description'] as String? ?? 'Aucune description disponible.',
            style: GoogleFonts.poppins(
              fontSize: 14,
              height: 1.6,
              color: AppTheme.onSurfaceMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSection(Map<String, dynamic> car) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.outlineDark, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.primary.withAlpha(38),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.location_on_rounded,
                color: AppTheme.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lieu de prise en charge',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppTheme.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    car['location'] as String? ?? 'À confirmer',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.onSurfaceDark,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.onSurfaceMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
