-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1106
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)

 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local used=-1
 local pending,busy=false,false
 local function available() return not busy and used~=D.GetTurnCount() end
 local function mark() used=D.GetTurnCount() end
 local function reward(e,p)
  if not available() then return end
  mark() busy=true Relic.Flash() D.Recover(p,700,REASON_EFFECT) busy=false
 end
 local function queue(e,p)
  if not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_CONTROL_CHANGED,function(e,p,eg,ep,ev,re,r,rp)
  if not available() then return end
  for c in eg:Iter() do if c:IsOwner(p) and c:IsPreviousControler(p) and c:IsControler(1-p) and c:IsFaceup() and c:GetOriginalCodeRule()==35984222 then queue(e,p) return end end
 end)

 end
end

-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1107
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)

 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local used=-1
 local pending,busy=false,false
 local function available() return not busy and used~=0 end
 local function mark() used=0 end
 local function reward(e,p)
  if not available() then return end

  local function eligible(c) return c:IsOwner(p) and c:GetOriginalCodeRule()==31036355 and c:IsAbleToHand() and not c:IsHasEffect(EFFECT_NECRO_VALLEY) end
  local g=D.GetMatchingGroup(eligible,p,LOCATION_GRAVE,0,nil)
  if #g==0 then return end
  Relic.Show() if not D.SelectYesNo(p,94) then return end
  D.Hint(HINT_SELECTMSG,p,HINTMSG_ATOHAND) local c=g:Select(p,1,1,nil):GetFirst()
  if not c or not eligible(c) then return end
  mark() busy=true if D.SendtoHand(c,p,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then Relic.Flash() D.ConfirmCards(1-p,c) end busy=false
 end
 local function queue(e,p)
  if not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)


 local links={}
 reg(EVENT_CHAINING,function(e,p,eg,ep,ev,re,r,rp) if rp==p and re and re:GetHandler() and re:GetHandler():IsOwner(p) and re:GetHandler():GetOriginalCodeRule()==67169062 then links[ev]=true end end)
 reg(EVENT_CHAIN_NEGATED,function(e,p,eg,ep,ev) links[ev]=nil end)
 reg(EVENT_CHAIN_DISABLED,function(e,p,eg,ep,ev) links[ev]=nil end)
 reg(EVENT_CHAIN_SOLVED,function(e,p,eg,ep,ev) local ok=links[ev] links[ev]=nil if ok and available() then pending=true end end)
 reg(EVENT_CHAIN_END,function() links={} end)
 end
end

-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1108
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
 reg(EVENT_SUMMON_SUCCESS,function(e,p,eg,ep,ev,re,r,rp)
  if not available() then return end
  for c in eg:Iter() do if c:IsOwner(p) and c:IsControler(p) and c:IsSummonPlayer(p) and c:GetOriginalCodeRule()==35984222 and c:IsSummonType(SUMMON_TYPE_TRIBUTE) then queue(e,p) return end end
 end)

 end
end
