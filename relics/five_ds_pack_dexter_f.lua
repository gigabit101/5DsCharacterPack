-- 5D's Character Pack: exact card identity and mirror-safe per-player guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00200
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[84430950]=true,[22609617]=true}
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
  mark() busy=true Relic.Flash() D.Damage(1-p,300,REASON_EFFECT) busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,flush)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_BATTLE_DESTROYING,function(e,p,eg)
 local c=D.GetAttacker() local t=D.GetAttackTarget()
 if available() and c and eg:IsContains(c) and match(c,p) and face(c,p) and c:GetEquipCount()>0 and t and t:IsPreviousPosition(POS_DEFENSE) and t:IsPreviousControler(1-p) then queue(e,p) end
 end)
 end
end

-- 5D's Character Pack: exact card identity and mirror-safe per-player guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00201
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[83746708]=true,[56747793]=true}
 local targets={[84430950]=true,[22609617]=true}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
 local used=-1
 local function available() return used~=D.GetTurnCount() end
 local function mark() used=D.GetTurnCount() end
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
 reg(EVENT_TO_GRAVE,function(e,p,eg)
 if not available() or not D.IsExistingMatchingCard(function(c) return face(c,p) and targets[c:GetOriginalCodeRule()]==true end,p,LOCATION_MZONE,0,1,nil) then return end
 for c in eg:Iter() do if match(c,p) and c:IsPreviousControler(p) and c:IsPreviousLocation(LOCATION_SZONE) and c:IsReason(REASON_DESTROY) and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==(1-p) then queue(e,p) return end end
 end)
 end
end

-- 5D's Character Pack: exact card identity and mirror-safe per-player guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00202
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[84430950]=true,[22609617]=true}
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
  mark() busy=true Relic.Flash() D.Recover(p,800,REASON_EFFECT) busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,flush)
 reg(EVENT_DAMAGE_STEP_END,flush)
 local count=0 local turn=-1
 reg(EVENT_ATTACK_ANNOUNCE,function(e,p)
 local c=D.GetAttacker()
 if not available() or not D.IsTurnPlayer(p) or not match(c,p) or not face(c,p) then return end
 if turn~=D.GetTurnCount() then count=0 turn=D.GetTurnCount() end
 count=count+1 if count>=2 then queue(e,p) end
 end)
 end
end
