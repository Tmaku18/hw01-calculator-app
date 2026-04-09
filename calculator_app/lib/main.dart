import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Assignment 01 Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0';
  double? _leftValue;
  String? _pendingOperator;
  bool _startNewInput = true;
  String? _errorText;

  void _onDigitPressed(String digit) {
    setState(() {
      _errorText = null;
      if (_startNewInput || _display == '0') {
        _display = digit;
        _startNewInput = false;
        return;
      }
      _display += digit;
    });
  }

  void _onOperatorPressed(String operatorSymbol) {
    final double? currentValue = double.tryParse(_display);
    if (currentValue == null) {
      setState(() {
        _errorText = 'Invalid number';
      });
      return;
    }

    setState(() {
      _errorText = null;

      if (_leftValue != null && _pendingOperator != null && !_startNewInput) {
        final double? result = _calculate(_leftValue!, currentValue, _pendingOperator!);
        if (result == null) return;
        _leftValue = result;
        _display = _formatNumber(result);
      } else {
        _leftValue = currentValue;
      }

      _pendingOperator = operatorSymbol;
      _startNewInput = true;
    });
  }

  void _onEqualsPressed() {
    if (_pendingOperator == null || _leftValue == null) return;

    final double? currentValue = double.tryParse(_display);
    if (currentValue == null) {
      setState(() {
        _errorText = 'Invalid number';
      });
      return;
    }

    final double? result = _calculate(_leftValue!, currentValue, _pendingOperator!);
    if (result == null) return;

    setState(() {
      _display = _formatNumber(result);
      _leftValue = null;
      _pendingOperator = null;
      _startNewInput = true;
      _errorText = null;
    });
  }

  double? _calculate(double left, double right, String operatorSymbol) {
    switch (operatorSymbol) {
      case '+':
        return left + right;
      case '-':
        return left - right;
      case 'x':
        return left * right;
      case '/':
        if (right == 0) {
          setState(() {
            _errorText = 'Cannot divide by zero';
          });
          return null;
        }
        return left / right;
      default:
        setState(() {
          _errorText = 'Unknown operator';
        });
        return null;
    }
  }

  void _onClearPressed() {
    setState(() {
      _display = '0';
      _leftValue = null;
      _pendingOperator = null;
      _startNewInput = true;
      _errorText = null;
    });
  }

  String _formatNumber(double value) {
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calculator - Assignment 01')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _display,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (_errorText != null)
                Text(
                  _errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              const SizedBox(height: 8),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          _buildButton('7', onTap: () => _onDigitPressed('7')),
                          _buildButton('8', onTap: () => _onDigitPressed('8')),
                          _buildButton('9', onTap: () => _onDigitPressed('9')),
                          _buildButton('/', onTap: () => _onOperatorPressed('/')),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          _buildButton('4', onTap: () => _onDigitPressed('4')),
                          _buildButton('5', onTap: () => _onDigitPressed('5')),
                          _buildButton('6', onTap: () => _onDigitPressed('6')),
                          _buildButton('x', onTap: () => _onOperatorPressed('x')),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          _buildButton('1', onTap: () => _onDigitPressed('1')),
                          _buildButton('2', onTap: () => _onDigitPressed('2')),
                          _buildButton('3', onTap: () => _onDigitPressed('3')),
                          _buildButton('-', onTap: () => _onOperatorPressed('-')),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          _buildButton('C', onTap: _onClearPressed, filled: false),
                          _buildButton('0', onTap: () => _onDigitPressed('0')),
                          _buildButton('=', onTap: _onEqualsPressed),
                          _buildButton('+', onTap: () => _onOperatorPressed('+')),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton(
    String label, {
    required VoidCallback onTap,
    bool filled = true,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: filled ? null : Theme.of(context).colorScheme.surfaceContainerHighest,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}
