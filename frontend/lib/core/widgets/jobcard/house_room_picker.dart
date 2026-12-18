import 'package:flutter/material.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class HouseRoomItem {
  final String keyId;
  final String label;
  final IconData icon;
  final int fixCount;

  const HouseRoomItem({
    required this.keyId,
    required this.label,
    required this.icon,
    required this.fixCount,
  });
}

/// Interactive house illustration with pitched roof, chimney, attic vent, and 2x2 room picker grid.
class HouseRoomPicker extends StatelessWidget {
  final List<HouseRoomItem> rooms;
  final ValueChanged<HouseRoomItem> onRoomSelected;

  const HouseRoomPicker({
    super.key,
    required this.rooms,
    required this.onRoomSelected,
  });

  static const double _eaveOverhang = 8.0;

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    final l10n = AppLocalizations.of(context)!;

    return Semantics(
      label: l10n.orTapRoom,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 60,
            child: CustomPaint(
              painter: _HouseRoofPainter(
                roofColor: jc.orange,
                chimneyColor: jc.blueprintBlue,
                eaveColor: jc.blueprintBlue,
                ventFillColor: jc.card,
                outlineColor: jc.cardBorder,
                eaveOverhang: _eaveOverhang,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _eaveOverhang),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: jc.card,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                border: Border(
                  left: BorderSide(color: jc.cardBorder, width: 1.5),
                  right: BorderSide(color: jc.cardBorder, width: 1.5),
                  bottom: BorderSide(color: jc.cardBorder, width: 1.5),
                ),
              ),
              child: Column(
                children: [
                  for (var row = 0; row < rooms.length; row += 2) ...[
                    if (row > 0) const SizedBox(height: 10),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _RoomTile(
                              room: rooms[row],
                              onTap: () => onRoomSelected(rooms[row]),
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (row + 1 < rooms.length)
                            Expanded(
                              child: _RoomTile(
                                room: rooms[row + 1],
                                onTap: () => onRoomSelected(rooms[row + 1]),
                              ),
                            )
                          else
                            const Spacer(),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomTile extends StatelessWidget {
  final HouseRoomItem room;
  final VoidCallback onTap;

  const _RoomTile({required this.room, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    final l10n = AppLocalizations.of(context)!;

    return Semantics(
      button: true,
      label: '${room.label}, ${l10n.fixesCount(room.fixCount)}',
      child: Material(
        color: jc.paper,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 82),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: jc.cardBorder.withValues(alpha: 0.45), width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: jc.orangeTint,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: jc.orange.withValues(alpha: 0.4), width: 1),
                      ),
                      child: Icon(room.icon, size: 19, color: jc.orange),
                    ),
                    Icon(Icons.arrow_forward_rounded, size: 16, color: jc.muted),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  room.label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.fixesCount(room.fixCount),
                  style: AppTheme.mono(context, fontSize: 10.5, color: jc.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HouseRoofPainter extends CustomPainter {
  final Color roofColor;
  final Color chimneyColor;
  final Color eaveColor;
  final Color ventFillColor;
  final Color outlineColor;
  final double eaveOverhang;

  _HouseRoofPainter({
    required this.roofColor,
    required this.chimneyColor,
    required this.eaveColor,
    required this.ventFillColor,
    required this.outlineColor,
    required this.eaveOverhang,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = outlineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round;

    final roofBottom = size.height - 6;
    const peakY = 6.0;
    final peakX = size.width * 0.5;

    // Grounded chimney tucked behind the right roof slope
    final chimneyLeft = size.width * 0.72;
    const chimneyWidth = 22.0;
    final chimneyRect = Rect.fromLTWH(chimneyLeft, 8, chimneyWidth, roofBottom - 8);
    canvas.drawRect(chimneyRect, Paint()..color = chimneyColor);
    canvas.drawRect(chimneyRect, stroke);

    final capRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(chimneyLeft - 3, 5, chimneyWidth + 6, 5),
      const Radius.circular(2),
    );
    canvas.drawRRect(capRect, Paint()..color = chimneyColor);
    canvas.drawRRect(capRect, stroke);

    // Pitched roof overhanging the house walls
    final roofPath = Path()
      ..moveTo(0, roofBottom)
      ..lineTo(peakX, peakY)
      ..lineTo(size.width, roofBottom)
      ..close();

    canvas.drawPath(roofPath, Paint()..color = roofColor);
    canvas.drawPath(roofPath, stroke);

    // Small circular attic vent window near the gable peak
    final ventCenter = Offset(peakX, peakY + (roofBottom - peakY) * 0.56);
    const ventR = 8.5;
    canvas.drawCircle(ventCenter, ventR, Paint()..color = ventFillColor);
    canvas.drawCircle(ventCenter, ventR, stroke);
    canvas.drawLine(
      Offset(ventCenter.dx - ventR + 2, ventCenter.dy),
      Offset(ventCenter.dx + ventR - 2, ventCenter.dy),
      stroke,
    );
    canvas.drawLine(
      Offset(ventCenter.dx, ventCenter.dy - ventR + 2),
      Offset(ventCenter.dx, ventCenter.dy + ventR - 2),
      stroke,
    );

    // Blueprint fascia beam cleanly spanning the house width under the eaves
    final fasciaRect = Rect.fromLTWH(eaveOverhang, roofBottom, size.width - eaveOverhang * 2, 6);
    canvas.drawRect(fasciaRect, Paint()..color = eaveColor);
    canvas.drawRect(fasciaRect, stroke);
  }

  @override
  bool shouldRepaint(covariant _HouseRoofPainter oldDelegate) =>
      oldDelegate.roofColor != roofColor ||
      oldDelegate.chimneyColor != chimneyColor ||
      oldDelegate.eaveColor != eaveColor ||
      oldDelegate.ventFillColor != ventFillColor ||
      oldDelegate.outlineColor != outlineColor;
}
