import 'package:flutter/material.dart';

class BpomBadge extends StatelessWidget {
  final String golongan;
  final double size;
  final bool showLabel;

  const BpomBadge({
    super.key,
    required this.golongan,
    this.size = 20,
    this.showLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    Color fill;
    String label;
    bool isKeras = false;

    switch (golongan) {
      case 'obat_bebas':
        fill = const Color(0xFF16A34A);
        label = 'Obat Bebas';
        break;
      case 'obat_bebas_terbatas':
        fill = const Color(0xFF2563EB);
        label = 'Bebas Terbatas';
        break;
      case 'obat_keras':
      default:
        fill = const Color(0xFFDC2626);
        label = 'Obat Keras';
        isKeras = true;
        break;
    }

    final circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black87, width: 1.6),
      ),
      alignment: Alignment.center,
      child: isKeras
          ? Text(
              'K',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w900,
                fontSize: size * 0.56,
                height: 1.0,
              ),
            )
          : null,
    );

    if (!showLabel) return circle;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: fill.withAlpha(24),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fill.withAlpha(80)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          circle,
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fill,
            ),
          ),
        ],
      ),
    );
  }
}
