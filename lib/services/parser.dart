class Parser {
  static String normalize(String input) {
    input = input
        .replaceAll('கூட்டல்', '+')
        .replaceAll('கழித்தல்', '-')
        .replaceAll('பெருக்கல்', '*')
        .replaceAll('பாகம்', '/')
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('plus', '+')
        .replaceAll('minus', '-');
    return input;
  }

  static double evaluate(String expr) {
    expr = expr.replaceAll(' ', '');
    if (expr.contains('+')) {
      var parts = expr.split('+');
      return double.parse(parts[0]) + double.parse(parts[1]);
    } else if (expr.contains('-')) {
      var parts = expr.split('-');
      return double.parse(parts[0]) - double.parse(parts[1]);
    } else if (expr.contains('*')) {
      var parts = expr.split('*');
      return double.parse(parts[0]) * double.parse(parts[1]);
    } else if (expr.contains('/')) {
      var parts = expr.split('/');
      if (double.parse(parts[1]) == 0) throw Exception("Division by zero");
      return double.parse(parts[0]) / double.parse(parts[1]);
    } else {
      return double.parse(expr);
    }
  }
}
