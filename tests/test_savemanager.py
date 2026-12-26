import os, shutil, sys, json
sys.path.insert(0, os.path.join(os.path.dirname(__file__), 'pylibs'))
from lupa import LuaRuntime
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
src = open(os.path.join(ROOT, 'mod/TJ20Plus/Scripts/SaveManager.lua'), encoding='utf-8').read()
L = LuaRuntime(unpack_returned_tuples=True)
M = L.execute(src)
out = 'C:/Users/Public/TJ20Plus-test-saves'
shutil.rmtree(out, ignore_errors=True)
os.makedirs(out)
M.Init(out.replace('\\', '/'))
assert M.MAX_SLOTS == 6
base = dict(money=1234, upgrades=5, rescue_lines=2, quota=1500, quota_earned=900,
            flights_left=2, cycle=3, day=4, here_biome=1, here_sky=2, day_sky=3,
            selected_contract=1, fired=0, host_served=20, host_fixed=3, host_falls=1)
def py(lua_table):
    if lua_table is None: return None
    return {k: py(v) for k, v in lua_table.items()} if hasattr(lua_table, 'items') else lua_table
# empty
assert len(list(M.List().values())) == 0
assert M.NextFreeSlot() == 1
# create
sid, meta = M.Create(L.table_from(base), 1000, '1.0.0-27472029', '4.0.0')
assert sid == 1 and meta.updated == 1000, (sid, py(meta))
lst = list(M.List().values()); assert len(lst) == 1 and lst[0]['valid'] and lst[0].snapshot.money == 1234
# 2nd and 6th
sid2,_ = M.Create(L.table_from(base), 1001, '1.0.0-27472029', '4.0.0'); assert sid2 == 2
M.Delete(2); assert M.NextFreeSlot() == 2
sid2,_ = M.Create(L.table_from(base), 1002, '1.0.0-27472029', '4.0.0'); assert sid2 == 2
for i in range(3, 7):
    s,_ = M.Create(L.table_from(base), 1000+i, '1.0.0-27472029', '4.0.0'); assert s == i
s, err = M.Create(L.table_from(base), 1009, '1.0.0-27472029', '4.0.0'); assert s is None and 'full' in err
assert len(list(M.List().values())) == 6
# overwrite preserves created, writes backup
changed = dict(base); changed['money'] = 98765; changed['day'] = 9
meta = M.Overwrite(1, L.table_from(changed), 2000, '1.0.0-27472029', '4.0.0')
assert meta.created == 1000 and meta.updated == 2000, py(meta)
s1, info = M.Get(1); assert s1.money == 98765 and s1.day == 9
bak = M.GetBackupPath(1).replace('/', os.sep)
assert os.path.exists(bak)
textbak = open(bak, encoding='utf-8').read(); assert 'money=1234\n' in textbak and 'money=98765' not in textbak
# guard
assert M.WriteGuard(L.table_from(changed), 3000, '1.0.0-27472029', '4.0.0')
assert 'money=98765' in open(M.GetGuardPath().replace('/', os.sep), encoding='utf-8').read()
# invalid values rejected and old file untouched
bad = dict(base); bad['money'] = -1
s, err = M.Overwrite(1, L.table_from(bad), 4000, 'b', '4.0.0'); assert s is None and 'out of range' in err
assert M.Get(1)[0].money == 98765
# delete keeps .bak and frees slot 4
assert M.Delete(4) is True
assert not os.path.exists(M.GetSlotPath(4).replace('/', os.sep))
assert os.path.exists(M.GetBackupPath(4).replace('/', os.sep))
assert M.NextFreeSlot() == 4
missing = dict(base); del missing['day']
s, err = M.Create(L.table_from(missing), 5000, 'b', '4.0.0'); assert s is None and 'missing field: day' in err
# rejected creation must not consume the free slot
assert M.NextFreeSlot() == 4
# corrupt a slot
open(os.path.join(out, 'slot-03.tjsave'), 'w', encoding='utf-8').write('garbage<script>')
sa, ia = M.Get(3); assert sa is None and 'signature' in ia
lst = list(M.List().values()); assert any(x['id'] == 3 and not x['valid'] for x in lst)
# overwrite corrupt slot allowed; created reset to now
meta = M.Overwrite(3, L.table_from(base), 6000, 'b', '4.0.0'); assert meta.created == 6000
assert M.Get(3)[0].money == 1234
# optional host stats default zero
minimal = {k: v for k, v in base.items() if not k.startswith('host_')}
s4,_ = M.Create(L.table_from(minimal), 7000, 'b', '4.0.0'); assert s4 == 4
assert M.Get(4)[0].host_served == 0
# weird decimal should not parse as number? Lua tonumber('12.5')=12.5 -> int rounding 13; reject non-integral to avoid silent corruption
print('savemanager tests OK')
