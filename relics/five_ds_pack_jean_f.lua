-- 5D's Character Pack: exact original-card identity; native mirror-safe per-side guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00007
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[20351153]=true,[83957459]=true}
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
  local function eligible(c) return face(c,p) and source[c:GetOriginalCodeRule()]==true end
  local g=D.GetMatchingGroup(eligible,p,LOCATION_MZONE,0,nil)
  if #g==0 then return end
  Relic.Show() if not D.SelectYesNo(p,94) then return end
  D.Hint(HINT_SELECTMSG,p,HINTMSG_FACEUP) local c=g:Select(p,1,1,nil):GetFirst()
  if not c or not eligible(c) then return end
  mark() busy=true local q=Effect.CreateEffect(c) q:SetType(EFFECT_TYPE_SINGLE) q:SetCode(EFFECT_UPDATE_ATTACK) q:SetValue(500) q:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(q) Relic.Flash() busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)
 for _,code in ipairs({EVENT_SUMMON_SUCCESS,EVENT_SPSUMMON_SUCCESS}) do reg(code,function(e,p,eg)
  if not available() or D.GetFieldGroupCount(p,0,LOCATION_SZONE)==0 then return end
  for c in eg:Iter() do if match(c,p) and c:IsControler(p) and c:IsSummonPlayer(p) then queue(e,p) return end end
 end) end
 end
end

-- 5D's Character Pack: exact original-card identity; native mirror-safe per-side guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00008
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[49389523]=true,[77506119]=true,[13995824]=true}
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
  local function eligible(c) return c:IsControler(1-p) and c:IsFacedown() and c:IsDestructable() end
  local g=D.GetMatchingGroup(eligible,p,0,LOCATION_SZONE,nil)
  if #g==0 then return end
  Relic.Show() if not D.SelectYesNo(p,94) then return end
  D.Hint(HINT_SELECTMSG,p,HINTMSG_DESTROY) local c=g:Select(p,1,1,nil):GetFirst()
  if not c or not eligible(c) then return end
  mark() busy=true if D.Destroy(c,REASON_EFFECT)>0 then Relic.Flash() end busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_BATTLE_DAMAGE,function(e,p,eg,ep,ev)
  local c=D.GetAttacker()
  if available() and ep==(1-p) and ev>0 and face(c,p) and match(c,p) then queue(e,p) end
 end)
 end
end

-- 5D's Character Pack: exact original-card identity; native mirror-safe per-side guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00009
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[77506119]=true,[13995824]=true}
 local targets={}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
 local used=-1
 local function available() return used~=0 end
 local function mark() used=0 end
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local busy=false
 local function reward(e,p)
  if busy or not available() then return end
  local function eligible(c) return face(c,p) and source[c:GetOriginalCodeRule()]==true end
  local g=D.GetMatchingGroup(eligible,p,LOCATION_MZONE,0,nil)
  if #g==0 then return end
  Relic.Show() if not D.SelectYesNo(p,94) then return end
  D.Hint(HINT_SELECTMSG,p,HINTMSG_FACEUP) local c=g:Select(p,1,1,nil):GetFirst()
  if not c or not eligible(c) then return end
  mark() busy=true local q=Effect.CreateEffect(c) q:SetType(EFFECT_TYPE_SINGLE) q:SetCode(EFFECT_UPDATE_ATTACK) q:SetValue(700) q:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(q) Relic.Flash() busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,flush)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_SPSUMMON_SUCCESS,function(e,p,eg,ep,ev,re)
  local h=re and re:GetHandler()
  if not available() or not h or not h:IsOwner(p) or h:GetOriginalCodeRule()~=49389523 then return end
  for c in eg:Iter() do if match(c,p) and c:IsSummonPlayer(p) and c:IsControler(p) and c:IsSummonLocation(LOCATION_GRAVE) then queue(e,p) return end end
 end)
 end
end
