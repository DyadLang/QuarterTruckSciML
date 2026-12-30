"""Recompute deck evidence from saved CSVs, without a Julia installation."""
import csv
import json
import math
import re
from pathlib import Path

root = Path(__file__).resolve().parents[1] / "runs"
record = json.loads((root / "run_record.json").read_text())
runs = {r["id"]:r for r in record["runs"]}

def read(name):
    with (root / (name+".csv")).open() as f:
        return [{k:float(v) for k,v in row.items()} for row in csv.DictReader(f)]

def metric(run, key, value, unit=""):
    assert math.isfinite(value)
    runs[run]["metrics"][key] = dict(value=value, unit=unit)

def score(name, road, key):
    assert len(road)==1001
    total = 0
    positions = []
    with (root / (name+".csv")).open("w") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["time","reference","prediction","error","accumulated","position_mm"])
        for i,row in enumerate(road):
            assert math.isclose(row["timestamp"],i/100)
            ref = row["driver_a_truth"]
            pred = row["driver_a_"+key]
            err = pred-ref
            positions.append(1000*(row["driver_s_"+key]-row["driver_s_truth"]))
            total += err**2
            # Fixed denominator gives the contribution to the full record RMS.
            w.writerow([row["timestamp"],ref,pred,err,math.sqrt(total/len(road)),positions[-1]])
    rms = math.sqrt(total/len(road))
    metric(name,"rmse",rms,"m/s²")
    metric(name,"position",math.sqrt(sum(x*x for x in positions)/len(positions)),"mm")
    return rms

a = read("road")
b = read("candidate_road")
assert all(x[k]==y[k] for x,y in zip(a,b) for k in ["timestamp","road_s","driver_a_truth","driver_a_linear"])
linear = score("linear",a,"linear")
adam = score("neural",a,"nn")
candidate = score("candidate",b,"nn")
assert 0 < adam < linear/2
metric("linear","limit",linear/2,"m/s²")
metric("neural","reduction",100*(1-adam/linear),"%")
metric("candidate","change",100*(candidate/adam-1),"%")
assert candidate < adam and runs["candidate"]["metrics"]["position"]["value"] > runs["neural"]["metrics"]["position"]["value"]
log = (root/"diagnostics.txt").read_text()
for key, pattern in [("gradient",r"g_residual=([0-9.e+-]+)"),("loss",r"objective=([0-9.e+-]+)"),("steps",r"OptimizationStats\((\d+)")]:
    metric("candidate",key,float(re.search(pattern,log)[1]))
assert "MaxIters" in log and runs["candidate"]["metrics"]["gradient"]["value"] > 1e-8
times = {}
for name in ["base","fast"]:
    data = read(name)
    assert data[0]["iteration"]==1 and data[0]["elapsed"]==0
    row = next(r for r in data if r["iteration"]==300)
    times[name] = row["elapsed"]
    if name=="fast":
        with (root/"window.csv").open("w") as f:
            w = csv.DictWriter(f,fieldnames=list(row),lineterminator="\n")
            w.writeheader()
            w.writerows(r for r in data if r["iteration"]<=300)
    metric(name,"elapsed",row["elapsed"],"s")
    metric(name,"loss",row["loss"])
    metric(name,"iterations",row["iteration"])
    metric(name,"final",data[-1]["loss"])
    metric(name,"steps",data[-1]["iteration"])
assert 9 < times["base"]/times["fast"] < 12
assert abs(runs["base"]["metrics"]["loss"]["value"]-runs["fast"]["metrics"]["loss"]["value"]) < .001
metric("fast","speed",times["base"]/times["fast"],"×")
(root/"run_record.json").write_text(json.dumps(record,indent=2)+"\n")
print(linear,adam,candidate,times)
