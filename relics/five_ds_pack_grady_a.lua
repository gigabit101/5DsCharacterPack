-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1103
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)

 local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_UPDATE_ATTACK) e:SetTargetRange(LOCATION_MZONE,0)
 e:SetTarget(function(e,c) local p=e:GetHandlerPlayer() return c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and (c:GetOriginalCodeRule()==94515289) and (D.IsExistingMatchingCard(function(c) return c:IsOwner(p) and (c:GetOriginalCodeRule()==97021916 or c:GetOriginalCodeRule()==59575539)  end,p,LOCATION_GRAVE,0,1,nil)) end)
 e:SetValue(500) Duel.RegisterEffect(e,0)
 end
end
