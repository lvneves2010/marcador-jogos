import 'package:flutter/material.dart';

/// Troféu com o número de partidas vencidas por um jogador na mesa atual.
/// Não ocupa espaço enquanto não houver vitória.
class MarcadorVitorias extends StatelessWidget {
  const MarcadorVitorias(this.vitorias, {super.key});

  final int vitorias;

  @override
  Widget build(BuildContext context) {
    if (vitorias <= 0) return const SizedBox.shrink();
    return Semantics(
      label: vitorias == 1
          ? '1 partida vencida'
          : '$vitorias partidas vencidas',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.emoji_events, size: 18, color: Colors.amber.shade800),
          const SizedBox(width: 2),
          Text(
            '$vitorias',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
