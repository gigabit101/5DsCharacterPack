-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1109
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)

 local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_UPDATE_DEFENSE) e:SetTargetRange(LOCATION_MZONE,0)
 e:SetTarget(function(e,c) local p=e:GetHandlerPlayer() return c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and (c:GetOriginalCodeRule()==66690411) and (D.IsExistingMatchingCard(function(c) return c:IsOwner(p) and (c:GetOriginalCodeRule()==62966332) and c:IsFaceup() and not c:IsDisabled() end,p,LOCATION_SZONE,0,1,nil)) end)
 e:SetValue(600) Duel.RegisterEffect(e,0)
 end
end
