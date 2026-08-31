import 'dart:math' as math;
import 'package:flutter/material.dart';

enum AssistantVisualState { idle, connecting, listening, thinking, speaking, error }

class AssistantOrb extends StatefulWidget {
  final AssistantVisualState state;
  const AssistantOrb({super.key, required this.state});
  @override State<AssistantOrb> createState() => _AssistantOrbState();
}

class _AssistantOrbState extends State<AssistantOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat();
  @override void dispose(){ _c.dispose(); super.dispose(); }

  List<Color> get colors => switch(widget.state) {
    AssistantVisualState.listening => const [Color(0xFFFFFFFF), Color(0xFF9FE9FF), Color(0xFF3D90FF), Color(0xFF132A55)],
    AssistantVisualState.speaking => const [Color(0xFFFFFFFF), Color(0xFFD5B7FF), Color(0xFF995CFF), Color(0xFF321952)],
    AssistantVisualState.thinking || AssistantVisualState.connecting => const [Color(0xFFFFFFFF), Color(0xFFC8BDFF), Color(0xFF7861FF), Color(0xFF252052)],
    AssistantVisualState.error => const [Color(0xFFFFE0E0), Color(0xFFFF8A8A), Color(0xFFDE425B), Color(0xFF4B1822)],
    _ => const [Color(0xFFFFFFFF), Color(0xFFC9C0FF), Color(0xFF765FFF), Color(0xFF27214E)],
  };

  @override Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_,__) {
      final active = widget.state != AssistantVisualState.idle;
      final pulse = 1 + math.sin(_c.value * math.pi * 2) * (active ? .045 : .016);
      return Transform.scale(scale: pulse, child: Container(
        width: 190, height: 190,
        decoration: BoxDecoration(shape: BoxShape.circle,
          gradient: RadialGradient(colors: colors, stops: const [0,.15,.56,1]),
          boxShadow: [BoxShadow(color: colors[2].withOpacity(.44), blurRadius: active ? 64 : 42, spreadRadius: 8)]),
        child: Center(child: Icon(
          widget.state == AssistantVisualState.listening ? Icons.graphic_eq_rounded : Icons.auto_awesome_rounded,
          color: Colors.white, size: 54,
        )),
      ));
    },
  );
}
