import 'package:flutter/material.dart';

import '../models/catalogue.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/design.dart';

/// Image area shared by product cards and the product page.
///
/// Merchants cannot upload photos yet (that arrives with the merchant
/// dashboard), so most listings have no `image_url`. Rather than a broken
/// image, a listing without a photo gets a department-tinted panel with its
/// category glyph. Remote images fade in, keep their box while loading, and
/// fall back to the same panel if they fail — so the grid never jumps.
class CatalogueImage extends StatelessWidget {
  const CatalogueImage({
    super.key,
    required this.product,
    required this.accent,
    this.icon = Icons.shopping_bag_outlined,
    this.borderRadius = 16,
    this.onDark = false,
    this.fill = false,
  });

  final CatalogueProduct product;
  final Color accent;
  final IconData icon;
  final double borderRadius;

  /// Kept for call sites written for the navy canvas. Every surface is cream
  /// now, so this only deepens the placeholder wash slightly.
  final bool onDark;

  /// Fill the parent's constraints instead of forcing a square. Grid cards use
  /// this so the photo can share the tile with the footer instead of dictating
  /// a fixed height (which is what left dead space under every product).
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final Widget image = product.imageUrl == null
        ? _Placeholder(accent: accent, icon: icon, onDark: onDark, label: product.name)
            : Image.network(
                product.imageUrl!,
                fit: BoxFit.cover,
                // Keep the placeholder visible until the bytes arrive, then
                // fade — no layout shift, no flash of empty box.
                frameBuilder: (
                  BuildContext context,
                  Widget child,
                  int? frame,
                  bool wasSynchronouslyLoaded,
                ) {
                  if (wasSynchronouslyLoaded || frame != null) {
                    return _FadeIn(child: child);
                  }
                  return _Placeholder(
                    accent: accent,
                    icon: icon,
                    onDark: onDark,
                    label: product.name,
                  );
                },
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stack,
                ) => _Placeholder(
                  accent: accent,
                  icon: icon,
                  onDark: onDark,
                  label: product.name,
                ),
              );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: fill
          ? SizedBox.expand(child: image)
          : AspectRatio(aspectRatio: 1, child: image),
    );
  }
}

/// A designed placeholder, not a broken-image box.
///
/// Merchants cannot upload photos yet (that arrives with the merchant
/// dashboard), so most listings have no `image_url`. Each listing therefore
/// gets a composed panel: a soft accent wash, a large tinted monogram taken
/// from the product name, and the category glyph as a watermark. It reads as
/// deliberate art direction rather than as something that failed to load, and
/// it costs one [DecoratedBox] and two text glyphs — no network, no blur.
class _Placeholder extends StatelessWidget {
  const _Placeholder({
    required this.accent,
    required this.icon,
    this.onDark = false,
    this.label = '',
  });

  /// Still passed by every call site and still part of the card's contract; the
  /// panel itself is now tone-neutral, so this only documents provenance.
  final Color accent;
  final IconData icon;
  final bool onDark;
  final String label;

  /// First letter of the name, so "Fresh Bananas" gives F. Falls back to the
  /// brand initial when a listing has no usable name.
  String get _initial {
    final String trimmed = label.trim();
    return trimmed.isEmpty ? 'S' : trimmed.substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    // One cream panel for every surface. Identity comes from the glyph and the
    // monogram rather than from a second colour: the four-tone department wash
    // this replaced is what left blue and washed-gold panels on an emerald app.
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: onDark
                  ? const <Color>[AppColors.brandCreamSunk, AppColors.brandCream]
                  : const <Color>[AppColors.brandCream, AppColors.brandCreamSunk],
            ),
          ),
        ),
        // Category glyph, oversized and almost invisible — a watermark, not an icon.
        Positioned(
          right: -14,
          bottom: -18,
          child: Icon(icon, size: 76, color: AppColors.emeraldTintSoft),
        ),
        Center(
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.goldEdge),
              boxShadow: Shadows.resting,
            ),
            child: Text(
              _initial,
              style: const TextStyle(
                fontFamily: AppText.sans,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                height: 1,
                color: AppColors.brandEmerald,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Fades a freshly decoded image in exactly once.
///
/// `AnimatedOpacity` on its own would render at 1 immediately; the first frame
/// is drawn transparent and the state then flips, so the fade actually happens.
class _FadeIn extends StatefulWidget {
  const _FadeIn({required this.child});

  final Widget child;

  @override
  State<_FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<_FadeIn> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (mounted) {
        setState(() => _visible = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      child: widget.child,
    );
  }
}
