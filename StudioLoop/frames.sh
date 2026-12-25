set -eu
ffmpeg -loglevel error -y -i ../Utilities/Demo.mov -frames:v 1 base.png
ffmpeg -loglevel error -y -i ../Utilities/Demo.mov -vf crop=144:144:88:168 -start_number 0 f%d.png
PYTHONPATH=../.lib python3 - <<'PY'
from PIL import Image
import glob
for f in glob.glob('f*.png'):
 Image.open(f).quantize(32).save(f)
PY
