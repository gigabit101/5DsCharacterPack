-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1004
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local cards={[41098335]=true,[22858242]=true}
 local function matches(c,p) return c and c:IsOwner(p) and cards[c:GetOriginalCodeRule()]==true end

 local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_UPDATE_ATTACK) e:SetTargetRange(LOCATION_MZONE,0)
 e:SetTarget(function(e,c) local p=e:GetHandlerPlayer() return matches(c,p) and c:IsControler(p) and c:IsFaceup() and (function() local f=D.GetFieldCard(p,LOCATION_FZONE,0) return f and f:IsFaceup() and f:IsOwner(p) and f:GetOriginalCodeRule()==78082039 and not f:IsDisabled() end)() end)
 e:SetValue(600) Duel.RegisterEffect(e,0)
 end
end

-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1005
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local used=-1
 local pending,busy=false,false
 local function available() return not busy and used~=D.GetTurnCount() end
 local function mark() used=D.GetTurnCount() end
 local function reward(e,p)
  if not available() then return end
  local codes={[78082039]=true,[35149085]=true}
  local function eligible(c) return c:IsOwner(p) and codes[c:GetOriginalCodeRule()]==true and c:IsAbleToHand() and not c:IsHasEffect(EFFECT_NECRO_VALLEY) end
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
 reg(EVENT_SPSUMMON_SUCCESS,function(e,p,eg,ep,ev,re,r,rp)
  if not available() then return end
  local ids={[22858242]=true}
  for c in eg:Iter() do if c:IsOwner(p) and c:IsControler(p) and c:IsSummonPlayer(p) and ids[c:GetOriginalCodeRule()] and c:IsSummonType(SUMMON_TYPE_SYNCHRO) then queue(e,p) return end end
 end)
 end
end

-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1006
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
  local ids={[41098335]=true}
  for c in eg:Iter() do if c:IsOwner(p) and c:IsControler(p) and c:IsSummonPlayer(p) and ids[c:GetOriginalCodeRule()] and (function() local f=D.GetFieldCard(p,LOCATION_FZONE,0) return f and f:IsFaceup() and f:IsOwner(p) and f:GetOriginalCodeRule()==78082039 and not f:IsDisabled() end)() then queue(e,p) return end end
 end)
 end
end
