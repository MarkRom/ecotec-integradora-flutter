import 'package:explorador_territorial/utils/validadores.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validarTelefono', () {
    test('acepta un celular de 10 dígitos que empieza con 09', () {
      expect(validarTelefono('0991234567'), isNull);
    });

    test('acepta espacios y guiones al escribir', () {
      expect(validarTelefono('099 123 4567'), isNull);
      expect(validarTelefono('099-123-4567'), isNull);
    });

    test('rechaza el que no empieza con 09', () {
      expect(validarTelefono('0891234567'), isNotNull);
      expect(validarTelefono('0221234567'), isNotNull);
    });

    test('rechaza el corto, el largo, el vacío y las letras', () {
      expect(validarTelefono('099123456'), isNotNull);
      expect(validarTelefono('09912345678'), isNotNull);
      expect(validarTelefono('  '), isNotNull);
      expect(validarTelefono(null), isNotNull);
      expect(validarTelefono('09912345ab'), isNotNull);
    });

    test('limpiarTelefono quita espacios y guiones', () {
      expect(limpiarTelefono('099 123-4567'), '0991234567');
    });
  });

  group('validarNombreCliente', () {
    test('pide de 3 a 60 caracteres', () {
      expect(validarNombreCliente('María López'), isNull);
      expect(validarNombreCliente(''), isNotNull);
      expect(validarNombreCliente('Al'), isNotNull);
      expect(validarNombreCliente('a' * 61), isNotNull);
    });
  });

  group('validarCalle', () {
    test('pide de 5 a 120 caracteres', () {
      expect(validarCalle('Av. Amazonas N34-120'), isNull);
      expect(validarCalle(''), isNotNull);
      expect(validarCalle('Av 1'), isNotNull);
      expect(validarCalle('a' * 121), isNotNull);
    });
  });

  group('validarReferencia', () {
    test('es opcional y admite hasta 200 caracteres', () {
      expect(validarReferencia(null), isNull);
      expect(validarReferencia(''), isNull);
      expect(validarReferencia('a' * 200), isNull);
      expect(validarReferencia('a' * 201), isNotNull);
    });
  });
}
