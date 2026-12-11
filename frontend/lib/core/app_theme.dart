import 'package:flutter/material.dart';

extension AppThemeColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get pageBg => isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
  Color get surfaceBg => isDark ? const Color(0xFF1E293B) : Colors.white;
  Color get subtleBg => isDark ? const Color(0xFF283548) : const Color(0xFFF1F5F9);
  Color get inputBg => isDark ? const Color(0xFF1E293B) : const Color(0xFFF7FAFC);
  Color get borderCol => isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
  Color get textPrimary => isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  Color get primaryCol => isDark ? const Color(0xFF60A5FA) : const Color(0xFF1E3A8A);
  Color get softPrimaryBg => isDark ? const Color(0xFF1E3A8A).withValues(alpha: 0.35) : const Color(0xFFEFF6FF);
  Color get hoverTint => isDark
      ? Colors.white.withValues(alpha: 0.09)
      : const Color(0xFF1E3A8A).withValues(alpha: 0.08);
  Color get splashTint => isDark
      ? Colors.white.withValues(alpha: 0.16)
      : const Color(0xFF1E3A8A).withValues(alpha: 0.14);
}

/// Wrapper interaktif universal yang memberi efek hover + ripple klik pada kartu atau tombol kustom.
class HoverTapBox extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;
  final Color? color;
  final Gradient? gradient;
  final BoxBorder? border;
  final EdgeInsetsGeometry? padding;
  final List<BoxShadow>? boxShadow;

  const HoverTapBox({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.color,
    this.gradient,
    this.border,
    this.padding,
    this.boxShadow,
  });

  @override
  State<HoverTapBox> createState() => _HoverTapBoxState();
}

class _HoverTapBoxState extends State<HoverTapBox> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final defaultBorder = widget.border ?? Border.all(color: context.borderCol);
    final activeBorder = _hovered && widget.onTap != null
        ? Border.all(
            color: context.primaryCol.withValues(alpha: isDark ? 0.75 : 0.55),
            width: 1.4,
          )
        : defaultBorder;

    return MouseRegion(
      cursor: widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) {
        if (!_hovered) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (_hovered) setState(() => _hovered = false);
      },
      child: Container(
        decoration: BoxDecoration(
          color: widget.gradient == null ? (widget.color ?? context.surfaceBg) : null,
          gradient: widget.gradient,
          borderRadius: widget.borderRadius,
          border: widget.gradient == null ? activeBorder : null,
          boxShadow: _hovered && widget.onTap != null
              ? [
                  BoxShadow(
                    color: context.primaryCol.withValues(alpha: isDark ? 0.22 : 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : widget.boxShadow,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: widget.borderRadius,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: widget.borderRadius,
            hoverColor: context.hoverTint,
            splashColor: context.splashTint,
            highlightColor: context.hoverTint,
            child: Padding(
              padding: widget.padding ?? EdgeInsets.zero,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
