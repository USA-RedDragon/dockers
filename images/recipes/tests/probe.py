"""Require the same-release prebuilt Vue frontend needed by signed-in views."""
import json
from pathlib import Path

root = Path('/opt/recipes')
static = root / 'cookbook/static/vue'
stats = json.loads((root / 'vue/webpack-stats.json').read_text())
assert stats['status'] == 'done'
for name in ('recipe_search_view', 'recipe_view'):
    chunk = stats['chunks'][name]
    assert chunk and any(x.endswith('.js') for x in chunk), name
    for asset in chunk:
        assert asset in stats['assets'] and (static / asset).stat().st_size > 0, asset
assert (root / 'cookbook/templates/sw.js').stat().st_size > 1000
print('Tandoor built Vue search, recipe and service-worker assets verified')
