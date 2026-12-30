-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1020
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)

 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local used=-1
 local pending,busy=false,false
 local function available() return not busy and used~=D.GetTurnCount() end
 local function mark() used=D.GetTurnCount() end
 local function reward(e,p)
  if not available() then return end
  mark() busy=true Relic.Flash() D.Recover(p,600,REASON_EFFECT) busy=false
 end
 local function queue(e,p)
  if not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_DESTROYED,function(e,p,eg,ep,ev,re,r,rp)
  if not available() then return end
  for c in eg:Iter() do if c:IsOwner(p) and c:IsPreviousControler(p) and c:GetOriginalCodeRule()==75733063 and c:IsLocation(LOCATION_GRAVE) and c:IsReason(REASON_BATTLE) then queue(e,p) return end end
 end)

 end
end
