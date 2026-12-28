#!/usr/bin/env python3
"""Regression checks for YadNegar's Android backup privacy policy."""

from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]
ANDROID = "{http://schemas.android.com/apk/res/android}"


def parse(path: str) -> ET.Element:
    return ET.parse(ROOT / path).getroot()


manifest = parse("android/app/src/main/AndroidManifest.xml")
application = manifest.find("application")
assert application is not None, "Android application element is missing"
assert application.get(ANDROID + "allowBackup") == "true", (
    "Explicit Android backup policy is required; do not rely on platform defaults."
)
assert application.get(ANDROID + "fullBackupContent") == "@xml/yadnegar_backup_rules"
assert application.get(ANDROID + "dataExtractionRules") == "@xml/yadnegar_data_extraction_rules"

legacy = parse("android/app/src/main/res/xml/yadnegar_backup_rules.xml")
assert legacy.tag == "full-backup-content"
legacy_includes = legacy.findall("include")
assert {node.get("domain") for node in legacy_includes} == {
    "file", "database", "sharedpref"
}
assert all(node.get("path") == "." for node in legacy_includes)
assert all(node.get("requireFlags") == "clientSideEncryption" for node in legacy_includes), (
    "Legacy Android cloud backup must require client-side encryption."
)

modern = parse("android/app/src/main/res/xml/yadnegar_data_extraction_rules.xml")
assert modern.tag == "data-extraction-rules"
cloud = modern.find("cloud-backup")
transfer = modern.find("device-transfer")
assert cloud is not None and transfer is not None
assert cloud.get("disableIfNoEncryptionCapabilities") == "true", (
    "Android 12+ cloud backup must fail closed without end-to-end encryption."
)
expected_domains = {"file", "database", "sharedpref"}
for name, section in (("cloud-backup", cloud), ("device-transfer", transfer)):
    includes = section.findall("include")
    assert {node.get("domain") for node in includes} == expected_domains, (
        f"{name} must preserve the required app-private data domains only."
    )
    assert all(node.get("path") == "." for node in includes)
    assert not section.findall("exclude"), (
        f"{name} uses an explicit allow-list; unexpected excludes are redundant."
    )

print("Android backup policy: PASS (legacy encrypted cloud, modern E2E cloud, D2D continuity)")
