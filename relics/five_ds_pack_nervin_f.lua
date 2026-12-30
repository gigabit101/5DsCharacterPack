-- 5D's Character Pack: exact card identity and mirror-safe per-player guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00303
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[81843628]=true,[79106360]=true}
 local targets={}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
 local function armed(c,p) return face(c,p) and c:GetEquipGroup():IsExists(function(ec) local k=ec:GetOriginalCodeRule() return ec:IsOwner(p) and ec:IsControler(p) and ec:IsFaceup() and ec:GetEquipTarget()==c and (k==5183693 or k==97687912 or k==79068663) end,1,nil) end
 local used=-1
 local function available() return used~=D.GetTurnCount() end
 local function mark() used=D.GetTurnCount() end
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local busy=false
 local function reward(e,p)
  if busy or not available() then return end
  mark() busy=true Relic.Flash() D.Recover(p,450,REASON_EFFECT) busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,flush)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_TO_GRAVE,function(e,p,eg)
 if not available() then return end
 for c in eg:Iter() do local re=c:GetReasonEffect() if c:IsOwner(1-p) and c:IsPreviousControler(1-p) and c:IsPreviousLocation(LOCATION_DECK) and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==p and re and match(re:GetHandler(),p) then queue(e,p) return end end
end)
 end
end

-- 5D's Character Pack: exact card identity and mirror-safe per-player guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00304
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[31812496]=true,[47372349]=true}
 local targets={}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
 local function armed(c,p) return face(c,p) and c:GetEquipGroup():IsExists(function(ec) local k=ec:GetOriginalCodeRule() return ec:IsOwner(p) and ec:IsControler(p) and ec:IsFaceup() and ec:GetEquipTarget()==c and (k==5183693 or k==97687912 or k==79068663) end,1,nil) end
 local used=-1
 local function available() return used~=D.GetTurnCount() end
 local function mark() used=D.GetTurnCount() end
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local busy=false
 local function reward(e,p)
  if busy or not available() then return end
  mark() busy=true Relic.Flash() D.Damage(1-p,350,REASON_EFFECT) busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,flush)
 reg(EVENT_DAMAGE_STEP_END,flush)
 local defender=nil
 reg(EVENT_BATTLED,function(e,p)
  local c,t=D.GetAttacker(),D.GetAttackTarget()
  if available() and c and c:IsControler(1-p) and match(t,p) and face(t,p) and t:IsDefensePos() and not t:IsStatus(STATUS_BATTLE_DESTROYED) then defender=t else defender=nil end
 end)
 reg(EVENT_DAMAGE_STEP_END,function(e,p)
  local t=defender defender=nil
  if available() and match(t,p) and face(t,p) and t:IsDefensePos() and not t:IsStatus(STATUS_BATTLE_DESTROYED) then reward(e,p) end
 end)
 end
end

-- 5D's Character Pack: exact card identity and mirror-safe per-player guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00305
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[31812496]=true}
 local targets={}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
 local function armed(c,p) return face(c,p) and c:GetEquipGroup():IsExists(function(ec) local k=ec:GetOriginalCodeRule() return ec:IsOwner(p) and ec:IsControler(p) and ec:IsFaceup() and ec:GetEquipTarget()==c and (k==5183693 or k==97687912 or k==79068663) end,1,nil) end
 local used=-1
 local function available() return used~=0 end
 local function mark() used=0 end
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local busy=false
 local function reward(e,p)
  if busy or not available() then return end
  if D.GetFieldGroupCount(p,LOCATION_DECK,0)<2 or not D.IsPlayerCanDraw(p,1) then return end
  mark() busy=true Relic.Flash() D.Draw(p,1,REASON_EFFECT) busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,flush)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_BATTLE_DAMAGE,function(e,p,eg,ep,ev)
  if not available() or ep~=(1-p) or ev<=0 then return end
  local a,t=D.GetAttacker(),D.GetAttackTarget()
  if a and a:IsControler(1-p) and match(t,p) and face(t,p) and t:IsDefensePos() and eg:IsContains(t) and D.IsExistingMatchingCard(function(c) return c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:GetOriginalCodeRule()==16762927 end,p,LOCATION_SZONE,0,1,nil) then queue(e,p) end
 end)
 end
end
