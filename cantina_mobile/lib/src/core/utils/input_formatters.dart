import 'package:flutter/services.dart';

/// Aplica máscara de telefone (DDD + número) sobre dígitos puros.
String formatarTelefoneDigitos(String digitos) {
  final d = digitos.length > 11 ? digitos.substring(0, 11) : digitos;
  if (d.isEmpty) return '';
  if (d.length <= 2) return '($d';
  if (d.length <= 6) return '(${d.substring(0, 2)}) ${d.substring(2)}';
  if (d.length <= 10) {
    return '(${d.substring(0, 2)}) ${d.substring(2, 6)}-${d.substring(6)}';
  }
  return '(${d.substring(0, 2)}) ${d.substring(2, 7)}-${d.substring(7)}';
}

/// Aplica máscara de CEP (00000-000) sobre dígitos puros.
String formatarCepDigitos(String digitos) {
  final d = digitos.length > 8 ? digitos.substring(0, 8) : digitos;
  return d.length <= 5 ? d : '${d.substring(0, 5)}-${d.substring(5)}';
}

class TelefoneInputFormatter extends TextInputFormatter {
  const TelefoneInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitos = newValue.text.replaceAll(RegExp(r'\D'), '');
    final texto = formatarTelefoneDigitos(digitos);
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}

class CepInputFormatter extends TextInputFormatter {
  const CepInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitos = newValue.text.replaceAll(RegExp(r'\D'), '');
    final texto = formatarCepDigitos(digitos);
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}

/// UF: apenas letras, em maiúsculas, com no máximo 2 caracteres.
class UfInputFormatter extends TextInputFormatter {
  const UfInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final letras = newValue.text
        .replaceAll(RegExp(r'[^A-Za-z]'), '')
        .toUpperCase();
    final texto = letras.length > 2 ? letras.substring(0, 2) : letras;
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}
