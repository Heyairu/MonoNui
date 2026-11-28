import "package:flutter/services.dart";
import "package:yaml/yaml.dart";

class AppInformation {
  const AppInformation({
    required this.codename,
    required this.majorVersion,
    required this.version,
    required this.build,
    required this.stage,
    required this.fileVersion,
  });

  static const assetPath = "assets/config.yaml";

  final String codename;
  final String majorVersion;
  final String version;
  final String build;
  final String stage;
  final String fileVersion;

  static Future<AppInformation> load(AssetBundle bundle) =>
      bundle.loadStructuredData(
        assetPath,
        (source) async => AppInformation.fromYaml(source),
      );

  factory AppInformation.fromYaml(String source) {
    final config = _section(loadYamlNode(source), "config");
    final release = _section(_versionNode(config), "version");
    final file = _section(config.nodes["file"], "file");
    return AppInformation(
      codename: _displayValue(release.nodes["codename"], "version.codename"),
      majorVersion: _displayValue(
        release.nodes["major_version"],
        "version.major_version",
      ),
      version: _displayValue(_versionNode(release), "version.version"),
      build: _displayValue(release.nodes["build"], "version.build"),
      stage: _displayValue(release.nodes["stage"], "version.stage"),
      fileVersion: _displayValue(_versionNode(file), "file.version"),
    );
  }

  static YamlNode? _versionNode(YamlMap section) =>
      section.nodes["version"] ?? section.nodes["verson"];

  static YamlMap _section(YamlNode? node, String path) {
    if (node is YamlMap) return node;
    throw FormatException("Expected a mapping at $path");
  }

  static String _displayValue(YamlNode? node, String path) {
    if (node is YamlScalar) {
      final value = node.value;
      if (value is String && value.trim().isNotEmpty) return value.trim();
      // Keep version notation such as 1.00 when YAML reads it as a number.
      if (value is num && value.isFinite) return node.span.text;
    }
    throw FormatException("Expected text or a number at $path");
  }
}
