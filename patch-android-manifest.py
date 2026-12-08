#!/usr/bin/env python3
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

manifest = Path(sys.argv[1] if len(sys.argv) > 1 else 'android/app/src/main/AndroidManifest.xml')
if not manifest.exists():
    raise SystemExit(f'AndroidManifest.xml not found: {manifest}')
ET.register_namespace('android', 'http://schemas.android.com/apk/res/android')
ns = '{http://schemas.android.com/apk/res/android}'
tree = ET.parse(manifest)
root = tree.getroot()
app = root.find('application')
if app is None:
    raise SystemExit('application element not found')
activity = next((x for x in app.findall('activity') if 'MainActivity' in (x.get(ns+'name') or '')), None)
if activity is None:
    raise SystemExit('MainActivity not found')
# Avoid duplicate filters when this script is rerun.
for old in list(activity.findall('intent-filter')):
    data = old.find('data')
    if data is not None and data.get(ns+'scheme') == 'gymtracker':
        activity.remove(old)
f = ET.SubElement(activity, 'intent-filter')
ET.SubElement(f, 'action', {ns+'name': 'android.intent.action.VIEW'})
ET.SubElement(f, 'category', {ns+'name': 'android.intent.category.DEFAULT'})
ET.SubElement(f, 'category', {ns+'name': 'android.intent.category.BROWSABLE'})
ET.SubElement(f, 'data', {ns+'scheme': 'gymtracker', ns+'host': 'auth', ns+'path': '/callback'})
tree.write(manifest, encoding='utf-8', xml_declaration=True)
print('Android email-confirmation deep link configured: gymtracker://auth/callback')
