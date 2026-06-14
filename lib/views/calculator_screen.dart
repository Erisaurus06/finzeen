import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _output = "0";
  String _currentNumber = "0";
  double _num1 = 0;
  double _num2 = 0;
  String _operand = "";
  List<String> _history = [];

  void _buttonPressed(String buttonText) {
    HapticFeedback.lightImpact();

    if (buttonText == "C") {
      _output = "0";
      _currentNumber = "0";
      _num1 = 0;
      _num2 = 0;
      _operand = "";
    } else if (buttonText == "+" ||
        buttonText == "-" ||
        buttonText == "×" ||
        buttonText == "÷") {
      _num1 = double.parse(_output);
      _operand = buttonText;
      _currentNumber = "0";
    } else if (buttonText == "=") {
      if (_operand.isNotEmpty) {
        _num2 = double.parse(_output);
        double result = 0;
        if (_operand == "+") result = _num1 + _num2;
        if (_operand == "-") result = _num1 - _num2;
        if (_operand == "×") result = _num1 * _num2;
        if (_operand == "÷") result = _num1 / _num2;

        _output = result.toString();
        if (_output.endsWith(".0")) {
          _output = _output.substring(0, _output.length - 2);
        }

        String num1Str = _num1.toString().endsWith(".0")
            ? _num1.toString().substring(0, _num1.toString().length - 2)
            : _num1.toString();
        String num2Str = _num2.toString().endsWith(".0")
            ? _num2.toString().substring(0, _num2.toString().length - 2)
            : _num2.toString();

        _history.add("$num1Str $_operand $num2Str = $_output");

        _num1 = 0;
        _num2 = 0;
        _operand = "";
        _currentNumber = _output;
      }
    } else {
      if (_currentNumber == "0") {
        _currentNumber = buttonText;
      } else {
        _currentNumber += buttonText;
      }
      _output = _currentNumber;
    }
    setState(() {});
  }

  Widget _buildButton(String text, Color color, Color textColor) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: textColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.all(24),
            elevation: 0,
          ),
          onPressed: () => _buttonPressed(text),
          child: Text(
            text,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;
    final btnBgColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
        title: Text(
          'Calculadora',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              setState(() => _history.clear());
            },
            tooltip: 'Borrar historial',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Pantalla de resultados
            Expanded(
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: ListView.builder(
                        reverse: true,
                        itemCount: _history.length,
                        itemBuilder: (context, index) {
                          final hist = _history[_history.length - 1 - index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Text(
                              hist,
                              style: TextStyle(
                                fontSize: 24,
                                color: isDark ? Colors.white54 : Colors.black54,
                              ),
                              textAlign: TextAlign.right,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _output,
                        style: TextStyle(
                          fontSize: 80,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Teclado
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Colors.black12 : Colors.grey.withOpacity(0.05),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(40),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      _buildButton("7", btnBgColor, textColor),
                      _buildButton("8", btnBgColor, textColor),
                      _buildButton("9", btnBgColor, textColor),
                      _buildButton(
                        "÷",
                        primaryColor.withOpacity(0.2),
                        primaryColor,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      _buildButton("4", btnBgColor, textColor),
                      _buildButton("5", btnBgColor, textColor),
                      _buildButton("6", btnBgColor, textColor),
                      _buildButton(
                        "×",
                        primaryColor.withOpacity(0.2),
                        primaryColor,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      _buildButton("1", btnBgColor, textColor),
                      _buildButton("2", btnBgColor, textColor),
                      _buildButton("3", btnBgColor, textColor),
                      _buildButton(
                        "-",
                        primaryColor.withOpacity(0.2),
                        primaryColor,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      _buildButton(
                        "C",
                        Colors.redAccent.withOpacity(0.2),
                        Colors.redAccent,
                      ),
                      _buildButton("0", btnBgColor, textColor),
                      _buildButton("=", primaryColor, Colors.white),
                      _buildButton(
                        "+",
                        primaryColor.withOpacity(0.2),
                        primaryColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
