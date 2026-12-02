import pickle
f = pickle.load(open(r"E:\ports\iw7-survival\test\scripts.pkl", "rb"))
for x in f:
    if b"europa" in x[1] or x[1] in (b"scripts/sp/load",): print(hex(x[0]), x[1], x[2:5], hex(x[5]), hex(x[6]))
