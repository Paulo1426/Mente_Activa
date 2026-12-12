import 'package:flutter/material.dart';

enum MiniGameType {
  math(
    'Operación Relámpago',
    'Cálculo',
    'Elige el resultado antes de que se acabe el tiempo. Tienes 3 vidas.',
    Icons.calculate_rounded,
    Color(0xFF0A5BFF),
  ),
  memory(
    'Secuencia Luminosa',
    'Memoria',
    'Mira las casillas que se iluminan y repítelas en orden. Tienes 3 vidas.',
    Icons.grid_view_rounded,
    Color(0xFF8B5CF6),
  ),
  attention(
    'Encuentra el Diferente',
    'Atención',
    'Toca la única figura distinta lo más rápido que puedas.',
    Icons.visibility_rounded,
    Color(0xFF008F80),
  );

  const MiniGameType(this.title, this.skill, this.howTo, this.icon, this.color);

  final String title;
  final String skill;
  final String howTo;
  final IconData icon;
  final Color color;
}
