import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/auth_service.dart';
import '../services/cloudinary_service.dart';
import '../theme/heer_theme.dart';
import '../utils/formatters.dart';

class AdminColors {
  static const Color cream = HeerColors.warmCream;
  static const Color blushPink = HeerColors.dustyRose;
  static const Color softBlush = HeerColors.blushPink;
  static const Color mocha = HeerColors.darkMocha;
  static const Color mutedBrown = HeerColors.mutedBrown;
  static const Color golden = HeerColors.elegantGold;
  static const Color softBeige = HeerColors.softBeige;
  static const Color softRoseBorder = HeerColors.softRoseBorder;
  static const Color white = HeerColors.white;
  static const Color green = HeerColors.success;
  static const Color red = HeerColors.destructive;
  static const Color orange = HeerColors.warning;
  static const Color blue = HeerColors.info;
}

/// Curated modest, culturally appropriate salon photographs bundled with the app
/// for optional selection alongside Firebase Storage uploads.
class AdminAssets {
  static const List<String> images = [
    // Hair Services
    'assets/images/hair_cut.jpg',
    'assets/images/hair_styling.jpg',
    'assets/images/hair_bridal_waves.jpg',
    'assets/images/hair_blow_dry.jpg',
    'assets/images/hair_curling.jpg',
    'assets/images/hair_straightening.jpg',
    'assets/images/hair_coloring.jpg',
    // Makeup Services
    'assets/images/makeup_bridal.jpg',
    'assets/images/makeup_party.jpg',
    'assets/images/makeup_engagement.jpg',
    'assets/images/makeup_nikkah.jpg',
    'assets/images/makeup_reception.jpg',
    'assets/images/makeup_eye.jpg',
    // Threading & Eyebrow Services
    'assets/images/threading_eyebrows.jpg',
    'assets/images/threading_facial.jpg',
    'assets/images/threading_precision.jpg',
    // Waxing Services
    'assets/images/waxing_pot.jpg',
    'assets/images/waxing_strips.jpg',
    'assets/images/waxing_salon.jpg',
    // Skin Care
    'assets/images/facial_treatment.jpg',
    'assets/images/facial_hydrafacial.jpg',
    'assets/images/facial_gold.jpg',
    'assets/images/facial_mask.jpg',
    'assets/images/facial_scrub.jpg',
    // Mehndi
    'assets/images/mehndi_bridal.jpg',
    'assets/images/mehndi_arabic.jpg',
    'assets/images/mehndi_traditional.jpg',
    'assets/images/mehndi_feet.jpg',
    // Hands & Feet Care
    'assets/images/nails_manicure.jpg',
    'assets/images/nails_pedicure.jpg',
    'assets/images/nails_french_manicure.jpg',
    'assets/images/nails_art.jpg',
    // Salon Interior
    'assets/images/salon_lounge.jpg',
    'assets/images/salon_interior.png',
  ];
}

class AdminUi {
  AdminUi._();

  static AppBar appBar(
    String title, {
    List<Widget>? actions,
    PreferredSizeWidget? bottom,
  }) {
    return AppBar(
      title: Text(
        title,
        style: const TextStyle(
          color: AdminColors.mocha,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: AdminColors.cream,
      elevation: 0,
      iconTheme: const IconThemeData(color: AdminColors.mocha),
      actions: actions,
      bottom: bottom,
    );
  }

  static Widget fab(String label, IconData icon, VoidCallback onPressed) {
    return FloatingActionButton.extended(
      onPressed: onPressed,
      backgroundColor: AdminColors.blushPink,
      foregroundColor: Colors.white,
      icon: Icon(icon),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  static void snack(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AdminColors.red : AdminColors.mocha,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'completed':
      case 'active':
      case 'approved':
      case 'confirmed':
      case 'available':
      case 'reviewed':
        return AdminColors.green;
      case 'pending':
      case 'partially paid':
      case 'unread':
        return AdminColors.orange;
      case 'upcoming':
        return AdminColors.blue;
      case 'refunded':
        return AdminColors.golden;
      default:
        return AdminColors.red;
    }
  }

  static Widget card({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(14),
    EdgeInsetsGeometry margin = const EdgeInsets.only(bottom: 12),
    VoidCallback? onTap,
  }) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.softBeige),
        boxShadow: [
          BoxShadow(
            color: AdminColors.mocha.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }

  static Widget statusChip(String status) {
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  static Widget sectionTitle(String text, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AdminColors.mocha,
              ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  static Widget statCard({
    required IconData icon,
    required String label,
    required String value,
    Color color = AdminColors.blushPink,
    VoidCallback? onTap,
  }) {
    return card(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AdminColors.mocha,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AdminColors.mocha.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }

  static Widget statRow(Widget a, Widget b) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: a),
          const SizedBox(width: 12),
          Expanded(child: b),
        ],
      ),
    );
  }

  static Widget infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AdminColors.golden),
          const SizedBox(width: 10),
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: AdminColors.mocha.withValues(alpha: 0.7),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AdminColors.mocha,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget emptyState(
    String message, {
    IconData icon = Icons.inbox_outlined,
    String? subtitle,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AdminColors.softBeige.withValues(alpha: 0.45),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AdminColors.golden.withValues(alpha: 0.35),
                  width: 1.4,
                ),
              ),
              child: Icon(icon, size: 34, color: AdminColors.golden),
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: AdminColors.mocha,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: AdminColors.mocha.withValues(alpha: 0.72),
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 16),
              action,
            ],
          ],
        ),
      ),
    );
  }

  static Widget thumb(String path, {double size = 56, double radius = 12}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: HeerImage(
        path,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * 3).round(),
        fallbackIcon: Icons.image_outlined,
        fallbackIconSize: size * 0.45,
      ),
    );
  }

  static Widget primaryButton(
    String label,
    VoidCallback? onPressed, {
    IconData? icon,
    Color color = AdminColors.blushPink,
  }) {
    final ButtonStyle style;
    if (color == AdminColors.blushPink) {
      style = HeerButtons.primary(height: 50, radius: 14);
    } else if (color == AdminColors.golden) {
      style = HeerButtons.secondary(height: 50, radius: 14);
    } else if (color == AdminColors.red) {
      style = HeerButtons.destructive(height: 50, radius: 14);
    } else {
      style = ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AdminColors.softBeige,
        disabledForegroundColor: AdminColors.mutedBrown,
        minimumSize: const Size(0, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      );
    }
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: icon == null
          ? ElevatedButton(
              onPressed: onPressed,
              style: style,
              child: Text(
                label,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            )
          : ElevatedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 20),
              label: Text(
                label,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              style: style,
            ),
    );
  }

  static Widget smallButton(
    String label,
    VoidCallback onPressed, {
    Color color = AdminColors.blushPink,
    bool outlined = false,
  }) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
    final foregroundOnSolid =
        color == AdminColors.golden ? AdminColors.mocha : Colors.white;
    if (outlined) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor:
              color == AdminColors.golden ? AdminColors.mocha : color,
          side: BorderSide(color: color, width: 1.3),
          backgroundColor: Colors.white,
          shape: shape,
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
        ),
      );
    }
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: foregroundOnSolid,
        disabledBackgroundColor: AdminColors.softBeige,
        disabledForegroundColor: AdminColors.mutedBrown,
        elevation: 0,
        shape: shape,
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
    );
  }

  static InputDecoration inputDecoration(
    String label, {
    IconData? icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label.isEmpty ? null : label,
      hintText: hint,
      labelStyle: const TextStyle(color: AdminColors.mocha),
      prefixIcon: icon == null ? null : Icon(icon, color: AdminColors.golden),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AdminColors.softBeige),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AdminColors.softBeige),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AdminColors.blushPink, width: 1.6),
      ),
    );
  }

  static String? validateRequired(String? v) =>
      (v == null || v.trim().isEmpty) ? 'This field is required' : null;

  static String? validateNumber(String? v) {
    if (v == null || v.trim().isEmpty) return 'This field is required';
    final n = int.tryParse(v.trim());
    if (n == null || n <= 0) return 'Enter a valid positive number';
    return null;
  }

  static String? validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'This field is required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    return ok ? null : 'Enter a valid email address';
  }

  static Widget field(
    TextEditingController controller,
    String label, {
    IconData? icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
    bool obscure = false,
    String? hint,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: obscure ? 1 : maxLines,
        obscureText: obscure,
        readOnly: readOnly,
        validator: validator,
        decoration: inputDecoration(label, icon: icon, hint: hint),
      ),
    );
  }

  static Widget dropdown<T>({
    required T? value,
    required List<T> items,
    required String label,
    required ValueChanged<T?> onChanged,
    String Function(T)? itemLabel,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InputDecorator(
        decoration: inputDecoration(label, icon: icon),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            isDense: true,
            dropdownColor: Colors.white,
            items: items
                .map(
                  (e) => DropdownMenuItem<T>(
                    value: e,
                    child: Text(
                      itemLabel != null ? itemLabel(e) : e.toString(),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  static Widget searchBar(String hint, ValueChanged<String> onChanged) {
    final base = inputDecoration('', icon: Icons.search);
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: base.prefixIcon,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: base.border,
        enabledBorder: base.enabledBorder,
        focusedBorder: base.focusedBorder,
      ),
    );
  }

  static Widget filterChips(
    List<String> options,
    String selected,
    ValueChanged<String> onSelected,
  ) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final o = options[i];
          final isSel = o == selected;
          return ChoiceChip(
            label: Text(o),
            selected: isSel,
            onSelected: (_) => onSelected(o),
            selectedColor: AdminColors.blushPink,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: isSel ? AdminColors.blushPink : AdminColors.softRoseBorder,
              width: 1.2,
            ),
            labelStyle: TextStyle(
              color: isSel ? Colors.white : AdminColors.mocha,
              fontWeight: FontWeight.w700,
            ),
            showCheckmark: false,
          );
        },
      ),
    );
  }

  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Confirm',
    bool danger = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AdminColors.cream,
        title: Text(
          title,
          style: const TextStyle(
            color: AdminColors.mocha,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(message, style: const TextStyle(color: AdminColors.mocha)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AdminColors.mocha,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: danger
                ? HeerButtons.destructive(height: 44, radius: 10)
                : HeerButtons.primary(height: 44, radius: 10),
            child: Text(confirmText),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  static Future<bool> formDialog(
    BuildContext context, {
    required String title,
    required GlobalKey<FormState> formKey,
    required Widget Function(StateSetter setState) fields,
    String confirmText = 'Save',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AdminColors.cream,
          title: Text(
            title,
            style: const TextStyle(
              color: AdminColors.mocha,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: fields(setState),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: AdminColors.mocha,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
              },
              style: HeerButtons.primary(height: 44, radius: 10),
              child: Text(confirmText),
            ),
          ],
        ),
      ),
    );
    return result ?? false;
  }

  static Future<bool> changePasswordDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final current = TextEditingController();
    final next = TextEditingController();
    final confirm = TextEditingController();

    final ok = await formDialog(
      context,
      title: 'Change Password',
      formKey: formKey,
      confirmText: 'Update',
      fields: (setState) => Column(
        children: [
          field(
            current,
            'Current password',
            icon: Icons.lock_outline,
            obscure: true,
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Enter your current password' : null,
          ),
          field(
            next,
            'New password',
            icon: Icons.lock_reset,
            obscure: true,
            validator: (v) => (v == null || v.length < 6)
                ? 'Use at least 6 characters'
                : null,
          ),
          field(
            confirm,
            'Confirm new password',
            icon: Icons.lock_reset,
            obscure: true,
            validator: (v) => v == next.text ? null : 'Passwords do not match',
          ),
        ],
      ),
    );
    if (!ok) {
      current.dispose();
      next.dispose();
      confirm.dispose();
      return false;
    }

    final res = await AuthService.instance.changePassword(
      currentPassword: current.text,
      newPassword: next.text,
    );
    current.dispose();
    next.dispose();
    confirm.dispose();
    if (!context.mounted) return res.success;
    if (!res.success) {
      snack(context, res.errorMessage ?? 'Could not update password', isError: true);
      return false;
    }
    return true;
  }

  static Future<DateTime?> pickDate(
    BuildContext context,
    DateTime initial, {
    DateTime? first,
    DateTime? last,
  }) {
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first ?? DateTime(2024),
      lastDate: last ?? DateTime(2030),
    );
  }

  static Future<String?> pickTime(BuildContext context, String current) async {
    final t = await showTimePicker(
      context: context,
      initialTime: HeerFormatters.parseTime(current),
    );
    if (t == null) return null;
    return HeerFormatters.formatTime(t);
  }
}

/// Thumbnail + curated library selector + Cloudinary device uploader.
class AdminImagePicker extends StatefulWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final String storageFolder;

  const AdminImagePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.storageFolder = 'salon_media',
  });

  @override
  State<AdminImagePicker> createState() => _AdminImagePickerState();
}

class _AdminImagePickerState extends State<AdminImagePicker> {
  bool _uploading = false;
  Uint8List? _previewBytes;
  String? _errorMessage;

  Future<void> _uploadFromDevice(BuildContext context) async {
    if (_uploading) return;
    final previousValue = widget.value;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final safeName = picked.name.trim().isNotEmpty
          ? picked.name.trim()
          : picked.path.replaceAll('\\', '/').split('/').last;
      if (!mounted) return;
      setState(() {
        _uploading = true;
        _previewBytes = bytes;
        _errorMessage = null;
      });
      final url = await CloudinaryService.instance.uploadImageBytes(
        bytes: bytes,
        folder: widget.storageFolder,
        fileName: safeName.isEmpty ? 'image.jpg' : safeName,
        mimeType: picked.mimeType,
      );
      if (!mounted || !context.mounted) return;
      setState(() {
        _uploading = false;
        _previewBytes = null;
        _errorMessage = null;
      });
      widget.onChanged(url);
      AdminUi.snack(context, 'Image uploaded successfully.');
    } catch (e, stack) {
      debugPrint('AdminImagePicker upload error: $e\n$stack');
      if (!mounted || !context.mounted) return;
      final message = CloudinaryService.describeError(e);
      setState(() {
        _uploading = false;
        _previewBytes = null;
        _errorMessage = message;
      });
      // Keep previously selected image intact on failure.
      if (widget.value != previousValue) {
        widget.onChanged(previousValue);
      }
      AdminUi.snack(context, message, isError: true);
    }
  }

  Future<void> _openLibrary(BuildContext context) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AdminColors.cream,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose Curated Salon Photograph',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AdminColors.mocha,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Professional, modest, culturally appropriate salon photography',
                style: TextStyle(
                  fontSize: 12,
                  color: AdminColors.mocha.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: AdminAssets.images.length,
                  itemBuilder: (context, i) {
                    final path = AdminAssets.images[i];
                    final selected = path == widget.value;
                    return GestureDetector(
                      onTap: () => Navigator.pop(ctx, path),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? AdminColors.blushPink
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: HeerImage(
                            path,
                            fit: BoxFit.cover,
                            cacheWidth: 240,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) widget.onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final label = _uploading
        ? 'Uploading image...'
        : widget.value.contains('res.cloudinary.com')
            ? 'Cloudinary image'
            : widget.value.startsWith('http')
                ? 'Uploaded image'
                : (widget.value.isEmpty
                    ? 'No image selected'
                    : widget.value.split('/').last);
    final preview = _previewBytes != null
        ? ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.memory(
              _previewBytes!,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => AdminUi.thumb(widget.value, size: 56),
            ),
          )
        : AdminUi.thumb(widget.value, size: 56);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              preview,
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AdminColors.mocha,
                    fontSize: 12.5,
                  ),
                ),
              ),
              OutlinedButton(
                onPressed: _uploading ? null : () => _openLibrary(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AdminColors.mocha,
                  side: const BorderSide(color: AdminColors.golden),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: const Text('Library', style: TextStyle(fontSize: 12)),
              ),
              const SizedBox(width: 6),
              ElevatedButton(
                onPressed: _uploading ? null : () => _uploadFromDevice(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.blushPink,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AdminColors.softBeige,
                  disabledForegroundColor: AdminColors.mutedBrown,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  elevation: 0,
                ),
                child: _uploading
                    ? const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 13,
                            height: 13,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AdminColors.mocha,
                            ),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Uploading...',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      )
                    : const Text('Upload', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          if (_uploading) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: const LinearProgressIndicator(
                minHeight: 4,
                backgroundColor: AdminColors.softBeige,
                color: AdminColors.blushPink,
              ),
            ),
          ],
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AdminColors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AdminColors.red.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                _errorMessage!,
                style: const TextStyle(
                  color: AdminColors.red,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Simple vertical bar chart.
class AdminBarChart extends StatelessWidget {
  final List<MapEntry<String, int>> data;
  final double height;

  const AdminBarChart({super.key, required this.data, this.height = 140});

  @override
  Widget build(BuildContext context) {
    final maxValue = data.fold<int>(0, (m, e) => e.value > m ? e.value : m);
    return SizedBox(
      height: height + 34,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.map((e) {
          final ratio = maxValue == 0 ? 0.0 : e.value / maxValue;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: (height * ratio).clamp(3.0, height),
                    decoration: BoxDecoration(
                      color: e.value == 0
                          ? AdminColors.softBeige
                          : AdminColors.blushPink,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(6)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      e.key,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AdminColors.mocha,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Horizontal labelled bars.
class AdminHBars extends StatelessWidget {
  final Map<String, int> data;
  final Color color;

  const AdminHBars({
    super.key,
    required this.data,
    this.color = AdminColors.golden,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(8),
        child: Text(
          'No data for this period',
          style: TextStyle(color: AdminColors.mocha),
        ),
      );
    }
    final entries = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxValue = entries.first.value == 0 ? 1 : entries.first.value;
    return Column(
      children: entries.map((e) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      e.key,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AdminColors.mocha,
                      ),
                    ),
                  ),
                  Text(
                    HeerFormatters.formatPrice(e.value),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AdminColors.mocha,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: e.value / maxValue,
                  minHeight: 8,
                  backgroundColor: AdminColors.softBeige,
                  color: color,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
