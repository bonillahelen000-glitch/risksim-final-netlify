exports.handler = async function(event) {
  if (event.httpMethod !== "POST") {
    return {
      statusCode: 405,
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ error: "Método no permitido. Usa POST." })
    };
  }

  try {
    const body = JSON.parse(event.body || "{}");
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
    } = body;

    if (!process.env.GEMINI_API_KEY) {
      return {
        statusCode: 500,
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ error: "Falta configurar GEMINI_API_KEY en Netlify." })
      };
    }

    const prompt = `
Actúa como asistente técnico de mantenimiento industrial para RiskSIM Lab.
Analiza el caso y responde en español con lenguaje claro para estudiantes.

Equipo: ${equipo}
Modo de fallo: ${modoFallo}
P(M): ${probabilidadFallo}
P(Pérdida/M): ${probabilidadPerdida}
Exposición: ${exposicion}
RI: ${indiceRiesgo}
Nivel: ${nivelRiesgo}
Confiabilidad: ${confiabilidad}
Probabilidad acumulada: ${probabilidadAcumulada}

Entrega:
1. Interpretación del resultado.
2. Acción preventiva recomendada.
3. Señal de alerta si la exposición aumenta.
4. Recomendación final de mantenimiento.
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
        generationConfig: { temperature: 0.35, maxOutputTokens: 450 }
      })
    });

    const data = await respuesta.json();

    if (!respuesta.ok) {
      return {
        statusCode: respuesta.status,
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          error: "Gemini devolvió un error.",
          detalle: data?.error?.message || data
        })
      };
    }

    const texto = data?.candidates?.[0]?.content?.parts?.map(p => p.text || "").join("\n").trim();

    return {
      statusCode: 200,
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ recomendacion: texto || "No se pudo generar la recomendación con Gemini IA." })
    };
  } catch (error) {
    return {
      statusCode: 500,
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ error: "Error al conectar con Gemini IA.", detalle: error.message })
    };
  }
};
