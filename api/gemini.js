export default async function handler(req, res) {
  if (req.method !== "POST") {
    return res.status(405).json({ error: "Método no permitido. Usa POST." });
  }

  try {
    const {
      equipo = "No especificado",
      modoFallo = "No especificado",
      probabilidadFallo = "0",
      probabilidadPerdida = "0",
      exposicion = "1",
      indiceRiesgo = "No calculado",
      nivelRiesgo = "No clasificado",
      confiabilidad = "No estimada",
      probabilidadAcumulada = "No estimada"
    } = req.body || {};

    if (!process.env.GEMINI_API_KEY) {
      return res.status(500).json({
        error: "Falta configurar GEMINI_API_KEY en Vercel Environment Variables."
      });
    }

    const prompt = `
Actúa como asistente técnico de mantenimiento industrial para RiskSIM Lab.
Analiza este caso y responde en español, con lenguaje claro para estudiantes.

Equipo: ${equipo}
Modo de fallo: ${modoFallo}
Probabilidad del modo de fallo P(M): ${probabilidadFallo}
Probabilidad de pérdida dado el fallo P(Pérdida/M): ${probabilidadPerdida}
Exposición: ${exposicion}
Índice de riesgo RI: ${indiceRiesgo}
Nivel de riesgo: ${nivelRiesgo}
Confiabilidad estimada: ${confiabilidad}
Probabilidad acumulada estimada: ${probabilidadAcumulada}

Entrega una respuesta breve con:
1. Interpretación del resultado.
2. Acción preventiva recomendada.
3. Señal de alerta si la exposición aumenta.
4. Una recomendación final de mantenimiento.
No uses tablas. Sé concreto.
`;

    const model = process.env.GEMINI_MODEL || "gemini-2.0-flash";
    const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`;

    const respuesta = await fetch(endpoint, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "x-goog-api-key": process.env.GEMINI_API_KEY
      },
      body: JSON.stringify({
        contents: [{ parts: [{ text: prompt }] }],
        generationConfig: {
          temperature: 0.35,
          maxOutputTokens: 450
        }
      })
    });

    const data = await respuesta.json();

    if (!respuesta.ok) {
      return res.status(respuesta.status).json({
        error: "Gemini devolvió un error.",
        detalle: data?.error?.message || data
      });
    }

    const texto = data?.candidates?.[0]?.content?.parts?.map(p => p.text || "").join("\n").trim();

    return res.status(200).json({
      recomendacion: texto || "No se pudo generar la recomendación con Gemini IA."
    });
  } catch (error) {
    return res.status(500).json({
      error: "Error al conectar con Gemini IA.",
      detalle: error.message
    });
  }
}
