import 'package:flutter/material.dart';

import '../models/department.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/design.dart';

/// The hero carousel.
///
/// It carries the live departments rather than invented promotions: there is no
/// promotions table, and a banner claiming "-40 % this week" would be a lie the
/// moment a tester read it. Each slide is real — a department that exists, its
/// own tagline, its own accent — so the carousel cannot go stale.
///
/// No autoplay: an always-running animation is exactly what the performance
/// brief rules out on mid-range Android, and it steals taps from whatever the
/// customer is reading.
class PromoCarousel extends StatefulWidget {
  const PromoCarousel({
    super.key,
    required this.departments,
    required this.onOpen,
    this.height = 176,
  });

  final List<SupremeDepartment> departments;
  final ValueChanged<SupremeDepartment> onOpen;
  final double height;

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  final PageController _controller = PageController(viewportFraction: 1);
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.departments.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: <Widget>[
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.departments.length,
            onPageChanged: (int index) => setState(() => _index = index),
            itemBuilder: (BuildContext context, int index) {
              final SupremeDepartment department = widget.departments[index];
              return _Slide(
                department: department,
                onTap: () => widget.onOpen(department),
              );
            },
          ),
        ),
        const SizedBox(height: Gaps.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List<Widget>.generate(widget.departments.length, (int index) {
            final bool active = index == _index;
            return AnimatedContainer(
              duration: Motion.base,
              curve: Motion.curve,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 5,
              width: active ? 22 : 6,
              decoration: BoxDecoration(
                color: active ? AppColors.gold : AppColors.line,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.department, required this.onTap});

  final SupremeDepartment department;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${department.shortName}: ${department.tagline}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: Corners.heroRadius,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[AppColors.navy, AppColors.navyDeep],
            ),
            boxShadow: Shadows.lifted,
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: <Widget>[
              // Accent wash — the department's colour, low and to the right.
              Positioned(
                right: -30,
                bottom: -40,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: department.accent.withValues(alpha: 0.16),
                  ),
                ),
              ),
              Positioned(
                right: 16,
                top: 22,
                child: Icon(
                  department.icon,
                  size: 76,
                  color: AppColors.white.withValues(alpha: 0.13),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          department.tagline.toUpperCase(),
                          style: AppText.overline.copyWith(
                            color: AppColors.gold,
                            fontSize: 9.5,
                          ),
                        ),
                        const SizedBox(height: Gaps.sm),
                        SizedBox(
                          width: 210,
                          child: Text(
                            department.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.serifDisplay.copyWith(
                              fontSize: 25,
                              height: 1.15,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.gold,
                            borderRadius: BorderRadius.circular(Corners.chip),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                'Shop now',
                                style: AppText.caption.copyWith(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 13,
                                color: AppColors.navy,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
