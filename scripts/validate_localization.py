#!/usr/bin/env python3
"""Validate the app's two .strings catalogs and CLDR plural resources."""
from pathlib import Path
import json
import plistlib
import re
import sys

ROOT = Path(__file__).resolve().parents[1] / 'Navigation'
PATTERN = re.compile(r'^"((?:\\.|[^"\\])*)" = "((?:\\.|[^"\\])*)";$')

def parse_strings(path):
    result = {}
    for number, line in enumerate(path.read_text().splitlines(), 1):
        line = line.strip()
        if not line or line.startswith('/*') or line.startswith('//'):
            continue
        match = PATTERN.fullmatch(line)
        if not match:
            raise AssertionError(f'{path}:{number}: invalid .strings line')
        key, value = (json.loads('"' + match.group(i) + '"') for i in [1, 2])
        assert key not in result, f'duplicate key: {path}: {key}'
        result[key] = value
    return result

catalogs = {lang: parse_strings(ROOT / f'{lang}.lproj/Localizable.strings') for lang in ('ru', 'en')}
assert catalogs['ru'].keys() == catalogs['en'].keys(), 'ru/en keys differ'
info = {lang: parse_strings(ROOT / f'{lang}.lproj/InfoPlist.strings') for lang in ('ru', 'en')}
assert info['ru'].keys() == info['en'].keys(), 'InfoPlist keys differ'
assert 'NSMicrophoneUsageDescription' in info['ru']

formats = re.compile(r'%(?:\d+\$)?(?:0\d+)?[@diuf]')
for key in catalogs['ru']:
    ru = formats.findall(catalogs['ru'][key])
    en = formats.findall(catalogs['en'][key])
    assert ru == en, f'format specifiers disagree for {key}: {ru} vs {en}'
    assert catalogs['ru'][key] and catalogs['en'][key], f'empty translation: {key}'

for lang in ('ru', 'en'):
    with (ROOT / f'{lang}.lproj/Localizable.stringsdict').open('rb') as file:
        data = plistlib.load(file)
    assert set(data) == {'post.likes.count', 'post.views.count'}
    for key in data:
        definition = data[key]['count']
        assert data[key]['NSStringLocalizedFormatKey'] == '%#@count@'
        assert definition['NSStringFormatSpecTypeKey'] == 'NSStringPluralRuleType'
        assert definition['NSStringFormatValueTypeKey'] == 'd'
        forms = {'one', 'few', 'many', 'other'} if lang == 'ru' else {'one', 'other'}
        assert forms.issubset(definition.keys()), (lang, key, definition)

source = '\n'.join(path.read_text() for path in ROOT.rglob('*.swift'))
used = set(re.findall(r'L10n\.(?:tr|format)\("([^\"]+)"', source))
missing = used - catalogs['ru'].keys()
assert not missing, f'undefined keys: {missing}'

ru_likes = {'one': '%d лайк', 'few': '%d лайка', 'many': '%d лайков'}
def russian_category(n):
    if n % 10 == 1 and n % 100 != 11: return 'one'
    if 2 <= n % 10 <= 4 and not 12 <= n % 100 <= 14: return 'few'
    return 'many'
expected = {0: 'many', 1: 'one', 2: 'few', 5: 'many', 11: 'many', 21: 'one', 22: 'few', 25: 'many'}
assert all(russian_category(n) == category for n, category in expected.items())
print(f'PASS: {len(used)} referenced localization keys, {len(catalogs["ru"])} translations per language; '
      f'{len(info["ru"])} InfoPlist keys, .stringsdict CLDR categories and format strings valid')
