-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1023
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)

 local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_UPDATE_ATTACK) e:SetTargetRange(LOCATION_MZONE,0)
 e:SetTarget(function(e,c) local p=e:GetHandlerPlayer() return c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:GetOriginalCodeRule()==2137678 and ((function() local f=D.GetFieldCard(p,LOCATION_FZONE,0) return f and f:IsFaceup() and f:IsOwner(p) and f:GetOriginalCodeRule()==67328336 and not f:IsDisabled() end)()) end)
 e:SetValue(500) Duel.RegisterEffect(e,0)
 end
end

-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1024
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)

 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local used=-1
 local pending,busy=false,false
 local function available() return not busy and used~=0 end
 local function mark() used=0 end
 local function reward(e,p)
  if not available() then return end
  if D.GetFieldGroupCount(p,LOCATION_DECK,0)<2 then return end mark() busy=true Relic.Flash() D.Draw(p,1,REASON_EFFECT) busy=false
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
  for c in eg:Iter() do if c:IsOwner(p) and c:IsPreviousControler(p) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:GetOriginalCodeRule()==67328336 and c:IsLocation(LOCATION_GRAVE) and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==(1-p) then queue(e,p) return end end
 end)

 end
end

-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1025
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)

 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local used=-1
 local pending,busy=false,false
 local function available() return not busy and used~=0 end
 local function mark() used=0 end
 local function reward(e,p)
  if not available() then return end
  mark() busy=true Relic.Flash() D.Recover(p,1000,REASON_EFFECT) busy=false
 end
 local function queue(e,p)
  if not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_SPSUMMON_SUCCESS,function(e,p,eg,ep,ev,re,r,rp)
  if not available() then return end
  for c in eg:Iter() do if c:IsOwner(p) and c:IsControler(p) and c:IsSummonPlayer(p) and c:GetOriginalCodeRule()==4545683 then queue(e,p) return end end
 end)

 end
end
