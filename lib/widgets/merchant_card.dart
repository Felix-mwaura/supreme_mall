import 'package:flutter/material.dart';

import '../models/catalogue.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/design.dart';
import 'supreme_glass.dart';

/// The "Verified" mark.
///
/// It is not invented: `CatalogueRepository.merchants` only ever returns
/// businesses whose `status` is `approved`, so every merchant on screen has been
/// through review. The badge states that fact rather than adding a new one.
///
/// Gold fill with charcoal ink, per the approved mockup: a filled pill reads as
/// trust, whereas a small grey check plus a word reads as metadata.
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: goldFill,
        borderRadius: BorderRadius.circular(Corners.chip),
        border: Border.all(color: AppColors.glassEdgeTop),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.verified_rounded,
            size: 12,
            color: AppColors.brandCharcoal,
          ),
          const SizedBox(width: 3),
          Text(
            'Verified',
            style: AppText.caption.copyWith(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              height: 1.1,
              color: AppColors.brandCharcoal,
            ),
          ),
        ],
      ),
    );
  }
}

/// A merchant tile for the horizontal "Popular near you" strip.
///
/// Supreme Liquid Glass with an emerald identity strip down the inside edge: the
/// strip is what tells two adjacent tiles apart at a glance without giving every
/// merchant a different hue. The monogram is generated from the shop name
/// because no merchant has a logo or photo column yet — merchants upload their
/// own when the upload path ships, at which point this keeps the same layout with
/// an image behind it.
class MerchantCard extends StatelessWidget {
  const MerchantCard({
    super.key,
    required this.merchant,
    required this.onTap,
    this.width = 208,
  });

  final MerchantSummary merchant;
  final VoidCallback onTap;
  final double width;

  String get _initial {
    final String name = merchant.name.trim();
    return name.isEmpty ? 'S' : name.substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label:
          '${merchant.name}, verified shop${merchant.area.isEmpty ? '' : ' in ${merchant.area}'}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: SizedBox(
            width: width,
            child: SupremeGlassCard(
              radius: Corners.card,
              tone: GlassTone.cream,
              borderColor: AppColors.goldEdge,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // The identity strip. Inside the card — the reflections still
                  // run over it — and never wider than 5 dp, so it decorates
                  // without competing with the name.
                  Container(
                    width: 5,
                    decoration: const BoxDecoration(gradient: emeraldHero),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(11, 12, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  gradient: emeraldHero,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.glassEdgeTop,
                                  ),
                                ),
                                child: Text(
                                  _initial,
                                  style: AppText.cardTitle.copyWith(
                                    fontSize: 18,
                                    height: 1,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.onEmerald,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      merchant.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.bodyTight.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.brandCharcoal,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const VerifiedBadge(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            merchant.area.isEmpty ? 'Nyeri' : merchant.area,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption.copyWith(
                              fontSize: 11,
                              color: AppColors.brandInkMuted,
                            ),
                          ),
                          if (merchant.departmentNames.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 4),
                            Text(
                              merchant.departmentsLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.caption.copyWith(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.goldInk,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Placeholder with the same footprint, shown while the merchant list loads.
class MerchantCardSkeleton extends StatelessWidget {
  const MerchantCardSkeleton({super.key, this.width = 208});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: SupremeGlassCard(
        radius: Corners.card,
        reflection: false,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                const _Block(width: 40, height: 40, radius: 12),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _Block(width: double.infinity, height: 11),
                      const SizedBox(height: 6),
                      const _Block(width: 60, height: 9),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const _Block(width: 90, height: 9),
            const SizedBox(height: 5),
            const _Block(width: 120, height: 9),
          ],
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.width, required this.height, this.radius = 4});

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.brandCreamSunk,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
