/// Extensiones útiles para Dart/Flutter

extension StringExtension on String {
  /// Capitaliza la primera letra
  String get capitalize {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1).toLowerCase();
  }

  /// Verifica si es email válido
  bool get isValidEmail {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(this);
  }

  /// Verifica si es teléfono válido (Chile)
  bool get isValidPhone {
    final phoneRegex = RegExp(r'^[\d\s\-\(\)\+]{9,}$');
    return phoneRegex.hasMatch(this);
  }
}

extension DoubleExtension on double {
  /// Redondea a N decimales
  double roundTo(int decimals) {
    final mod = Math.pow(10.0, decimals).toDouble();
    return (this * mod).round().toDouble() / mod;
  }

  /// Formatea como temperatura
  String get asTemperature => '${roundTo(1)}°C';

  /// Formatea como distancia
  String get asDistance => '${roundTo(1)} km';

  /// Formatea como porcentaje
  String get asPercentage => '${(this * 100).toStringAsFixed(0)}%';
}

extension DateTimeExtension on DateTime {
  /// Formato "HH:mm"
  String get timeOnly => '$hour:${minute.toString().padLeft(2, '0')}';

  /// Formato "dd/MM/yyyy"
  String get dateOnly =>
      '$day/${month.toString().padLeft(2, '0')}/$year';

  /// Formato "dd/MM/yyyy HH:mm"
  String get dateTime => '$dateOnly $timeOnly';

  /// ¿Es hoy?
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// ¿Es en el pasado?
  bool get isPast => isBefore(DateTime.now());

  /// ¿Es en el futuro?
  bool get isFuture => isAfter(DateTime.now());
}

import 'dart:math' as Math;
