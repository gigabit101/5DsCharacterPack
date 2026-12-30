-- 5D's Character Pack: exact card identity and mirror-safe per-player guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00300
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[5434080]=true}
 local targets={[5183693]=true,[97687912]=true,[79068663]=true}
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
  mark() busy=true Relic.Flash() D.Recover(p,500,REASON_EFFECT) busy=false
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
 local c=D.GetAttacker()
 if c and match(c,p) and face(c,p) and armed(c,p) and eg:IsContains(c) then queue(e,p) end
end)
 end
end

-- 5D's Character Pack: exact card identity and mirror-safe per-player guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00301
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[79068663]=true}
 local targets={[5183693]=true,[97687912]=true}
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
 reg(EVENT_DAMAGE,function(e,p,eg,ep,ev,re,r,rp)
  if available() and ep==(1-p) and ev>0 and r&REASON_EFFECT~=0 and rp==p and re and match(re:GetHandler(),p) then queue(e,p) end
 end)
 end
end

-- 5D's Character Pack: exact card identity and mirror-safe per-player guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00302
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[5434080]=true}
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

 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,flush)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_ATTACK_ANNOUNCE,function(e,p)
  local c,t=D.GetAttacker(),D.GetAttackTarget()
  if not available() or not match(c,p) or not armed(c,p) or not t or not t:IsControler(1-p) then return end
  mark() local f=Effect.CreateEffect(c) f:SetType(EFFECT_TYPE_SINGLE) f:SetCode(EFFECT_UPDATE_ATTACK) f:SetValue(800) f:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(f) Relic.Flash()
 end)
 end
end
