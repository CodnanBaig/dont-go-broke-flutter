import 'dart:io';
import 'package:path/path.dart' as path;

/// Comprehensive Test Runner for FuelWallet
/// This script runs all tests and generates reports

void main() async {
  print('🚀 FuelWallet Test Suite');
  print('========================\n');

  final results = <String, bool>{};

  // Run unit tests
  print('📝 Running Unit Tests...');
  results['unit_tests'] = await runCommand('flutter test test/data/models/');

  // Run provider tests
  print('\n🔧 Running Provider Tests...');
  results['provider_tests'] = await runCommand('flutter test test/providers/');

  // Run widget tests
  print('\n🖼️ Running Widget Tests...');
  results['widget_tests'] = await runCommand('flutter test test/presentation/');

  // Run integration tests (if available)
  print('\n🔗 Running Integration Tests...');
  results['integration_tests'] = await runCommand('flutter test test/integration/');

  // Generate coverage report (if coverage package is available)
  print('\n📊 Generating Test Coverage...');
  final coverageResult = await runCommand('flutter test --coverage');
  if (coverageResult) {
    print('✅ Coverage report generated in coverage/lcov.info');
  }

  // Print results
  print('\n📋 Test Results Summary:');
  print('========================');
  results.forEach((testType, passed) {
    final status = passed ? '✅ PASSED' : '❌ FAILED';
    print('$testType: $status');
  });

  final totalPassed = results.values.where((passed) => passed).length;
  final totalTests = results.length;

  print('\n🎯 Overall Result: $totalPassed/$totalTests test suites passed');

  if (totalPassed == totalTests) {
    print('🎉 All tests passed! App is ready for release.');
  } else {
    print('⚠️ Some tests failed. Please review and fix issues before release.');
    exit(1);
  }
}

Future<bool> runCommand(String command) async {
  try {
    final result = await Process.run('sh', ['-c', command]);

    if (result.stdout.toString().isNotEmpty) {
      print(result.stdout);
    }

    if (result.stderr.toString().isNotEmpty) {
      stderr.write(result.stderr);
    }

    return result.exitCode == 0;
  } catch (e) {
    print('❌ Error running command: $e');
    return false;
  }
}

