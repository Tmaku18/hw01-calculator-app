import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key});

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleThemeMode() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Assignment 01 Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: _themeMode,
      home: CalculatorScreen(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleThemeMode,
      ),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _currentInput = '0';
  final List<String> _tokens = [];
  bool _resultShown = false;
  bool _waitingForOperand = false;
  String? _errorText;

  void _onDigitPressed(String digit) {
    setState(() {
      _errorText = null;
      if (_resultShown) {
        _tokens.clear();
        _currentInput = digit;
        _resultShown = false;
        _waitingForOperand = false;
        return;
      }

      if (_waitingForOperand) {
        _currentInput = digit;
        _waitingForOperand = false;
        return;
      }

      if (_currentInput == '0') {
        _currentInput = digit;
        return;
      }
      _currentInput += digit;
    });
  }

  void _onDecimalPressed() {
    setState(() {
      _errorText = null;
      if (_resultShown) {
        _tokens.clear();
        _currentInput = '0.';
        _resultShown = false;
        _waitingForOperand = false;
        return;
      }
      if (_waitingForOperand) {
        _currentInput = '0.';
        _waitingForOperand = false;
        return;
      }
      if (_currentInput.contains('.')) {
        _errorText = 'Only one decimal point per number';
        return;
      }
      _currentInput += '.';
    });
  }

  void _onBackspacePressed() {
    setState(() {
      _errorText = null;
      if (_resultShown) {
        _tokens.clear();
        _currentInput = '0';
        _resultShown = false;
        _waitingForOperand = false;
        return;
      }

      if (_waitingForOperand) {
        if (_tokens.isNotEmpty && _isOperator(_tokens.last)) {
          _tokens.removeLast();
        }
        _waitingForOperand = false;
        _currentInput = _tokens.isNotEmpty ? _tokens.removeLast() : '0';
        return;
      }

      if (_currentInput.length <= 1) {
        _currentInput = '0';
      } else {
        _currentInput = _currentInput.substring(0, _currentInput.length - 1);
      }
    });
  }

  bool _isOperator(String value) {
    return value == '+' || value == '-' || value == 'x' || value == '/' || value == '^';
  }

  void _onOperatorPressed(String operatorSymbol) {
    final double? currentValue = double.tryParse(_currentInput);
    if (currentValue == null) {
      setState(() {
        _errorText = 'Invalid number';
      });
      return;
    }

    setState(() {
      _errorText = null;

      if (_resultShown) {
        _tokens.clear();
        _tokens.add(_currentInput);
        _resultShown = false;
      } else if (_waitingForOperand) {
        if (_tokens.isNotEmpty && _isOperator(_tokens.last)) {
          _tokens[_tokens.length - 1] = operatorSymbol;
        }
        return;
      } else {
        _tokens.add(_formatNumber(currentValue));
      }

      _tokens.add(operatorSymbol);
      _currentInput = '0';
      _waitingForOperand = true;
    });
  }

  void _onEqualsPressed() {
    if (_tokens.isEmpty) return;
    if (_waitingForOperand) {
      setState(() {
        _errorText = 'Incomplete expression';
      });
      return;
    }

    final double? currentValue = double.tryParse(_currentInput);
    if (currentValue == null) {
      setState(() {
        _errorText = 'Invalid number';
      });
      return;
    }

    final List<String> expression = [..._tokens, _formatNumber(currentValue)];
    final double? result = _evaluateExpression(expression);
    if (result == null) return;

    setState(() {
      _currentInput = _formatNumber(result);
      _tokens.clear();
      _resultShown = true;
      _waitingForOperand = false;
      _errorText = null;
    });
  }

  void _onPercentPressed() {
    final double? value = double.tryParse(_currentInput);
    if (value == null) {
      setState(() => _errorText = 'Invalid number');
      return;
    }
    setState(() {
      _currentInput = _formatNumber(value / 100);
      _errorText = null;
      _resultShown = false;
    });
  }

  void _onSqrtPressed() {
    final double? value = double.tryParse(_currentInput);
    if (value == null) {
      setState(() => _errorText = 'Invalid number');
      return;
    }
    if (value < 0) {
      setState(() => _errorText = 'Cannot square root a negative number');
      return;
    }
    setState(() {
      _currentInput = _formatNumber(math.sqrt(value));
      _errorText = null;
      _resultShown = false;
    });
  }

  double? _applyBinary(double left, double right, String operatorSymbol) {
    switch (operatorSymbol) {
      case '^':
        return math.pow(left, right).toDouble();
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
        return null;
    }
  }

  double? _evaluateExpression(List<String> expressionTokens) {
    final List<dynamic> working = [];

    for (final String token in expressionTokens) {
      if (_isOperator(token)) {
        working.add(token);
        continue;
      }
      final double? parsed = double.tryParse(token);
      if (parsed == null) {
        setState(() => _errorText = 'Invalid expression token');
        return null;
      }
      working.add(parsed);
    }

    for (final String op in <String>['^', 'x', '/', '+', '-']) {
      int index = 0;
      while (index < working.length) {
        if (working[index] != op) {
          index++;
          continue;
        }
        if (index == 0 || index >= working.length - 1) {
          setState(() => _errorText = 'Malformed expression');
          return null;
        }

        final dynamic left = working[index - 1];
        final dynamic right = working[index + 1];
        if (left is! double || right is! double) {
          setState(() => _errorText = 'Malformed expression');
          return null;
        }

        final double? result = _applyBinary(left, right, op);
        if (result == null) {
          if (_errorText == null) {
            setState(() => _errorText = 'Evaluation failed');
          }
          return null;
        }

        working
          ..removeAt(index + 1)
          ..removeAt(index)
          ..removeAt(index - 1)
          ..insert(index - 1, result);

        index = 0;
      }
    }

    if (working.length != 1 || working.first is! double) {
      setState(() => _errorText = 'Could not evaluate expression');
      return null;
    }

    return working.first as double;
  }

  void _onClearPressed() {
    setState(() {
      _currentInput = '0';
      _tokens.clear();
      _resultShown = false;
      _waitingForOperand = false;
      _errorText = null;
    });
  }

  String _formatNumber(double value) {
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    final String formatted = value.toStringAsFixed(10);
    return formatted
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final String expressionText = [..._tokens, _currentInput].join(' ');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculator - Assignment 01'),
        actions: [
          IconButton(
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            tooltip: widget.isDarkMode ? 'Switch to light mode' : 'Switch to dark mode',
          ),
        ],
      ),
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
                    _currentInput,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  expressionText,
                  style: Theme.of(context).textTheme.bodyMedium,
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
                flex: 3,
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          _buildButton('sqrt', onTap: _onSqrtPressed, filled: false),
                          _buildButton('%', onTap: _onPercentPressed, filled: false),
                          _buildButton('^', onTap: () => _onOperatorPressed('^'), filled: false),
                          _buildButton('DEL', onTap: _onBackspacePressed, filled: false),
                          _buildButton('C', onTap: _onClearPressed, filled: false),
                        ],
                      ),
                    ),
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
                          _buildButton('.', onTap: _onDecimalPressed),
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
