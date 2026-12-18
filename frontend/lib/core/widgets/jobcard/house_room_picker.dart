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

/// Interactive architectural house illustration with a 2.5D pitched roof,
/// skylight, chimney, and 2x2 room picker cards with subtle interior line art.
class HouseRoomPicker extends StatelessWidget {
  final List<HouseRoomItem> rooms;
  final ValueChanged<HouseRoomItem> onRoomSelected;

  const HouseRoomPicker({
    super.key,
    required this.rooms,
    required this.onRoomSelected,
  });

  static const double _eaveOverhang = 16.0;

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Dark architectural shell around lighter interior room cards.
    final shellColor = isDark
        ? Color.lerp(jc.paper, Colors.black, 0.28)!
        : jc.ink;
    final shellOutline = isDark ? jc.cardBorder : jc.ink;
    final gableInterior = isDark ? jc.card : jc.paper;

    return Semantics(
      label: l10n.orTapRoom,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 82,
            child: CustomPaint(
              painter: _ArchitecturalRoofPainter(
                roofTopColor: jc.orange,
                roofEdgeColor: Color.lerp(jc.orange, shellColor, 0.26)!,
                shellColor: shellColor,
                shellOutline: shellOutline,
                gableInterior: gableInterior,
                soffitShade: Color.lerp(gableInterior, shellColor, 0.16)!,
                skylightGlass: Color.lerp(
                  jc.blueprintBlue,
                  jc.card,
                  isDark ? 0.18 : 0.78,
                )!,
                eaveOverhang: _eaveOverhang,
                isDark: isDark,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _eaveOverhang),
            child: Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: shellColor,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(18),
                ),
                border: isDark
                    ? Border(
                        left: BorderSide(color: shellOutline, width: 1.4),
                        right: BorderSide(color: shellOutline, width: 1.4),
                        bottom: BorderSide(color: shellOutline, width: 1.4),
                      )
                    : null,
              ),
              child: Column(
                children: [
                  for (var row = 0; row < rooms.length; row += 2) ...[
                    if (row > 0) const SizedBox(height: 9),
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
                          const SizedBox(width: 9),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sketchColor = jc.muted.withValues(alpha: isDark ? 0.24 : 0.25);
    final pillBg = isDark
        ? jc.orange.withValues(alpha: 0.20)
        : jc.orangeTint.withValues(alpha: 0.72);
    final pillText = isDark
        ? jc.orange
        : Color.lerp(jc.orange, jc.ink, 0.35)!;
    final chevronBg = isDark
        ? jc.raisedSurface
        : jc.paper;

    return Semantics(
      button: true,
      label: '${room.label}, ${l10n.fixesCount(room.fixCount)}',
      child: Material(
        color: jc.card,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 108),
            decoration: isDark
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: jc.cardBorder, width: 1.0),
                  )
                : null,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _RoomInteriorPainter(
                      roomKey: room.keyId,
                      lineColor: sketchColor,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(room.icon, size: 22, color: jc.orange),
                      const SizedBox(height: 12),
                      Text(
                        room.label,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: pillBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                l10n.fixesCount(room.fixCount),
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.mono(
                                  context,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: pillText,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: chevronBg,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: jc.hairline,
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: jc.ink,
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
      ),
    );
  }
}

class _ArchitecturalRoofPainter extends CustomPainter {
  final Color roofTopColor;
  final Color roofEdgeColor;
  final Color shellColor;
  final Color shellOutline;
  final Color gableInterior;
  final Color soffitShade;
  final Color skylightGlass;
  final double eaveOverhang;
  final bool isDark;

  _ArchitecturalRoofPainter({
    required this.roofTopColor,
    required this.roofEdgeColor,
    required this.shellColor,
    required this.shellOutline,
    required this.gableInterior,
    required this.soffitShade,
    required this.skylightGlass,
    required this.eaveOverhang,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final wallLeft = eaveOverhang;
    final wallRight = w - eaveOverhang;
    final wallW = wallRight - wallLeft;

    const ridgeY = 14.0;
    const fasciaH = 7.5;
    final roofBottomY = h;
    final eaveTopY = roofBottomY - fasciaH;

    final apexX = wallLeft + wallW * 0.31;
    final ridgeEndX = wallLeft + wallW * 0.67;
    final valleyX = wallLeft + wallW * 0.61;
    const leftSlopeEndX = 2.0;

    // 1. Gable interior wall triangle under the left pitch
    final gablePath = Path()
      ..moveTo(wallLeft, roofBottomY)
      ..lineTo(apexX, ridgeY + 5)
      ..lineTo(valleyX, roofBottomY)
      ..close();
    canvas.drawPath(gablePath, Paint()..color = gableInterior);

    // Underside soffit shadow under left & right gable overhangs
    final soffitPath = Path()
      ..moveTo(leftSlopeEndX + 2, roofBottomY)
      ..lineTo(apexX, ridgeY + 5)
      ..lineTo(apexX, ridgeY + 14)
      ..lineTo(wallLeft + 10, roofBottomY)
      ..close();
    canvas.drawPath(soffitPath, Paint()..color = soffitShade);

    // Vertical gable support post under ridge apex
    final postRect = Rect.fromLTWH(
      apexX - 2.5,
      ridgeY + 6,
      5.5,
      roofBottomY - (ridgeY + 6),
    );
    canvas.drawRect(postRect, Paint()..color = shellColor);

    // Small dark recessed gable corner support where roof plane drops to wall
    final cornerSupport = Rect.fromLTWH(
      valleyX - 8,
      roofBottomY - 12,
      8,
      12,
    );
    canvas.drawRect(cornerSupport, Paint()..color = shellColor);

    // 2. Main slanted terracotta roof plane
    final roofPlane = Path()
      ..moveTo(apexX, ridgeY)
      ..lineTo(ridgeEndX, ridgeY)
      ..lineTo(w - 2, eaveTopY)
      ..lineTo(valleyX, eaveTopY)
      ..close();
    canvas.drawPath(roofPlane, Paint()..color = roofTopColor);

    // Subtle ridge and front hip highlight
    final creasePaint = Paint()
      ..color = roofEdgeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(roofPlane, creasePaint);

    // Left sloped fascia + ridge cap + right horizontal fascia overhang
    final leftFascia = Path()
      ..moveTo(leftSlopeEndX, eaveTopY)
      ..lineTo(apexX, ridgeY)
      ..lineTo(ridgeEndX, ridgeY)
      ..lineTo(ridgeEndX + 2, ridgeY + 4.5)
      ..lineTo(apexX, ridgeY + 5.5)
      ..lineTo(leftSlopeEndX, roofBottomY)
      ..close();
    canvas.drawPath(leftFascia, Paint()..color = roofEdgeColor);

    final rightFascia = Path()
      ..moveTo(valleyX, eaveTopY)
      ..lineTo(w - 2, eaveTopY)
      ..lineTo(w - 2, roofBottomY)
      ..lineTo(valleyX - 1, roofBottomY)
      ..close();
    canvas.drawPath(rightFascia, Paint()..color = roofEdgeColor);

    // Left diagonal front edge under terracotta plane joining gable to valley
    final frontDiagFascia = Path()
      ..moveTo(apexX, ridgeY)
      ..lineTo(valleyX, eaveTopY)
      ..lineTo(valleyX - 1, roofBottomY)
      ..lineTo(apexX - 1, ridgeY + 5.5)
      ..close();
    canvas.drawPath(frontDiagFascia, Paint()..color = roofEdgeColor);

    // 3. Skylight skewed along the right roof pitch
    final pitchDx = valleyX - apexX;
    final pitchDy = eaveTopY - ridgeY;
    final skyTopY = ridgeY + pitchDy * 0.20;
    final skyBotY = ridgeY + pitchDy * 0.56;
    final skewOffset = (pitchDx / pitchDy) * (skyBotY - skyTopY);

    final skyTopLeftX = apexX + pitchDx * 0.45 + 18;
    final skyWidth = wallW * 0.16;

    final skyOuter = Path()
      ..moveTo(skyTopLeftX, skyTopY)
      ..lineTo(skyTopLeftX + skyWidth, skyTopY)
      ..lineTo(skyTopLeftX + skyWidth + skewOffset, skyBotY)
      ..lineTo(skyTopLeftX + skewOffset, skyBotY)
      ..close();

    // Raised 3D skylight lip below frame
    final skyShadow = Path()
      ..moveTo(skyTopLeftX + skewOffset, skyBotY)
      ..lineTo(skyTopLeftX + skyWidth + skewOffset, skyBotY)
      ..lineTo(skyTopLeftX + skyWidth + skewOffset, skyBotY + 3.5)
      ..lineTo(skyTopLeftX + skewOffset, skyBotY + 3.5)
      ..close();
    canvas.drawPath(skyShadow, Paint()..color = shellColor);
    canvas.drawPath(skyOuter, Paint()..color = shellColor);
    if (isDark) {
      canvas.drawPath(
        skyOuter,
        Paint()
          ..color = shellOutline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }

    const inset = 3.5;
    final skyInner = Path()
      ..moveTo(skyTopLeftX + inset + 1.5, skyTopY + 2.5)
      ..lineTo(skyTopLeftX + skyWidth - inset, skyTopY + 2.5)
      ..lineTo(skyTopLeftX + skyWidth + skewOffset - inset - 1.5, skyBotY - 2.5)
      ..lineTo(skyTopLeftX + skewOffset + inset, skyBotY - 2.5)
      ..close();
    canvas.drawPath(skyInner, Paint()..color = skylightGlass);

    // Subtle glass reflection stripe
    canvas.save();
    canvas.clipPath(skyInner);
    final glintPaint = Paint()..color = Colors.white.withValues(alpha: 0.48);
    final glintPath = Path()
      ..moveTo(skyTopLeftX + skyWidth * 0.28, skyTopY)
      ..lineTo(skyTopLeftX + skyWidth * 0.46, skyTopY)
      ..lineTo(skyTopLeftX + skyWidth * 0.68 + skewOffset, skyBotY)
      ..lineTo(skyTopLeftX + skyWidth * 0.50 + skewOffset, skyBotY)
      ..close();
    canvas.drawPath(glintPath, glintPaint);
    canvas.restore();

    // 4. Chimney grounded on upper-right roof slope
    const chimW = 20.0;
    final chimX = ridgeEndX + (w - ridgeEndX) * 0.14;
    const chimTopY = 5.0;
    const chimBotY = ridgeY + 21.0;

    final chimBody = Rect.fromLTWH(chimX, chimTopY + 4, chimW, chimBotY - (chimTopY + 4));
    canvas.drawRect(chimBody, Paint()..color = shellColor);
    // Side highlight face
    canvas.drawRect(
      Rect.fromLTWH(chimX + chimW * 0.68, chimTopY + 4, chimW * 0.32, chimBotY - (chimTopY + 4)),
      Paint()..color = Colors.white.withValues(alpha: isDark ? 0.08 : 0.10),
    );
    // Cap
    final chimCap = Rect.fromLTWH(chimX - 2.5, chimTopY, chimW + 5, 5.5);
    canvas.drawRect(chimCap, Paint()..color = shellColor);
    if (isDark) {
      final rim = Paint()
        ..color = shellOutline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawRect(chimBody, rim);
      canvas.drawRect(chimCap, rim);
    }
  }

  @override
  bool shouldRepaint(covariant _ArchitecturalRoofPainter oldDelegate) =>
      oldDelegate.roofTopColor != roofTopColor ||
      oldDelegate.roofEdgeColor != roofEdgeColor ||
      oldDelegate.shellColor != shellColor ||
      oldDelegate.shellOutline != shellOutline ||
      oldDelegate.gableInterior != gableInterior ||
      oldDelegate.skylightGlass != skylightGlass ||
      oldDelegate.isDark != isDark;
}

class _RoomInteriorPainter extends CustomPainter {
  final String roomKey;
  final Color lineColor;

  _RoomInteriorPainter({required this.roomKey, required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final left = w * 0.36;
    final right = w - 6;
    final floorY = h - 10;

    switch (roomKey) {
      case 'kitchen':
        _paintKitchen(canvas, left, right, floorY, p);
      case 'bathroom':
        _paintBathroom(canvas, left, right, floorY, p);
      case 'living':
        _paintLivingRoom(canvas, left, right, floorY, p);
      case 'bedroom':
        _paintBedroom(canvas, left, right, floorY, p);
      default:
        break;
    }
  }

  void _paintKitchen(
    Canvas canvas,
    double left,
    double right,
    double floorY,
    Paint p,
  ) {
    final span = right - left;
    // Floor line
    canvas.drawLine(Offset(left - 6, floorY), Offset(right, floorY), p);

    // Upper cabinets + range hood
    final cabTop = floorY - 76;
    const cabH = 18.0;
    canvas.drawRect(Rect.fromLTWH(left + 4, cabTop, span * 0.24, cabH), p);
    canvas.drawLine(
      Offset(left + 4 + span * 0.12, cabTop),
      Offset(left + 4 + span * 0.12, cabTop + cabH),
      p,
    );
    // Hood
    final hoodCx = left + span * 0.43;
    canvas.drawPath(
      Path()
        ..moveTo(hoodCx - 5, cabTop - 6)
        ..lineTo(hoodCx + 5, cabTop - 6)
        ..lineTo(hoodCx + 5, cabTop + 8)
        ..lineTo(hoodCx + 12, cabTop + 17)
        ..lineTo(hoodCx - 12, cabTop + 17)
        ..lineTo(hoodCx - 5, cabTop + 8)
        ..close(),
      p,
    );
    canvas.drawRect(Rect.fromLTWH(left + span * 0.56, cabTop, span * 0.24, cabH), p);

    // Back counter + tall fridge on right
    final counterTop = floorY - 36;
    canvas.drawRect(Rect.fromLTWH(left, counterTop, span * 0.80, 36), p);
    final fridgeW = span * 0.18;
    canvas.drawRect(Rect.fromLTWH(right - fridgeW, floorY - 66, fridgeW, 66), p);
    canvas.drawLine(
      Offset(right - fridgeW, floorY - 40),
      Offset(right, floorY - 40),
      p,
    );

    // Island + 3 stools in front
    final islandL = left + span * 0.14;
    final islandW = span * 0.52;
    canvas.drawRect(Rect.fromLTWH(islandL, floorY - 26, islandW, 26), p);
    for (var i = 0; i < 3; i++) {
      final sx = islandL + islandW * (0.20 + i * 0.30);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(sx - 6, floorY - 17, 12, 3.5),
          const Radius.circular(1.5),
        ),
        p,
      );
      canvas.drawLine(Offset(sx - 4, floorY - 13.5), Offset(sx - 5, floorY), p);
      canvas.drawLine(Offset(sx + 4, floorY - 13.5), Offset(sx + 5, floorY), p);
    }
  }

  void _paintBathroom(
    Canvas canvas,
    double left,
    double right,
    double floorY,
    Paint p,
  ) {
    final span = right - left;
    canvas.drawLine(Offset(left - 6, floorY), Offset(right, floorY), p);

    // Tile grid backdrop
    final gridTop = floorY - 82;
    final gridRight = left + span * 0.72;
    for (var x = left + 8; x <= gridRight; x += 10) {
      canvas.drawLine(Offset(x, gridTop), Offset(x, floorY - 28), p);
    }
    for (var y = gridTop; y <= floorY - 28; y += 10) {
      canvas.drawLine(Offset(left + 8, y), Offset(gridRight, y), p);
    }

    // Bathtub
    final tubL = left + span * 0.08;
    final tubW = span * 0.58;
    final tubTop = floorY - 27;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(tubL - 2, tubTop, tubW + 4, 4),
        const Radius.circular(2),
      ),
      p,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(tubL + 2, tubTop + 4, tubW - 4, 18),
        bottomLeft: const Radius.circular(9),
        bottomRight: const Radius.circular(9),
      ),
      p,
    );
    // Tub feet
    canvas.drawLine(Offset(tubL + 8, floorY - 5), Offset(tubL + 6, floorY), p);
    canvas.drawLine(Offset(tubL + tubW - 8, floorY - 5), Offset(tubL + tubW - 6, floorY), p);
    // Faucet
    final tapX = tubL + tubW * 0.5;
    canvas.drawLine(Offset(tapX, tubTop), Offset(tapX, tubTop - 8), p);
    canvas.drawArc(
      Rect.fromLTWH(tapX, tubTop - 11, 7, 6),
      3.14,
      3.14,
      false,
      p,
    );

    // Side vanity + mirror on right
    final vanL = left + span * 0.74;
    final vanW = span * 0.24;
    canvas.drawRect(Rect.fromLTWH(vanL, floorY - 28, vanW, 28), p);
    canvas.drawRect(Rect.fromLTWH(vanL + 3, floorY - 72, vanW - 6, 30), p);
  }

  void _paintLivingRoom(
    Canvas canvas,
    double left,
    double right,
    double floorY,
    Paint p,
  ) {
    final span = right - left;
    canvas.drawLine(Offset(left - 6, floorY), Offset(right, floorY), p);

    // Framed wall picture
    final sofaL = left + span * 0.14;
    final sofaW = span * 0.56;
    canvas.drawRect(
      Rect.fromLTWH(sofaL + sofaW * 0.22, floorY - 68, sofaW * 0.56, 20),
      p,
    );

    // Sofa
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(sofaL + 4, floorY - 38, sofaW - 8, 16),
        const Radius.circular(4),
      ),
      p,
    );
    canvas.drawRect(Rect.fromLTWH(sofaL, floorY - 26, 7, 16), p);
    canvas.drawRect(Rect.fromLTWH(sofaL + sofaW - 7, floorY - 26, 7, 16), p);
    canvas.drawRect(Rect.fromLTWH(sofaL + 7, floorY - 22, sofaW - 14, 12), p);
    canvas.drawLine(Offset(sofaL + 5, floorY - 10), Offset(sofaL + 5, floorY - 5), p);
    canvas.drawLine(Offset(sofaL + sofaW - 5, floorY - 10), Offset(sofaL + sofaW - 5, floorY - 5), p);

    // Coffee table + rug
    final tableL = sofaL + sofaW * 0.2;
    final tableW = sofaW * 0.6;
    canvas.drawRect(Rect.fromLTWH(tableL, floorY - 13, tableW, 3.5), p);
    canvas.drawLine(Offset(tableL + 4, floorY - 9.5), Offset(tableL + 4, floorY - 2), p);
    canvas.drawLine(Offset(tableL + tableW - 4, floorY - 9.5), Offset(tableL + tableW - 4, floorY - 2), p);

    // Floor lamp + right window
    final lampX = sofaL + sofaW + 10;
    if (lampX < right - 8) {
      canvas.drawLine(Offset(lampX, floorY), Offset(lampX, floorY - 46), p);
      canvas.drawPath(
        Path()
          ..moveTo(lampX - 7, floorY - 46)
          ..lineTo(lampX + 7, floorY - 46)
          ..lineTo(lampX + 5, floorY - 56)
          ..lineTo(lampX - 5, floorY - 56)
          ..close(),
        p,
      );
    }
    canvas.drawRect(Rect.fromLTWH(right - 12, floorY - 76, 12, 52), p);
  }

  void _paintBedroom(
    Canvas canvas,
    double left,
    double right,
    double floorY,
    Paint p,
  ) {
    final span = right - left;
    canvas.drawLine(Offset(left - 6, floorY), Offset(right, floorY), p);

    final bedL = left + span * 0.18;
    final bedW = span * 0.54;
    // Wall art above headboard
    canvas.drawRect(
      Rect.fromLTWH(bedL + bedW * 0.22, floorY - 70, bedW * 0.56, 18),
      p,
    );
    // Headboard + pillows + mattress
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(bedL + 2, floorY - 42, bedW - 4, 16),
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
      ),
      p,
    );
    canvas.drawRect(Rect.fromLTWH(bedL, floorY - 26, bedW, 18), p);
    canvas.drawLine(Offset(bedL + 4, floorY - 8), Offset(bedL + 4, floorY), p);
    canvas.drawLine(Offset(bedL + bedW - 4, floorY - 8), Offset(bedL + bedW - 4, floorY), p);

    // Nightstand + small lamp
    final nsL = bedL + bedW + 5;
    if (nsL + 13 < right) {
      canvas.drawRect(Rect.fromLTWH(nsL, floorY - 18, 13, 18), p);
      canvas.drawLine(Offset(nsL + 6.5, floorY - 18), Offset(nsL + 6.5, floorY - 25), p);
      canvas.drawRect(Rect.fromLTWH(nsL + 2.5, floorY - 32, 8, 7), p);
    }

    // Window pane on right
    canvas.drawRect(Rect.fromLTWH(right - 14, floorY - 74, 14, 46), p);
    canvas.drawLine(Offset(right - 7, floorY - 74), Offset(right - 7, floorY - 28), p);
  }

  @override
  bool shouldRepaint(covariant _RoomInteriorPainter oldDelegate) =>
      oldDelegate.roomKey != roomKey || oldDelegate.lineColor != lineColor;
}
