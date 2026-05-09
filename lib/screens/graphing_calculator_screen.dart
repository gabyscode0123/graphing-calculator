import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/graph_function.dart';
import '../utils/expression_parser.dart';
import '../widgets/aero_backdrop.dart';
import '../widgets/control_panel.dart';
import '../widgets/graph_panel.dart';

class GraphingCalculatorScreen extends StatefulWidget {
  const GraphingCalculatorScreen({super.key});

  @override
  State<GraphingCalculatorScreen> createState() =>
      _GraphingCalculatorScreenState();
}

class _GraphingCalculatorScreenState extends State<GraphingCalculatorScreen> {
  final TextEditingController _expressionController = TextEditingController(
    text: 'sin(x) + x^2 / 8',
  );
  GraphFunction? _function;
  String? _errorText;
  double _centerX = 0;
  double _centerY = 0;
  double _scale = 42;

  @override
  void initState() {
    super.initState();
    _compileExpression();
  }

  @override
  void dispose() {
    _expressionController.dispose();
    super.dispose();
  }

  void _compileExpression() {
    if (_expressionController.text.trim().isEmpty) {
      setState(() {
        _function = null;
        _errorText = null;
      });
      return;
    }

    try {
      final parser = ExpressionParser(_expressionController.text);
      final parsed = parser.parse();
      setState(() {
        _function = parsed;
        _errorText = null;
      });
    } on FormatException catch (error) {
      setState(() {
        _function = null;
        _errorText = error.message;
      });
    }
  }

  void _zoom(double multiplier) {
    setState(() => _scale = (_scale * multiplier).clamp(18, 180));
  }

  void _resetView() {
    setState(() {
      _centerX = 0;
      _centerY = 0;
      _scale = 42;
    });
  }

  void _pan(DragUpdateDetails details) {
    setState(() {
      _centerX -= details.delta.dx / _scale;
      _centerY += details.delta.dy / _scale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Stack(
          children: [
            const AeroBackdrop(),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 840;
                  if (!isWide) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: GraphPanel(
                              function: _function,
                              center: Offset(_centerX, _centerY),
                              scale: _scale,
                              onPan: _pan,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ControlPanel(
                            expressionController: _expressionController,
                            errorText: _errorText,
                            onExpressionChanged: _compileExpression,
                            onZoomIn: () => _zoom(1.22),
                            onZoomOut: () => _zoom(0.82),
                            onResetView: _resetView,
                          ),
                        ],
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 36,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1060),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 5,
                                child: GraphPanel(
                                  function: _function,
                                  center: Offset(_centerX, _centerY),
                                  scale: _scale,
                                  onPan: _pan,
                                ),
                              ),
                              const SizedBox(width: 16),
                              SizedBox(
                                width: 330,
                                child: ControlPanel(
                                  expressionController: _expressionController,
                                  errorText: _errorText,
                                  onExpressionChanged: _compileExpression,
                                  onZoomIn: () => _zoom(1.22),
                                  onZoomOut: () => _zoom(0.82),
                                  onResetView: _resetView,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
