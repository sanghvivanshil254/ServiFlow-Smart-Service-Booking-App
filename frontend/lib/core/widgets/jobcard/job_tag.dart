import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/widgets/jobcard/price_sticker.dart';

/// A hardware-tag service card keeping a paper-object surface and ink outline in both shifts.
class JobTag extends StatelessWidget {
  final String title;
  final String metaLine;
  final String priceText;
  final String? imageUrl;
  final IconData fallbackIcon;
  final VoidCallback? onTap;

  const JobTag({
    super.key,
    required this.title,
    required this.metaLine,
    required this.priceText,
    required this.fallbackIcon,
    this.imageUrl,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    return Semantics(
      button: onTap != null,
      label: '$title, $metaLine, $priceText',
      child: Material(
        color: jc.paperObject,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: jc.paperObjectBorder, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 76),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  // Punched hardware-tag hole revealing workbench color underneath
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: jc.paper,
                      shape: BoxShape.circle,
                      border: Border.all(color: jc.paperObjectBorder, width: 1.5),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (imageUrl != null && imageUrl!.isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: CachedNetworkImage(
                          imageUrl: imageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            color: jc.orangeTint,
                            child: Icon(fallbackIcon, color: jc.orange, size: 22),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            color: jc.orangeTint,
                            child: Icon(fallbackIcon, color: jc.orange, size: 22),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: jc.onPaperObject,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          metaLine,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.mono(
                            context,
                            fontSize: 12,
                            color: jc.onPaperObjectMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  PriceSticker(priceText: priceText),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
