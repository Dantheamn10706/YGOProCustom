--Pendulum from Extra Deck (Rule)
--Lifts the MR2020 zone restriction on ED Pendulum Summons by adding all
--Main Monster Zones to the linked-zone pool, while keeping Link Monsters
--restricted to Extra Monster Zones and zones actually pointed to by Link Arrows.
local s,id=GetID()
function s.initial_effect(c)
	aux.EnableExtraRules(c,s,s.init)
end
function s.init(c)
	for p=0,1 do
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_BECOME_LINKED_ZONE)
		e1:SetValue(0xffffff)
		Duel.RegisterEffect(e1,p)
	end
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_FORCE_MZONE)
	e2:SetTargetRange(LOCATION_EXTRA,LOCATION_EXTRA)
	e2:SetTarget(function(e,tc) return tc:IsType(TYPE_LINK) end)
	e2:SetValue(function(e,tc,fp,rp,r)
		local z=0x60
		for oc in aux.Next(Duel.GetFieldGroup(0,LOCATION_ONFIELD,LOCATION_ONFIELD)) do
			z=z|(oc:GetLinkedZone(fp)&0x7f)
		end
		return (z<<16)|z
	end)
	Duel.RegisterEffect(e2,0)
end
