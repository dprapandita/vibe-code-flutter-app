import 'package:flutter/material.dart';
import '../../../../core/database/spiritual_reading_model.dart';
import '../spiritual_detail_screen.dart';

Widget buildKitabSuciCard(
  SpiritualReading reading,
  BuildContext context,
  ThemeData theme,
  ColorScheme cs,
) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
    child: Material(
      color: cs.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SpiritualDetailScreen(reading: reading),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.menu_book_rounded,
                  color: cs.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reading.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (reading.reference != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        reading.reference!,
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: cs.onSurface.withValues(alpha: 0.3),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget buildPrayerTile(
  SpiritualReading reading,
  ThemeData theme,
  ColorScheme cs,
) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
    decoration: BoxDecoration(
      color: theme.cardTheme.color ?? cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: cs.shadow.withValues(alpha: 0.03),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: ExpansionTile(
      shape: const Border(),
      title: Text(
        reading.title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: reading.reference != null
          ? Text(
              reading.reference!,
              style: TextStyle(
                fontSize: 12,
                color: cs.onSurface.withValues(alpha: 0.5),
              ),
            )
          : null,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Text(
          reading.body,
          style: TextStyle(
            fontSize: 13,
            height: 1.6,
            color: cs.onSurface.withValues(alpha: 0.8),
          ),
        ),
      ],
    ),
  );
}
