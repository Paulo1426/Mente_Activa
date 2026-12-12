import 'package:flutter/material.dart';

import '../data/models/mini_game.dart';
import 'liquid_glass/liquid_glass_card.dart';

class MiniGameCard extends StatelessWidget {
  const MiniGameCard({
    super.key,
    required this.type,
    required this.best,
    required this.onTap,
  });

  final MiniGameType type;
  final int best;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LiquidGlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: type.color,
                  foregroundColor: Colors.white,
                  child: Icon(type.icon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(type.title, style: text.titleMedium),
                      Text(
                        '${type.skill} · mejor: $best',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
