extends RefCounted
## Resúmenes del menú; las reglas y las descripciones completas siguen en el catálogo jugable.
const CLASES:={
	"Guerrero":"Domina el combate cuerpo a cuerpo. Sus armas y posturas definen cómo combina presión ofensiva y defensa.",
	"Clérigo":"Combina protección y poder sagrado. Puede resistir la presión enemiga o administrar cargas para sostener su magia.",
	"Pícaro":"Se apoya en la agilidad y las oportunidades. Controla el ritmo del duelo o sorprende al rival con ataques y efectos persistentes.",
	"Explorador":"Especialista en la caza y el conocimiento de la fauna. Elige entre combatir junto a una bestia o mantener la distancia con el arco."
}
const SUBCLASES:={
	"especialista":"Lanza o tridente. Alterna empujes perforantes, defensa reactiva y posturas. Comienza con una lanza de guerra.",
	"barbaro":"Mandoble o hacha de guerra. Cortes contundentes, interrupciones y posturas para dominar el cuerpo a cuerpo. Comienza con un mandoble.",
	"muro":"Maza y escudo grande. Resiste mientras prepara Represalia para devolver el daño acumulado.",
	"asedio":"Vara y escudo. Su aura se activa al entrar en combate. Conserva sus cargas o gástalas en magia, barreras y curación.",
	"duelista":"Espada corta y daga. Estudia al rival mediante Lecturas y alterna Guardias, Parry y Contrarréplica.",
	"asesino":"Dos dagas. Camuflaje y artimañas abren oportunidades para aplicar Veneno, Sangrado y Ceguera.",
	"domador":"Látigo y apoyo del Whiskerwolf. Rastreo marca al rival; las cacerías especiales desbloquean nuevas respuestas y órdenes del compañero.",
	"cazador":"Arco y precisión. Disparo de Acecho prepara En la mira para la siguiente flecha. Las cacerías especiales amplían sus recursos de combate."
}
