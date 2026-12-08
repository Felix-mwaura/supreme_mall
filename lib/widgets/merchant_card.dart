import 'package:flutter/material.dart';

import '../models/catalogue.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/design.dart';

/// The "Verified" mark.
///
/// It is not invented: `CatalogueRepository.merchants` only ever returns
/// businesses whose `status` is `approved`, so every merchant on screen has been
/// through review. The badge states that fact rather than adding a new one.
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: AppColors.emeraldSoft,
        borderRadius: BorderRadius.circular(Corners.chip),
        border: Border.all(color: const Color(0x3327AE60)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.verified_rounded, size: 11, color: AppColors.emerald),
          const SizedBox(width: 3),
          Text(
            'Verified',
            style: AppText.caption.copyWith(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              height: 1.1,
              color: const Color(0xFF1E7D46),
            ),
          ),
        ],
      ),
    );
  }
}

/// A merchant tile for the horizontal "Featured shops" strip.
///
/// The monogram is generated from the shop name because no merchant has a logo
/// yet — merchants upload their own when the upload path ships, at which point
/// this falls back to the same layout with an image behind it.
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
      label: '${merchant.name}, verified shop${merchant.area.isEmpty ? '' : ' in ${merchant.area}'}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Container(
            width: width,
            padding: const EdgeInsets.all(12),
            decoration: lightCard(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: <Color>[AppColors.navy, AppColors.navyDeep],
                        ),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Text(
                        _initial,
                        style: AppText.serifTitle.copyWith(
                          fontSize: 19,
                          height: 1,
                          color: AppColors.white,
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
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 3),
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
                  style: AppText.caption.copyWith(fontSize: 11, color: AppColors.slate),
                ),
                if (merchant.departmentNames.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    merchant.departmentsLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(
                      fontSize: 10.5,
                      color: AppColors.charcoal,
                    ),
                  ),
                ],
              ],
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
    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: lightCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              _Block(width: 42, height: 42, radius: 13),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _Block(width: double.infinity, height: 11),
                    const SizedBox(height: 6),
                    _Block(width: 60, height: 9),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _Block(width: 90, height: 9),
          const SizedBox(height: 5),
          _Block(width: 120, height: 9),
        ],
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
        color: AppColors.line,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
