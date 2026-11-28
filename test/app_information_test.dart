import "package:flutter_test/flutter_test.dart";
import "package:mono_nui/features/about/data/app_information.dart";

void main() {
  test("reads verson keys and preserves the spelling of numeric versions", () {
    final info = AppInformation.fromYaml('''
verson:
  codename: Tea
  major_version: v1
  verson: 0.0.67
  build: 67
  stage: Alpha
file:
  verson: 1.00
''');

    expect(info.codename, "Tea");
    expect(info.majorVersion, "v1");
    expect(info.version, "0.0.67");
    expect(info.build, "67");
    expect(info.stage, "Alpha");
    expect(info.fileVersion, "1.00");
  });

  test("accepts corrected version keys and quoted values", () {
    final info = AppInformation.fromYaml('''
version:
  codename: Tea
  major_version: v1
  version: "0.0.68"
  build: "68"
  stage: Alpha
file:
  version: "1.10"
''');

    expect(info.version, "0.0.68");
    expect(info.build, "68");
    expect(info.fileVersion, "1.10");
  });
}
