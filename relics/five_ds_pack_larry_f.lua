-- 5D's Character Pack: exact card identity and mirror-safe per-player guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00403
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[62180201]=true,[75745607]=true}
 local targets={[78700060]=true}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
 local used=-1
 local function available() return used~=D.GetTurnCount() end
 local function mark() used=D.GetTurnCount() end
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
 reg(EVENT_CHAIN_END,flush)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_SUMMON_SUCCESS,function(e,p,eg)
 if not available() then return end
 for c in eg:Iter() do
  if face(c,p) and match(c,p) and c:IsSummonPlayer(p) and c:IsSummonType(SUMMON_TYPE_TRIBUTE) then
   local n=0 for mc in c:GetMaterial():Iter() do if mc:IsReason(REASON_RELEASE) then n=n+1 end end
   if n>=2 then queue(e,p) return end
  end
 end
end)
 end
end

-- 5D's Character Pack: exact card identity and mirror-safe per-player guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00404
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[78700060]=true}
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
 reg(EVENT_CHAIN_END,flush)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_TO_GRAVE,function(e,p,eg)
 if not available() then return end
 for c in eg:Iter() do
  local re=c:GetReasonEffect()
  if c:IsPreviousControler(1-p) and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==p and re and match(re:GetHandler(),p) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsReason(REASON_DESTROY) then queue(e,p) return end
 end
end)
 end
end

-- 5D's Character Pack: exact card identity and mirror-safe per-player guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00405
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[62180201]=true,[75745607]=true}
 local targets={[46173679]=true,[60764581]=true}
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
 reg(EVENT_CHAIN_END,flush)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_BATTLE_DAMAGE,function(e,p,eg,ep,ev)
 if not available() or ep~=(1-p) or ev<=0 then return end
 local a=D.GetAttacker() local t=D.GetAttackTarget()
 if (face(a,p) and match(a,p) and eg:IsContains(a)) or (face(t,p) and match(t,p) and eg:IsContains(t)) then queue(e,p) end
end)
 end
end
