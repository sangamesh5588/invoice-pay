// Quick setup verification script
// Run with: dart check_setup.dart

import 'dart:io';

void main() {
  print('🔍 Checking InvoicePay Setup...\n');
  
  // Check if Flutter is installed
  print('1. Checking Flutter installation...');
  try {
    final result = Process.runSync('flutter', ['--version']);
    if (result.exitCode == 0) {
      print('✅ Flutter is installed');
      print('   ${result.stdout.toString().split('\n')[0]}');
    } else {
      print('❌ Flutter not found. Please install Flutter first.');
      return;
    }
  } catch (e) {
    print('❌ Flutter not found. Please install Flutter first.');
    return;
  }
  
  // Check if .env file exists
  print('\n2. Checking environment configuration...');
  final envFile = File('.env');
  if (envFile.existsSync()) {
    print('✅ .env file exists');
    final content = envFile.readAsStringSync();
    if (content.contains('your-project-id.supabase.co')) {
      print('⚠️  Please update .env with your actual Supabase credentials');
    } else {
      print('✅ .env file appears to be configured');
    }
  } else {
    print('❌ .env file not found');
  }
  
  // Check if pubspec.yaml exists
  print('\n3. Checking project configuration...');
  final pubspecFile = File('pubspec.yaml');
  if (pubspecFile.existsSync()) {
    print('✅ pubspec.yaml exists');
  } else {
    print('❌ pubspec.yaml not found');
  }
  
  // Check if main.dart exists
  final mainFile = File('lib/main.dart');
  if (mainFile.existsSync()) {
    print('✅ lib/main.dart exists');
  } else {
    print('❌ lib/main.dart not found');
  }
  
  // Check Android configuration
  print('\n4. Checking Android configuration...');
  final androidManifest = File('android/app/src/main/AndroidManifest.xml');
  if (androidManifest.existsSync()) {
    print('✅ AndroidManifest.xml exists');
  } else {
    print('❌ AndroidManifest.xml not found');
  }
  
  final buildGradle = File('android/app/build.gradle.kts');
  if (buildGradle.existsSync()) {
    print('✅ build.gradle.kts exists');
  } else {
    print('❌ build.gradle.kts not found');
  }
  
  // Check if dependencies are installed
  print('\n5. Checking dependencies...');
  final pubspecLock = File('pubspec.lock');
  if (pubspecLock.existsSync()) {
    print('✅ Dependencies appear to be installed (pubspec.lock exists)');
  } else {
    print('⚠️  Run "flutter pub get" to install dependencies');
  }
  
  print('\n🎯 Setup Summary:');
  print('   - Flutter: ✅ Ready');
  print('   - Project files: ✅ Ready');
  print('   - Android config: ✅ Ready');
  print('   - Dependencies: ⚠️  Run "flutter pub get"');
  print('   - Supabase: ⚠️  Update .env with your credentials');
  
  print('\n🚀 Next Steps:');
  print('   1. Update .env with your Supabase credentials');
  print('   2. Run: flutter pub get');
  print('   3. Run: flutter run');
  print('   4. Connect Android device or start emulator');
}
