-- 5D's Character Pack: exact original-card identity; native mirror-safe per-side guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b0000d
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[40666140]=true,[13455953]=true,[77060848]=true}
 local targets={}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
 local used=-1
 local function available() return used~=D.GetTurnCount() end
 local function mark() used=D.GetTurnCount() end
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local busy=false
 local function reward(e,p)
  if busy or not available() then return end
  if D.GetFieldGroupCount(p,LOCATION_DECK,0)<2 or D.GetFieldGroupCount(p,LOCATION_HAND,0)>3 then return end
  if not D.IsPlayerCanDraw(p,1) then return end
  mark() busy=true Relic.Flash() D.Draw(p,1,REASON_EFFECT) busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)
 local links={}
 reg(EVENT_CHAINING,function(e,p,eg,ep,ev,re,r,rp) if rp==p and re and match(re:GetHandler(),p) then links[ev]=true end end)
 reg(EVENT_CHAIN_NEGATED,function(e,p,eg,ep,ev) links[ev]=nil end)
 reg(EVENT_CHAIN_DISABLED,function(e,p,eg,ep,ev) links[ev]=nil end)
 reg(EVENT_CHAIN_SOLVED,function(e,p,eg,ep,ev) local ok=links[ev] links[ev]=nil if ok and available() then pending=true end end)
 reg(EVENT_CHAIN_END,function() links={} end)
 end
end

-- 5D's Character Pack: exact original-card identity; native mirror-safe per-side guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b0000e
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[67098114]=true}
 local targets={}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
 local used=-1
 local function available() return used~=D.GetTurnCount() end
 local function mark() used=D.GetTurnCount() end
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local busy=false
 local function reward(e,p)
  if busy or not available() then return end
  mark() busy=true Relic.Flash() D.Recover(p,600,REASON_EFFECT) busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)
 local links={}
 reg(EVENT_CHAINING,function(e,p,eg,ep,ev,re,r,rp) if rp==p and re and match(re:GetHandler(),p) and face(re:GetHandler(),p) then links[ev]=true end end)
 reg(EVENT_CHAIN_NEGATED,function(e,p,eg,ep,ev) links[ev]=nil end)
 reg(EVENT_CHAIN_DISABLED,function(e,p,eg,ep,ev) links[ev]=nil end)
 reg(EVENT_CHAIN_SOLVED,function(e,p,eg,ep,ev) local ok=links[ev] links[ev]=nil if ok and available() then pending=true end end)
 reg(EVENT_CHAIN_END,function() links={} end)
 end
end

-- 5D's Character Pack: exact original-card identity; native mirror-safe per-side guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b0000f
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[67098114]=true}
 local targets={[15286412]=true,[89792713]=true,[55154048]=true}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
 local used=-1
 local function available() return used~=0 end
 local function mark() used=0 end
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local busy=false
 local function reward(e,p)
  if busy or not available() then return end
  local function eligible(c) return c:IsOwner(p) and targets[c:GetOriginalCodeRule()]==true and not c:IsHasEffect(EFFECT_NECRO_VALLEY) and c:IsAbleToHand() end
  local g=D.GetMatchingGroup(eligible,p,LOCATION_GRAVE,0,nil)
  if #g==0 then return end
  Relic.Show() if not D.SelectYesNo(p,94) then return end
  D.Hint(HINT_SELECTMSG,p,HINTMSG_ATOHAND) local c=g:Select(p,1,1,nil):GetFirst()
  if not c or not eligible(c) then return end
  mark() busy=true if D.SendtoHand(c,p,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then Relic.Flash() D.ConfirmCards(1-p,c) end busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_SPSUMMON_SUCCESS,function(e,p,eg)
  if not available() then return end
  for c in eg:Iter() do if match(c,p) and c:IsControler(p) and c:IsSummonPlayer(p) and c:IsSummonType(SUMMON_TYPE_SYNCHRO) then queue(e,p) return end end
 end)
 end
end
