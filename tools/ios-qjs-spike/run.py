"""Run the engine bundle in native QuickJS (pip install quickjs) and print timings. Compare with node_out.json if present.
   python tools/ios-qjs-spike/run.py   (after building out/engine.qjs.js)"""
import json, time, quickjs, os
d = os.path.dirname(__file__)
c = quickjs.Context(); t = time.time(); c.eval(open(d + '/out/engine.qjs.js').read()); print('load %.0f ms' % ((time.time() - t) * 1e3))
f = c.get('gw_handle')
for r in json.load(open(d + '/seq.json')):
    t = time.time(); s = f(json.dumps(r)); print(r['fn'], r.get('name', ''), '%.0f ms' % ((time.time() - t) * 1e3), len(s), 'B')
