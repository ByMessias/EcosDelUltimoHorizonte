extends RefCounted
const FLAGS := ["ORUN_LISTO","LYRA_LISTA","VEYA_LISTA","DESCARGA_PROBADA"]
const NAMES := ["Orun: registro S05 entregado en S01; aislamiento preparado.",
	"Lyra: puente S10 reparado e informado en S01; trazado preparado.",
	"Veya: testimonio S11 entregado en S07; relato grabado y consentimiento.",
	"Nero: ensayo de descarga alimentada completado en S13."]

static func available(data: Dictionary) -> Array[String]:
	var result: Array[String] = ["ARCHIVO","OLVIDO"]
	for flag in FLAGS:
		if not data.missions.get(flag,false): return result
	result.append("TRANSFORMACION")
	return result

static func journal(data: Dictionary) -> String:
	var lines: Array[String] = []
	for i in range(FLAGS.size()):
		lines.append(("LISTO · " if data.missions.get(FLAGS[i],false) else "FALTA · ")+NAMES[i])
	return "Preparación de Transformación\n\n"+"\n\n".join(lines)+"\n\nArchivo y Olvido siempre están disponibles tras desactivar las defensas."
