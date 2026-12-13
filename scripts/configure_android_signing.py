from pathlib import Path

build_file = Path('android/app/build.gradle.kts')
if not build_file.exists():
    # Proyek Android Groovy bisa dibangun tanpa konfigurasi kunci yang dikelola script ini.
    raise SystemExit(0)

text = build_file.read_text(encoding='utf-8')
if 'keystorePropertiesFile' in text:
    raise SystemExit(0)

imports = 'import java.io.FileInputStream\nimport java.util.Properties\n\n'
if not text.startswith('import java.io.FileInputStream'):
    text = imports + text

plugin_end = text.find('\n}', text.find('plugins {'))
if plugin_end == -1:
    raise SystemExit('Blok plugins tidak ditemukan pada build.gradle.kts.')
plugin_end += 2
signing_properties = '''

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
'''
text = text[:plugin_end] + signing_properties + text[plugin_end:]

signing_configs = '''
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = (keystoreProperties["storeFile"] as String?)?.let { rootProject.file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }
'''
if 'signingConfigs {' not in text:
    text = text.replace('    buildTypes {', signing_configs + '\n    buildTypes {', 1)
text = text.replace(
    'signingConfig = signingConfigs.getByName("debug")',
    'signingConfig = if (keystorePropertiesFile.exists()) signingConfigs.getByName("release") else signingConfigs.getByName("debug")',
    1,
)
build_file.write_text(text, encoding='utf-8')
