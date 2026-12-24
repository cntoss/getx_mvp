import '../output.dart';
import '../project.dart';

String _androidFastfile(List<String> flavors) {
  final buffer = StringBuffer('''
# Android lanes. Run from android/:  bundle exec fastlane <lane>
#
# Signing: create android/key.properties and configure signingConfigs in
# app/build.gradle(.kts). Never commit the keystore or key.properties.
# Play upload needs a service-account key: set SUPPLY_JSON_KEY to its path.
# Firebase App Distribution needs FIREBASE_APP_ID_<FLAVOR> and a login
# (FIREBASE_TOKEN or GOOGLE_APPLICATION_CREDENTIALS).

default_platform(:android)

def flutter_build(artifact, flavor = nil)
  args = flavor ? "--flavor #{flavor} -t lib/main_#{flavor}.dart" : ""
  Dir.chdir("../..") do
    sh("flutter", "pub", "get")
    sh("flutter build #{artifact} --release #{args}".strip)
  end
end

platform :android do
''');
  final targets = flavors.isEmpty ? <String?>[null] : flavors;
  for (final flavor in targets) {
    final suffix = flavor == null ? '' : '_$flavor';
    final arg = flavor == null ? '' : ', "$flavor"';
    final apk = flavor == null ? 'app-release.apk' : 'app-$flavor-release.apk';
    final aabDir = flavor == null ? 'release' : '${flavor}Release';
    final aab = flavor == null ? 'app-release.aab' : 'app-$flavor-release.aab';
    final envKey = flavor == null
        ? 'FIREBASE_APP_ID'
        : 'FIREBASE_APP_ID_${flavor.toUpperCase()}';
    buffer.write('''
  desc "Build a release APK${flavor == null ? '' : ' ($flavor)'}"
  lane :build$suffix do
    flutter_build("apk"$arg)
  end

  desc "Send an APK to testers through Firebase App Distribution${flavor == null ? '' : ' ($flavor)'}"
  lane :firebase$suffix do
    flutter_build("apk"$arg)
    firebase_app_distribution(
      app: ENV.fetch("$envKey"),
      android_artifact_type: "APK",
      android_artifact_path: "../build/app/outputs/flutter-apk/$apk",
      groups: ENV.fetch("FIREBASE_TESTER_GROUPS", "testers")
    )
  end

  desc "Upload an app bundle to the Play Store internal track${flavor == null ? '' : ' ($flavor)'}"
  lane :release$suffix do
    flutter_build("appbundle"$arg)
    upload_to_play_store(
      track: "internal",
      aab: "../build/app/outputs/bundle/$aabDir/$aab",
      skip_upload_metadata: true,
      skip_upload_images: true,
      skip_upload_screenshots: true
    )
  end

''');
  }
  buffer.writeln('end');
  return buffer.toString();
}

String _iosFastfile(List<String> flavors) {
  final buffer = StringBuffer('''
# iOS lanes. Run from ios/:  bundle exec fastlane <lane>
#
# Signing: set up certificates and profiles with match or Xcode automatic
# signing before the first run. App Store Connect needs an API key:
# APP_STORE_CONNECT_API_KEY_KEY_ID, _ISSUER_ID and _KEY.
# Firebase App Distribution needs FIREBASE_APP_ID_IOS_<FLAVOR>.

default_platform(:ios)

def flutter_build_ios(flavor = nil)
  args = flavor ? "--flavor #{flavor} -t lib/main_#{flavor}.dart" : ""
  Dir.chdir("../..") do
    sh("flutter", "pub", "get")
    sh("flutter build ios --release --no-codesign #{args}".strip)
  end
end

platform :ios do
''');
  final targets = flavors.isEmpty ? <String?>[null] : flavors;
  for (final flavor in targets) {
    final suffix = flavor == null ? '' : '_$flavor';
    final arg = flavor == null ? '' : '"$flavor"';
    final scheme = flavor ?? 'Runner';
    final envKey = flavor == null
        ? 'FIREBASE_APP_ID_IOS'
        : 'FIREBASE_APP_ID_IOS_${flavor.toUpperCase()}';
    final label = flavor == null ? '' : ' ($flavor)';
    buffer.write('''
  desc "Build a signed IPA$label"
  lane :build$suffix do
    flutter_build_ios($arg)
    build_app(
      workspace: "Runner.xcworkspace",
      scheme: "$scheme",
      export_method: "app-store"
    )
  end

  desc "Send a build to testers through Firebase App Distribution$label"
  lane :firebase$suffix do
    flutter_build_ios($arg)
    build_app(
      workspace: "Runner.xcworkspace",
      scheme: "$scheme",
      export_method: "ad-hoc"
    )
    firebase_app_distribution(
      app: ENV.fetch("$envKey"),
      groups: ENV.fetch("FIREBASE_TESTER_GROUPS", "testers")
    )
  end

  desc "Upload a build to TestFlight$label"
  lane :beta$suffix do
    build$suffix
    upload_to_testflight(skip_waiting_for_build_processing: true)
  end

''');
  }
  buffer.writeln('end');
  return buffer.toString();
}

String _buildScript(List<String> flavors) {
  final usage = flavors.isEmpty
      ? 'scripts/build_app.sh <apk|appbundle|ipa>'
      : 'scripts/build_app.sh <apk|appbundle|ipa> <${flavors.join('|')}>';
  final flavorBlock = flavors.isEmpty
      ? 'FLAVOR_ARGS=""\nLABEL="release"'
      : '''
FLAVOR="\${2:-}"
case "\$FLAVOR" in
  ${flavors.join('|')}) ;;
  *) echo "Usage: $usage" >&2; exit 2 ;;
esac
FLAVOR_ARGS="--flavor \$FLAVOR -t lib/main_\$FLAVOR.dart"
LABEL="\$FLAVOR"''';
  return '''
#!/usr/bin/env bash
# Builds a release artifact and copies it to dist/ with the version in its
# name, ready to upload by hand.
#
# Usage: $usage
set -euo pipefail

cd "\$(dirname "\$0")/.."

ARTIFACT="\${1:-}"
case "\$ARTIFACT" in
  apk|appbundle|ipa) ;;
  *) echo "Usage: $usage" >&2; exit 2 ;;
esac

${flavorBlock.trim()}

VERSION="\$(grep '^version:' pubspec.yaml | awk '{print \$2}')"
STAMP="\$(date +%Y%m%d-%H%M)"
NAME="\$(grep '^name:' pubspec.yaml | awk '{print \$2}')-\$LABEL-\$VERSION-\$STAMP"

flutter pub get
flutter analyze
flutter test

mkdir -p dist
# shellcheck disable=SC2086
flutter build "\$ARTIFACT" --release \$FLAVOR_ARGS

case "\$ARTIFACT" in
  apk)
    SOURCE="\$(find build/app/outputs/flutter-apk -name '*release.apk' | head -n 1)"
    TARGET="dist/\$NAME.apk"
    ;;
  appbundle)
    SOURCE="\$(find build/app/outputs/bundle -name '*.aab' | head -n 1)"
    TARGET="dist/\$NAME.aab"
    ;;
  ipa)
    SOURCE="\$(find build/ios/ipa -name '*.ipa' | head -n 1)"
    TARGET="dist/\$NAME.ipa"
    ;;
esac

cp "\$SOURCE" "\$TARGET"
echo "Built \$TARGET"
''';
}

/// Writes deployment files: Fastlane lanes, or a manual build script.
void addDeploy({
  required Project project,
  required FileWriter writer,
  required Output out,
  required String kind,
}) {
  final flavors = project.config.flavors;
  switch (kind) {
    case 'fastlane':
      writer.write('Gemfile', '''
source "https://rubygems.org"

gem "fastlane"
gem "cocoapods"

plugins_path = File.join(File.dirname(__FILE__), "android", "fastlane", "Pluginfile")
eval_gemfile(plugins_path) if File.exist?(plugins_path)
''');
      if (project.dirExists('android')) {
        writer.write('android/fastlane/Fastfile', _androidFastfile(flavors));
        writer.write('android/fastlane/Appfile', '''
# Path to the Play service-account key. Keep the file out of git.
json_key_file(ENV["SUPPLY_JSON_KEY"])
''');
        writer.write('android/fastlane/Pluginfile', '''
gem "fastlane-plugin-firebase_app_distribution"
''');
      }
      if (project.dirExists('ios')) {
        writer.write('ios/fastlane/Fastfile', _iosFastfile(flavors));
        writer.write('ios/fastlane/Appfile', '''
# apple_id("you@example.com")
# team_id("XXXXXXXXXX")
''');
      }
    case 'script':
      writer.write('scripts/build_app.sh', _buildScript(flavors));
    default:
      throw CliException(
          'Unknown deploy kind "$kind". Use fastlane or script.');
  }
  project.config.deploy = kind;
  writer.saveConfig();
}
