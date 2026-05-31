import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';
import './widgets/reservation_car_summary_widget.dart';
import './widgets/reservation_confirmation_sheet_widget.dart';
import './widgets/reservation_dates_widget.dart';
import './widgets/reservation_nationality_widget.dart';
import './widgets/reservation_personal_info_widget.dart';

// TODO: Replace with Riverpod/Bloc for production

class ReservationFormScreen extends StatefulWidget {
  final Map<String, dynamic> reservationData;

  const ReservationFormScreen({super.key, required this.reservationData});

  @override
  State<ReservationFormScreen> createState() => _ReservationFormScreenState();
}

class _ReservationFormScreenState extends State<ReservationFormScreen>
    with TickerProviderStateMixin {
  // TODO: Replace with Riverpod/Bloc for production
  final _formKey = GlobalKey<FormState>();

  // Personal info
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  // Dates
  DateTime? _startDate;
  DateTime? _endDate;

  // Location
  String? _pickupLocation;
  final List<String> _pickupLocations = [
    'Tunis Centre',
    'Aéroport Tunis-Carthage',
    'Sousse',
    'Hammamet',
    'Sfax',
    'Monastir',
    'Djerba',
    'Tozeur',
  ];

  // Nationality
  String _nationality = 'Tunisian';

  // Document
  final _documentNumberController = TextEditingController();
  String? _documentImagePath;

  // Submission state
  bool _isSubmitting = false;

  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  Map<String, dynamic> get _car =>
      (widget.reservationData['car'] as Map<String, dynamic>?) ?? {};

  int get _totalDays {
    if (_startDate == null || _endDate == null) return 1;
    return _endDate!.difference(_startDate!).inDays.clamp(1, 365);
  }

  double get _totalPrice => (_car['pricePerDay'] as double? ?? 0) * _totalDays;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );
    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _documentNumberController.dispose();
    super.dispose();
  }

  void _onProceedToPayment() {
    if (!_formKey.currentState!.validate()) {
      Fluttertoast.showToast(
        msg: 'Veuillez remplir tous les champs obligatoires',
        backgroundColor: AppTheme.errorSurface,
        textColor: Colors.white,
        fontSize: 13,
      );
      return;
    }
    if (_startDate == null || _endDate == null) {
      Fluttertoast.showToast(
        msg: 'Veuillez sélectionner les dates de location',
        backgroundColor: AppTheme.errorSurface,
        textColor: Colors.white,
        fontSize: 13,
      );
      return;
    }
    if (_pickupLocation == null) {
      Fluttertoast.showToast(
        msg: 'Veuillez choisir un lieu de prise en charge',
        backgroundColor: AppTheme.errorSurface,
        textColor: Colors.white,
        fontSize: 13,
      );
      return;
    }
    _showConfirmationSheet();
  }

  void _showConfirmationSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReservationConfirmationSheetWidget(
        car: _car,
        fullName: _nameController.text,
        phone: _phoneController.text,
        startDate: _startDate!,
        endDate: _endDate!,
        pickupLocation: _pickupLocation!,
        nationality: _nationality,
        totalDays: _totalDays,
        totalPrice: _totalPrice,
        onConfirmPayment: _onConfirmPayment,
      ),
    );
  }

  void _onConfirmPayment() {
    Navigator.pop(context); // close sheet
    setState(() => _isSubmitting = true);
    // TODO: Integrate Stripe payment — replace with real Stripe flow
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        setState(() => _isSubmitting = false);
        _showPaymentSuccess();
      }
    });
  }

  void _showPaymentSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _PaymentSuccessDialog(
        totalPrice: _totalPrice,
        onDone: () {
          Navigator.pop(context);
          context.go('/home-screen');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundDark,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.surfaceVariantDark,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppTheme.onSurfaceDark,
              size: 16,
            ),
          ),
        ),
        title: Text(
          'Réservation',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.onSurfaceDark,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SlideTransition(
            position: _slideAnimation,
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Car summary card
                    ReservationCarSummaryWidget(
                      car: _car,
                      totalDays: _totalDays,
                      totalPrice: _totalPrice,
                    ),
                    const SizedBox(height: 20),
                    // Personal info section
                    ReservationPersonalInfoWidget(
                      nameController: _nameController,
                      phoneController: _phoneController,
                      emailController: _emailController,
                    ),
                    const SizedBox(height: 20),
                    // Dates section
                    ReservationDatesWidget(
                      startDate: _startDate,
                      endDate: _endDate,
                      onStartDateChanged: (d) => setState(() => _startDate = d),
                      onEndDateChanged: (d) => setState(() => _endDate = d),
                    ),
                    const SizedBox(height: 20),
                    // Pickup location
                    _buildPickupLocation(),
                    const SizedBox(height: 20),
                    // Nationality + document
                    ReservationNationalityWidget(
                      nationality: _nationality,
                      documentNumberController: _documentNumberController,
                      documentImagePath: _documentImagePath,
                      onNationalityChanged: (n) =>
                          setState(() => _nationality = n),
                      onDocumentImagePicked: (path) =>
                          setState(() => _documentImagePath = path),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
          // Bottom submit bar
          Positioned(bottom: 0, left: 0, right: 0, child: _buildSubmitBar()),
          // Submission overlay
          if (_isSubmitting) _buildSubmittingOverlay(),
        ],
      ),
    );
  }

  Widget _buildPickupLocation() {
    return _FormSection(
      title: 'Lieu de prise en charge',
      icon: Icons.location_on_rounded,
      child: DropdownButtonFormField<String>(
        initialValue: _pickupLocation,
        dropdownColor: AppTheme.surfaceElevated,
        style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.onSurfaceDark),
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppTheme.onSurfaceMuted,
        ),
        decoration: InputDecoration(
          hintText: 'Choisir une ville...',
          hintStyle: GoogleFonts.poppins(
            fontSize: 14,
            color: AppTheme.onSurfaceMuted,
          ),
          filled: true,
          fillColor: AppTheme.surfaceVariantDark,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.outlineDark),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.outlineDark),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.primary, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        items: _pickupLocations
            .map(
              (loc) => DropdownMenuItem(
                value: loc,
                child: Text(loc, style: GoogleFonts.poppins(fontSize: 14)),
              ),
            )
            .toList(),
        onChanged: (v) => setState(() => _pickupLocation = v),
        validator: (v) => v == null ? 'Lieu de prise en charge requis' : null,
      ),
    );
  }

  Widget _buildSubmitBar() {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPadding + 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        border: Border(top: BorderSide(color: AppTheme.outlineDark, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(102),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Total price
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total estimé',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppTheme.onSurfaceMuted,
                ),
              ),
              Text(
                '${_totalPrice.toStringAsFixed(0)} TND',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.accentLight,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _onProceedToPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              child: Text(
                'Procéder au Paiement',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmittingOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withAlpha(153),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  color: AppTheme.primary,
                  strokeWidth: 3,
                ),
                const SizedBox(height: 16),
                Text(
                  'Traitement du paiement...',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppTheme.onSurfaceDark,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Reusable form section wrapper
class _FormSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _FormSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineDark, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primary, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.onSurfaceDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

// Payment success dialog
class _PaymentSuccessDialog extends StatefulWidget {
  final double totalPrice;
  final VoidCallback onDone;

  const _PaymentSuccessDialog({required this.totalPrice, required this.onDone});

  @override
  State<_PaymentSuccessDialog> createState() => _PaymentSuccessDialogState();
}

class _PaymentSuccessDialogState extends State<_PaymentSuccessDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scale = Tween<double>(
      begin: 0.6,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: Dialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: _scale,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppTheme.success.withAlpha(38),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.success, width: 2),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: AppTheme.success,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Paiement Réussi !',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.onSurfaceDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Votre réservation a été confirmée.\nUn SMS de confirmation vous sera envoyé.',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppTheme.onSurfaceMuted,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.success.withAlpha(26),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.success.withAlpha(77)),
                ),
                child: Text(
                  '${widget.totalPrice.toStringAsFixed(0)} TND — PAYÉ',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.success,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: widget.onDone,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  child: Text(
                    'Retour à l\'accueil',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
