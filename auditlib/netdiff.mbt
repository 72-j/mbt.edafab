// netdiff: 两版网表对拍(改版审计面)——网名集差(增/删)+成员集差
// (每网新增/移除成员)。判词 PASS=连通性零差异。

///|
/// 一网成员集变化。
pub struct NetChange {
  net : String
  added : Array[String] // 新版多出的成员
  removed : Array[String] // 旧版有而新版无的成员
}

///|
/// 对拍报告: added/removed=网名集差; changed=两版皆有但成员集异。
/// pub(all): command 包判词行直读差异数。
pub(all) struct NetDiff {
  added : Array[String]
  removed : Array[String]
  changed : Array[NetChange]
}

///|
/// 两版网表对拍(成员比=集合比, 序不敏感; 网名序=旧版首见序优先)。
pub fn diff_netlists(
  old_blocks : Array[NetBlock],
  new_blocks : Array[NetBlock],
) -> NetDiff {
  let old_map : Map[String, Array[String]] = Map([])
  let old_names : Array[String] = []
  for b in old_blocks {
    match old_map.get(b.name) {
      Some(m) =>
        for x in b.members {
          m.push(x)
        }
      None => {
        let m : Array[String] = []
        for x in b.members {
          m.push(x)
        }
        old_map[b.name] = m
        old_names.push(b.name)
      }
    }
  }
  let new_map : Map[String, Array[String]] = Map([])
  let new_names : Array[String] = []
  for b in new_blocks {
    match new_map.get(b.name) {
      Some(m) =>
        for x in b.members {
          m.push(x)
        }
      None => {
        let m : Array[String] = []
        for x in b.members {
          m.push(x)
        }
        new_map[b.name] = m
        new_names.push(b.name)
      }
    }
  }
  let removed : Array[String] = []
  for n in old_names {
    if !new_map.contains(n) {
      removed.push(n)
    }
  }
  let added : Array[String] = []
  for n in new_names {
    if !old_map.contains(n) {
      added.push(n)
    }
  }
  let changed : Array[NetChange] = []
  for n in old_names {
    match (old_map.get(n), new_map.get(n)) {
      (Some(om), Some(nm)) => {
        let gained : Array[String] = []
        for x in nm {
          if !om.contains(x) {
            gained.push(x)
          }
        }
        let lost : Array[String] = []
        for x in om {
          if !nm.contains(x) {
            lost.push(x)
          }
        }
        if gained.length() > 0 || lost.length() > 0 {
          changed.push({ net: n, added: gained, removed: lost, })
        }
      }
      _ => () // 增/删网已在 added/removed 面
    }
  }
  { added, removed, changed, }
}

///|
/// 判读: 零差异(增/删/成员变全空)=真。
pub fn NetDiff::is_identical(self : NetDiff) -> Bool {
  self.added.length() == 0 &&
  self.removed.length() == 0 &&
  self.changed.length() == 0
}
