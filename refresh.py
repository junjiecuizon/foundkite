import json
from pathlib import Path
root = Path(__file__).resolve().parent
data = json.loads((root / 'trials.json').read_text(encoding='utf8'))
viewer = root / 'Formation.html'
html = viewer.read_text(encoding='utf8')
start = html.index('const data=') + len('const data=')
end = html.index(';\nconst names=', start)
viewer.write_text(html[:start]+json.dumps(data,ensure_ascii=False,separators=(',',':'))+html[end:],encoding='utf8')
