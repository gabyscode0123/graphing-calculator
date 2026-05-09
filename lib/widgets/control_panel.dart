import 'package:flutter/material.dart';

import 'glass_panel.dart';

class ControlPanel extends StatelessWidget {
  const ControlPanel({
    required this.expressionController,
    required this.errorText,
    required this.onExpressionChanged,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onResetView,
    super.key,
  });

  final TextEditingController expressionController;
  final String? errorText;
  final VoidCallback onExpressionChanged;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onResetView;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabeledControl(
            label: 'y =',
            child: TextField(
              key: const ValueKey('expression-input'),
              controller: expressionController,
              onChanged: (_) => onExpressionChanged(),
              autocorrect: false,
              keyboardType: TextInputType.text,
              style: const TextStyle(
                color: Color(0xFF06324A),
                fontSize: 21,
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
              ),
              decoration: InputDecoration(
                hintText: 'Enter an equation.',
                hintStyle: TextStyle(
                  color: const Color(0xFF06324A).withValues(alpha: 0.22),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
                errorText: errorText,
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.82),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                border: _fieldBorder(const Color(0x6689E9FF)),
                enabledBorder: _fieldBorder(const Color(0x6689E9FF)),
                focusedBorder: _fieldBorder(const Color(0xFF00A9D8)),
                errorBorder: _fieldBorder(const Color(0xFFDE4B6B)),
                suffixIcon: IconButton(
                  tooltip: 'Clear',
                  onPressed: () {
                    expressionController.clear();
                    onExpressionChanged();
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: IconPillButton(
                  tooltip: 'Zoom out',
                  icon: Icons.remove_rounded,
                  onPressed: onZoomOut,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: IconPillButton(
                  tooltip: 'Reset view',
                  icon: Icons.filter_center_focus_rounded,
                  onPressed: onResetView,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: IconPillButton(
                  tooltip: 'Zoom in',
                  icon: Icons.add_rounded,
                  onPressed: onZoomIn,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _fieldBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: color, width: 1.4),
    );
  }
}

class IconPillButton extends StatelessWidget {
  const IconPillButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    super.key,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.72),
        shape: const StadiumBorder(
          side: BorderSide(color: Color(0x6689E9FF), width: 1.4),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          customBorder: const StadiumBorder(),
          child: SizedBox(
            height: 48,
            child: Icon(icon, color: const Color(0xFF06445E), size: 28),
          ),
        ),
      ),
    );
  }
}

class LabeledControl extends StatelessWidget {
  const LabeledControl({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 7),
          child: Text(
            label,
            style: TextStyle(
              color: const Color(0xFF06324A).withValues(alpha: 0.68),
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
        ),
        child,
      ],
    );
  }
}
