/// Host side of the M2 whole-app test. It builds the APKs from
/// `integration_test/`, puts the emulator in airplane mode, and drives them
/// with adb, so that the kill is a real `am force-stop` of the running app.
///
/// From `target_sheet_flutter/`, with one emulator running:
///
///     dart test_driver/m2.dart test 3
///     dart test_driver/m2.dart screens <folder>
///     dart test_driver/m2.dart join
///
/// Needs JAVA_HOME for the build, and `flutter` on the PATH or in FLUTTER.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

const package = 'io.github.svskaushik.targetsheet';

final adb = () {
  final sdk =
      Platform.environment['ANDROID_HOME'] ??
      '${Platform.environment['LOCALAPPDATA']}/Android/Sdk';
  return '$sdk/platform-tools/adb';
}();

Future<String> run(List<String> args, {bool check = true}) async {
  final result = await Process.run(adb, args);
  if (check && result.exitCode != 0) {
    throw StateError('adb ${args.join(' ')}: ${result.stderr}${result.stdout}');
  }
  return '${result.stdout}'.trim();
}

Future<String> shell(String command, {bool check = true}) =>
    run(['shell', command], check: check);

Future<String> build(String target) async {
  stdout.writeln('Building $target');
  final process = await Process.start(
    Platform.environment['FLUTTER'] ?? 'flutter',
    ['build', 'apk', '--debug', '--target=integration_test/$target.dart'],
    runInShell: true,
    mode: ProcessStartMode.inheritStdio,
  );
  if (await process.exitCode != 0) throw StateError('Build failed: $target');
  final apk = File('build/app/outputs/flutter-apk/app-debug.apk');
  return apk.copySync('build/m2_$target.apk').path;
}

/// Installs over what is there, which keeps the app's data.
Future<void> install(String apk) => run(['install', '-r', '-t', apk]);

Future<void> freshInstall(String apk) async {
  await run(['uninstall', package], check: false);
  await install(apk);
}

Future<String> pid() => shell('pidof $package', check: false);

/// Starts the app and reads its log until [onLine] returns true. Fails if the
/// test in it fails, or says nothing for too long.
Future<void> launch(Future<bool> Function(String line) onLine) async {
  await run(['logcat', '-c']);
  await shell('am start -n $package/.MainActivity');
  final logcat = await Process.start(adb, ['logcat', '-v', 'raw', 'flutter:V']);
  final log = <String>[];
  try {
    await for (final line
        in logcat.stdout
            .transform(const Utf8Decoder(allowMalformed: true))
            .transform(const LineSplitter())
            .timeout(const Duration(minutes: 3))) {
      log.add(line);
      if (line.contains('EXCEPTION CAUGHT') ||
          line.contains('Some tests failed')) {
        // Give the rest of the report time to arrive.
        await Future<void>.delayed(const Duration(seconds: 3));
        throw StateError('The test failed');
      }
      if (await onLine(line)) return;
    }
    throw StateError('logcat ended');
  } catch (_) {
    stderr.writeln(log.join('\n'));
    stderr.writeln(await run(['logcat', '-d', '-s', 'flutter']));
    rethrow;
  } finally {
    logcat.kill();
  }
}

Future<bool> passed(String line) async => line.contains('All tests passed!');

Future<void> airplaneMode(bool on) async {
  await shell('cmd connectivity airplane-mode ${on ? 'enable' : 'disable'}');
  final now = await shell('settings get global airplane_mode_on');
  if (now != (on ? '1' : '0')) throw StateError('Airplane mode is $now');
}

Future<void> test(int times) async {
  final before = await build('before_kill_test');
  final after = await build('after_kill_test');
  for (var i = 1; i <= times; i++) {
    await airplaneMode(true);
    await freshInstall(before);
    await launch((line) async => line.contains('L10KILL'));
    final running = await pid();
    if (running.isEmpty) throw StateError('The app was not running');
    await shell('am force-stop $package');
    if ((await pid()).isNotEmpty) throw StateError('The app survived');
    stdout.writeln('Killed process $running');
    await install(after);
    await launch(passed);
    stdout.writeln('PASS $i of $times');
  }
}

Future<void> join() async {
  final apk = await build('join_test');
  await airplaneMode(true);
  await freshInstall(apk);
  await launch(passed);
  stdout.writeln('PASS');
}

Future<void> screens(String folder) async {
  final apk = await build('screens_test');
  await airplaneMode(true);
  await shell('cmd uimode night no');
  for (final (name, theme) in const [
    ('system_light', 'system'),
    ('sunlight', 'sunlight'),
    ('dark', 'dark'),
  ]) {
    final out = Directory('$folder/$name')..createSync(recursive: true);
    await freshInstall(apk);
    await shell(
      "run-as $package sh -c 'mkdir -p files && "
      "echo $theme > files/theme'",
    );
    var count = 0;
    await launch((line) async {
      final at = line.indexOf('L10SHOT ');
      if (at >= 0) {
        final shot = line.substring(at + 8).trim();
        final png = await Process.run(adb, [
          'exec-out',
          'screencap',
          '-p',
        ], stdoutEncoding: null);
        File('${out.path}/$shot.png').writeAsBytesSync(png.stdout as List<int>);
        await shell('run-as $package touch files/ack_$shot');
        count++;
      }
      return passed(line);
    });
    stdout.writeln('$count screenshots in ${out.path}');
  }
}

Future<void> main(List<String> args) async {
  switch (args) {
    case ['test', final times]:
      await test(int.parse(times));
    case ['screens', final folder]:
      await screens(folder);
    case ['join']:
      await join();
    default:
      stderr.writeln('Use: m2.dart test <times> | screens <folder> | join');
      exitCode = 64;
      return;
  }
  exit(0);
}
