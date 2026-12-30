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
