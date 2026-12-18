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

/// Interactive house illustration with custom-painted roof/chimney over a 2x2 room picker grid.
class HouseRoomPicker extends StatelessWidget {
  final List<HouseRoomItem> rooms;
  final ValueChanged<HouseRoomItem> onRoomSelected;

  const HouseRoomPicker({
    super.key,
    required this.rooms,
    required this.onRoomSelected,
  });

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
            height: 46,
            child: CustomPaint(
              painter: _HouseRoofPainter(
                roofColor: jc.orange,
                chimneyColor: jc.cardBorder,
                eaveColor: jc.blueprintBlue,
                outlineColor: jc.cardBorder,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: jc.card,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(14)),
              border: Border.all(color: jc.cardBorder, width: 1.5),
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
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: jc.hairline, width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(room.icon, size: 22, color: jc.orange),
                const SizedBox(height: 8),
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
  final Color outlineColor;

  _HouseRoofPainter({
    required this.roofColor,
    required this.chimneyColor,
    required this.eaveColor,
    required this.outlineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Chimney on the right slope
    final chimneyRect = Rect.fromLTWH(size.width * 0.72, 2, 20, size.height * 0.52);
    canvas.drawRect(chimneyRect, Paint()..color = chimneyColor);

    // Roof pitch
    final roofPath = Path()
      ..moveTo(0, size.height - 4)
      ..lineTo(size.width * 0.5, 4)
      ..lineTo(size.width, size.height - 4)
      ..close();

    canvas.drawPath(roofPath, Paint()..color = roofColor);
    canvas.drawPath(
      roofPath,
      Paint()
        ..color = outlineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round,
    );

    // Blueprint eave bar along base of roof
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 5, size.width, 5),
      Paint()..color = eaveColor,
    );
  }

  @override
  bool shouldRepaint(covariant _HouseRoofPainter oldDelegate) =>
      oldDelegate.roofColor != roofColor ||
      oldDelegate.chimneyColor != chimneyColor ||
      oldDelegate.eaveColor != eaveColor ||
      oldDelegate.outlineColor != outlineColor;
}
