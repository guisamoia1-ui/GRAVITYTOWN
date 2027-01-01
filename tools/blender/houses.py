"""All houses and civic facades of the first island: `blend.sh houses [VA1 VB2 ...]`. Shared parts: houses_lib.py; the designs:
houses_va.py (market streets), houses_vb.py (terraces), houses_vc.py (civic), houses_vt.py (on the open halls), houses_vd.py (western hill), houses_ve.py (those that break the row)."""
import importlib
import os
import sys
sys.path.insert(0, os.path.dirname(__file__))
from houses_lib import *

if __name__ == "__main__":
    for part in ("va", "vb", "vc", "vt", "vd", "ve"):
        if os.path.exists(os.path.join(os.path.dirname(__file__), "houses_%s.py" % part)):
            for make in importlib.import_module("houses_" + part).ALL:
                if wanted(make.__name__):
                    reset()
                    make()
