// ===== typed 产物（再生：moonx thy1016/space@latest；禁手写）=====

// ===== placement_space typed 产物（gen emit_typed_space 生成；禁手写）=====

///|
pub(all) enum PlacementState {
  Survey
  Planned
  MoveBatch
  Barrier
  Verify
  Drc
  Done
  Halted
}

///|
pub fn PlacementState::initial() -> PlacementState {
  Survey
}

///|
pub(all) enum PlacementEvent {
  StateLoaded(Int)
  UserApprove(String)
  BatchOk(String, Int)
  BatchRetry(String)
  BatchDead
  PersistOk
  PersistTimeout
  NetlistDrift
  NextBatch(String)
  AllDone
  DrcGreen(String)
  DrcErrors
}

///|
pub(all) enum PlacementEffect {
  EdaMove(String)
  EdaPersist
  EdaNetlist
  EdaDrc
}

///|
pub(all) struct PlacementCtx {
  batch_id : String?
  coverage : Int?
  note : String?
}

///|
pub fn PlacementState::step(
  self : PlacementState,
  ctx : PlacementCtx,
  event : PlacementEvent,
  guards : (String, PlacementCtx) -> Bool,
) -> (PlacementState, PlacementCtx, PlacementEffect?)? {
  ignore(guards)
  match (self, event) {
    (Survey, StateLoaded(coverage)) => {
      let next_ctx : PlacementCtx = { ..ctx, coverage: Some(coverage), }
      Some((Planned, next_ctx, None))
    }
    (Planned, UserApprove(batch_id)) => {
      let next_ctx : PlacementCtx = { ..ctx, batch_id: Some(batch_id), }
      Some((MoveBatch, next_ctx, Some(EdaMove(batch_id))))
    }
    (MoveBatch, BatchOk(batch_id, coverage)) => {
      let next_ctx : PlacementCtx = {
        ..ctx,
        batch_id: Some(batch_id),
        coverage: Some(coverage),
      }
      Some((Barrier, next_ctx, Some(EdaPersist)))
    }
    (MoveBatch, BatchRetry(batch_id)) => {
      let next_ctx : PlacementCtx = { ..ctx, batch_id: Some(batch_id), }
      Some((MoveBatch, next_ctx, Some(EdaMove(batch_id))))
    }
    (MoveBatch, BatchDead) => Some((Halted, ctx, None))
    (Barrier, PersistOk) => Some((Verify, ctx, Some(EdaNetlist)))
    (Barrier, PersistTimeout) => Some((Halted, ctx, None))
    (Verify, NetlistDrift) => Some((Halted, ctx, None))
    (Verify, NextBatch(batch_id)) => {
      let next_ctx : PlacementCtx = { ..ctx, batch_id: Some(batch_id), }
      Some((MoveBatch, next_ctx, Some(EdaMove(batch_id))))
    }
    (Verify, AllDone) => Some((Drc, ctx, Some(EdaDrc)))
    (Drc, DrcGreen(note)) => {
      let next_ctx : PlacementCtx = { ..ctx, note: Some(note), }
      Some((Done, next_ctx, None))
    }
    (Drc, DrcErrors) => Some((Halted, ctx, None))
    (_, _) => None
  }
}
