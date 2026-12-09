extends RefCounted
static func key(data: Dictionary) -> String:
	var goal: String="centinel"
	if data.closure.status=="epilogue": goal="epilogue"
	elif data.closure.status=="decision": goal="decision"
	elif "MARA" in data.bosses: goal="horizon"
	elif data.missions.get("DESCARGA_PROBADA",false): goal="mara"
	elif "H3_ANCHOR" in data.items:
		if not data.missions.get("S12_PORT_OPEN",false): goal="port"
		elif not data.missions.get("N0_ORIGEN",false): goal="origin"
		else: goal="trial"
	elif "H1_RUPTURE" in data.items: goal="anchor"
	return goal

static func short(data: Dictionary, guidance: Dictionary) -> String:
	return guidance.get(key(data),"")

static func compact(data: Dictionary) -> String:
	var labels: Dictionary={"centinel":"S04 · Centinela","anchor":"S09 · Ancla","port":"S12 · Puerto","origin":"S13 · Archivo","trial":"S13 · Ensayo","mara":"S14 · Mara","horizon":"S17 · Núcleo","decision":"S18 · Decisión","epilogue":"Final visto"}
	return "→ "+str(labels[key(data)])

static func text(data: Dictionary) -> String:
	if data.closure.status=="epilogue": return "Final contemplado. Continuar restaura la antesala S16 para preparar otra decisión."
	if data.closure.status=="decision": return "Las defensas están desactivadas. Decide en el cierre S18 o regresa para preparar los encargos."
	if "MARA" in data.bosses: return "Llega a S16, descansa y continúa hacia Horizonte en S17. Puedes regresar por los atajos para preparar Transformación."
	if data.missions.get("DESCARGA_PROBADA",false): return "El ensayo de descarga está completo. Continúa hacia Mara en S14."
	if "H3_ANCHOR" in data.items: return "Abre el puerto de S12 con Ancla y explora el laboratorio S13: lee el archivo N-0 y prueba la descarga alimentada."
	if "H1_RUPTURE" in data.items: return "Cruza la Compuerta S06 y explora el Barrio hasta el Regulador S09 para obtener Ancla."
	return "Avanza desde el Refugio por el Canal y el Taller. Derrota al Centinela en S04 para obtener Ruptura. Los terminales alimentados permiten activar Ecos sin gastar Resonancia."
