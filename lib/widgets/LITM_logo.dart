import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LitmBrandHeader extends StatelessWidget {
  final bool compact;
  const LitmBrandHeader({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'LIT',
            style: TextStyle(
              color: LitmTheme.crimson,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(width: 2),
          Container(
            width: 30,
            height: 26,
            decoration: BoxDecoration(
              color: LitmTheme.crimson,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'LIT',
              style: TextStyle(
                color: LitmTheme.crimson,
                fontSize: 44,
                fontWeight: FontWeight.w900,
                height: 1.0,
                letterSpacing: -1.5,
              ),
            ),
            const SizedBox(width: 3),
            Container(
              width: 52,
              height: 44,
              decoration: BoxDecoration(
                color: LitmTheme.crimson,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: const [
                  Positioned(
                    top: 6,
                    child: Icon(
                      Icons.favorite_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  Positioned(
                    bottom: 4,
                    child: Text(
                      'M',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        height: 1.0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'LOVE IS THE MESSAGE',
          style: TextStyle(
            color: LitmTheme.crimson,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.2,
          ),
        ),
      ],
    );
  }
}