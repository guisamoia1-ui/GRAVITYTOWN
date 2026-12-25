# movimento.py: só o que os cenários usam. A linha do tempo dos filmes não faz parte da biblioteca.
import numpy as np
T = np.arange(0, 1.0, 1 / 30)


def sv(x):
    x = np.clip(x, 0, 1); return x * x * (3 - 2 * x)


def janela(a, b, e=.2, s=.2):
    return sv((T - a) / max(e, 1e-6)) * (1 - sv((T - b) / max(s, 1e-6)))
