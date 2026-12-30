-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1007
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local used=-1
 local pending,busy=false,false
 local function available() return not busy and used~=D.GetTurnCount() end
 local function mark() used=D.GetTurnCount() end
 local function reward(e,p)
  if not available() then return end
  mark() busy=true Relic.Flash() D.Recover(p,400,REASON_EFFECT) busy=false
 end
 local function queue(e,p)
  if not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_DAMAGE,function(e,p,eg,ep,ev,re,r,rp)
  if not available() then return end
  local h=re and re:GetHandler()
  if ep==(1-p) and ev>0 and (r&REASON_EFFECT)~=0 and rp==p and h and h:IsOwner(p) and (h:GetOriginalCodeRule()==26293219 or h:GetOriginalCodeRule()==63804806) then queue(e,p) end
 end)
 end
end

-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1008
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local used=-1
 local pending,busy=false,false
 local function available() return not busy and used~=0 end
 local function mark() used=0 end
 local function reward(e,p)
  if not available() then return end
  local function eligible(c) return c:IsOwner(p) and c:IsFaceup() and c:GetOriginalCodeRule()==99899504 and c:IsAbleToGrave() end
  local g=D.GetMatchingGroup(eligible,p,LOCATION_REMOVED,0,nil)
  if #g==0 then return end
  Relic.Show() if not D.SelectYesNo(p,94) then return end
  D.Hint(HINT_SELECTMSG,p,HINTMSG_TOGRAVE) local c=g:Select(p,1,1,nil):GetFirst()
  if not c or not eligible(c) then return end
  mark() busy=true if D.SendtoGrave(c,REASON_EFFECT)>0 and c:IsLocation(LOCATION_GRAVE) then Relic.Flash() end busy=false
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
  local ids={[63804806]=true}
  for c in eg:Iter() do if c:IsOwner(p) and c:IsControler(p) and c:IsSummonPlayer(p) and ids[c:GetOriginalCodeRule()] then queue(e,p) return end end
 end)
 end
end

-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1009
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local used=-1
 local pending,busy=false,false
 local function available() return not busy and used~=0 end
 local function mark() used=0 end
 local function reward(e,p)
  if not available() then return end
  mark() busy=true Relic.Flash() D.Recover(p,800,REASON_EFFECT) busy=false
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
  local ids={[63804806]=true}
  for c in eg:Iter() do if c:IsOwner(p) and c:IsControler(p) and c:IsSummonPlayer(p) and ids[c:GetOriginalCodeRule()] then queue(e,p) return end end
 end)
 end
end
