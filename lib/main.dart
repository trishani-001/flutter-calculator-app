
import 'package:flutter/material.dart';
void main() {
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Calculator',
      theme: ThemeData.dark(),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});
  @override
  State<CalculatorScreen> createState() =>
      _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String expression = '';
  String display = '0';
  double memory = 0;
  bool hasMemory = false;
  bool justCalculated = false;

  String formatResult(double number) {
    if (number == number.roundToDouble()) {
      return number.toInt().toString();
    }
    String result = number.toStringAsPrecision(10);
    if (result.contains('.') && !result.contains('e')) {
      result = result.replaceFirst(RegExp(r'0+$'), '');
      result = result.replaceFirst(RegExp(r'\.$'), '');
    }
    return result;
  }


  void buttonPressed(String value) {
    setState(() {
      if (value == 'AC') {
        expression = '';
        display = '0';
        justCalculated = false;
      }

      else if (value == '⌫') {
        if (expression.isNotEmpty && !justCalculated) {
          expression = expression.substring(0, expression.length - 1);
          display = expression.isEmpty ? '0' : expression;
        }
      }

      else if (value == 'STORE') {
        try {
          if (expression.isNotEmpty) {
            double result = CalculatorParser(expression).parse();
            if (result.isFinite) {
              memory = result;
              hasMemory = true;
            }
          }
        } catch (e) {
          // Ignore incomplete expressions
        }
      }

      else if (value == 'RECALL') {
        if (hasMemory) {
          expression = formatResult(memory);
          display = expression;
          justCalculated = true;
        }
      }

      else if (value == 'CLEAR M') {
        memory = 0;
        hasMemory = false;
      }

      else if (value == '=') {
        calculateResult();
      }

      else {
        if (justCalculated) {
          if ('0123456789.'.contains(value) ||
              value == '(') {
            expression = '';
            display = '0';
          }
          justCalculated = false;
        }
        expression += value;
        display = expression;
      }
    });
  }
  void calculateResult() {
    try {
      if (expression.isEmpty) return;
      double result = CalculatorParser(expression).parse();
      if (!result.isFinite) {
        throw Exception('Invalid calculation');
      }
      display = formatResult(result);
      expression = display;
      justCalculated = true;
    } catch (e) {
      display = 'Error';
      expression = '';
      justCalculated = false;
    }
  }

  Widget buildButton(String text, Color color) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: ElevatedButton(
          onPressed: () => buttonPressed(text),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(58),
            padding: const EdgeInsets.symmetric(
              vertical: 15,
              horizontal: 5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(
                color: Colors.white24,
                width: 1,
              ),
            ),
            elevation: 3,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF151515),
      appBar: AppBar(
        title: const Text('My Calculator'),
        centerTitle: true,
        backgroundColor: const Color(0xFF222222),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.all(25),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white24,
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      hasMemory
                          ? 'Memory saved: ${formatResult(memory)}'
                          : 'No saved number',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white54,
                      ),
                    ),
                    const SizedBox(height: 15),
                    SingleChildScrollView(
                      reverse: true,
                      scrollDirection: Axis.horizontal,
                      child: Text(
                        display,
                        style: const TextStyle(
                          fontSize: 45,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              flex: 6,
              child: Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        buildButton('STORE', Colors.blueGrey),
                        buildButton('RECALL', Colors.blueGrey),
                        buildButton('CLEAR M', Colors.blueGrey),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Row(
                      children: [
                        buildButton('AC', Colors.red),
                        buildButton('(', Colors.blueGrey),
                        buildButton(')', Colors.blueGrey),
                        buildButton('⌫', Colors.orange),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Row(
                      children: [
                        buildButton('7', Colors.grey.shade800),
                        buildButton('8', Colors.grey.shade800),
                        buildButton('9', Colors.grey.shade800),
                        buildButton('÷', Colors.orange),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Row(
                      children: [
                        buildButton('4', Colors.grey.shade800),
                        buildButton('5', Colors.grey.shade800),
                        buildButton('6', Colors.grey.shade800),
                        buildButton('×', Colors.orange),
                      ],
                    ),
                  ),

                  // Fourth row
                  Expanded(
                    child: Row(
                      children: [
                        buildButton('1', Colors.grey.shade800),
                        buildButton('2', Colors.grey.shade800),
                        buildButton('3', Colors.grey.shade800),
                        buildButton('-', Colors.orange),
                      ],
                    ),
                  ),

                  // Fifth row
                  Expanded(
                    child: Row(
                      children: [
                        buildButton('0', Colors.grey.shade800),
                        buildButton('.', Colors.grey.shade800),
                        buildButton('%', Colors.orange),
                        buildButton('+', Colors.orange),
                      ],
                    ),
                  ),

                  // Final row
                  Expanded(
                    child: Row(
                      children: [
                        buildButton('=', Colors.green),
                      ],
                    ),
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

class CalculatorParser {
  final String input;
  int position = 0;
  CalculatorParser(this.input);
  double parse() {
    double result = parseExpression();
    if (position < input.length) { throw Exception('Invalid expression');
    }
    return result;
  }
  double parseExpression() {
    double result = parseTerm();
    while (position < input.length) {
      String op = input[position];
      if (op == '+') {
        position++;
        result += parseTerm();
      }
      else if (op == '-') {
        position++;
        result -= parseTerm();
      }
      else {
        break;
      }
    }
    return result;
  }
  double parseTerm() {
    double result = parseFactor();
    while (position < input.length) {
      String op = input[position];
      if (op == '×' || op == '*') {
        position++;
        result *= parseFactor();
      }
      else if (op == '÷' || op == '/') {
        position++;
        double divisor = parseFactor();
        if (divisor == 0) {
          throw Exception('Cannot divide by zero');
        }
        result /= divisor;
      }
      else if (op == '%') {
        position++;
        double divisor = parseFactor();
        if (divisor == 0) {
          throw Exception('Cannot calculate modulus by zero');
        }
        result %= divisor;
      }
      else {
        break;
      }
    }
    return result;
  }

  double parseFactor() {
    if (position >= input.length) {
      throw Exception('Invalid expression');
    }

    if (input[position] == '+') {
      position++;
      return parseFactor();
    }

    if (input[position] == '-') {
      position++;
      return -parseFactor();
    }

    if (input[position] == '(') {
      position++;
      double result = parseExpression();
      if (position >= input.length ||
          input[position] != ')') {
        throw Exception('Missing closing bracket');
      }
      position++;
      return result;
    }

    return parseNumber();
  }

  double parseNumber() {
    int start = position;
    bool hasDecimal = false;
    while (position < input.length) {
      String character = input[position];
      if (character == '.') {
        if (hasDecimal) {
          throw Exception('Invalid decimal');
        }
        hasDecimal = true;
        position++;
      }
      else if ('0123456789'.contains(character)) {
        position++;
      }
      else {
        break;
      }
    }
    if (start == position) {
      throw Exception('Invalid number');
    }
    String number = input.substring(start, position);
    return double.parse(number);
  }
}
