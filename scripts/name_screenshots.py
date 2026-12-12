"""Rename attachments exported by xcresulttool to their test-given names."""
import json
import os
import sys

folder = sys.argv[1]
manifest_path = os.path.join(folder, "manifest.json")
if not os.path.exists(manifest_path):
    sys.exit(0)
with open(manifest_path) as f:
    manifest = json.load(f)
for test in manifest:
    for attachment in test.get("attachments", []):
        exported = attachment.get("exportedFileName")
        name = attachment.get("suggestedHumanReadableName", exported)
        base = name.split("_")[0]
        ext = os.path.splitext(exported)[1]
        src = os.path.join(folder, exported)
        if os.path.exists(src):
            os.replace(src, os.path.join(folder, base + ext))
