import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/medicine_model.dart';
// lib/presentation/widgets/custom_text_field.dart


class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;
  final void Function(String)? onChanged;
  final TextInputAction textInputAction;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      maxLines: maxLines,
      readOnly: readOnly,
      onTap: onTap,
      onChanged: onChanged,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: const Color(AppColors.textHint), size: 20)
            : null,
        suffixIcon: suffixIcon,
      ),
    );
  }
}

// ─── Loading Button ──────────────────────────────────────────────────────────

// lib/presentation/widgets/loading_button.dart


class LoadingButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;
  final String label;
  final IconData? icon;
  final Color? backgroundColor;

  const LoadingButton({
    super.key,
    required this.onPressed,
    required this.isLoading,
    required this.label,
    this.icon,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.primary,
          disabledBackgroundColor:
              (backgroundColor ?? Theme.of(context).colorScheme.primary).withValues(alpha: 0.6),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(label),
                ],
              ),
      ),
    );
  }
}

// ─── Status Badge ────────────────────────────────────────────────────────────

// lib/presentation/widgets/status_badge.dart


class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final config = _getConfig(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: config['bg'] as Color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: (config['text'] as Color).withValues(alpha: 0.3)),
      ),
      child: Text(
        config['label'] as String,
        style: TextStyle(
          color: config['text'] as Color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Map<String, dynamic> _getConfig(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return {
          'label': 'Pending',
          'bg': const Color(0xFFFFF8E1),
          'text': const Color(0xFFF57F17),
        };
      case 'confirmed':
        return {
          'label': 'Confirmed',
          'bg': const Color(0xFFE3F2FD),
          'text': const Color(0xFF1565C0),
        };
      case 'ready':
        return {
          'label': 'Ready',
          'bg': const Color(0xFFE8F5E9),
          'text': const Color(0xFF2E7D32),
        };
      case 'completed':
        return {
          'label': 'Completed',
          'bg': const Color(0xFFE8F5E9),
          'text': const Color(0xFF1B5E20),
        };
      case 'cancelled':
        return {
          'label': 'Cancelled',
          'bg': const Color(0xFFFFEBEE),
          'text': const Color(0xFFC62828),
        };
      case 'expired':
        return {
          'label': 'Expired',
          'bg': const Color(0xFFF3E5F5),
          'text': const Color(0xFF6A1B9A),
        };
      case 'approved':
        return {
          'label': 'Approved',
          'bg': const Color(0xFFE8F5E9),
          'text': const Color(0xFF2E7D32),
        };
      case 'rejected':
        return {
          'label': 'Rejected',
          'bg': const Color(0xFFFFEBEE),
          'text': const Color(0xFFC62828),
        };
      case 'suspended':
        return {
          'label': 'Suspended',
          'bg': const Color(0xFFFCE4EC),
          'text': const Color(0xFFAD1457),
        };
      default:
        return {
          'label': status,
          'bg': const Color(0xFFF5F5F5),
          'text': const Color(0xFF616161),
        };
    }
  }
}

// ─── Medicine Card ────────────────────────────────────────────────────────────

// lib/presentation/widgets/medicine_card.dart


class MedicineCard extends StatelessWidget {
  final MedicineModel medicine;
  final VoidCallback? onTap;
  final VoidCallback? onReserve;
  final bool showPharmacyInfo;
  final double? distanceKm;

  const MedicineCard({
    super.key,
    required this.medicine,
    this.onTap,
    this.onReserve,
    this.showPharmacyInfo = true,
    this.distanceKm,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFECEFF1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Medicine icon
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.medication_rounded,
                      color: Color(AppColors.primaryBlue),
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          medicine.medicineName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(AppColors.textPrimary),
                          ),
                        ),
                        if (medicine.genericName.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            medicine.genericName,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(AppColors.textSecondary),
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8EAF6),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            medicine.category,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF3949AB),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Rs. ${medicine.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(AppColors.primaryBlue),
                        ),
                      ),
                      const SizedBox(height: 4),
                      _buildStockBadge(),
                    ],
                  ),
                ],
              ),

              if (showPharmacyInfo) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.local_pharmacy_outlined,
                      size: 15,
                      color: Color(AppColors.textSecondary),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        medicine.pharmacyName,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(AppColors.textSecondary),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (distanceKm != null) ...[
                      const Icon(Icons.near_me_rounded, size: 13, color: Color(AppColors.accent)),
                      const SizedBox(width: 4),
                      Text(
                        '${distanceKm!.toStringAsFixed(1)} km',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(AppColors.accent),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: Color(AppColors.textHint),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        medicine.pharmacyAddress,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(AppColors.textHint),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],

              if (onReserve != null && medicine.inStock) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onReserve,
                    icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                    label: const Text('Reserve'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStockBadge() {
    if (medicine.isOutOfStock) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'Out of Stock',
          style: TextStyle(
            fontSize: 11,
            color: Color(AppColors.error),
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }
    if (medicine.isLowStock) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'Low: ${medicine.stock}',
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFFF57F17),
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Stock: ${medicine.stock}',
        style: const TextStyle(
          fontSize: 11,
          color: Color(AppColors.success),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
