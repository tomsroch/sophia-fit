// IDs de vídeos YouTube para cada exercício
// Vídeos selecionados: tutoriais curtos, sem som obrigatório, demonstração clara

const Map<String, String> exerciseVideoIds = {
  // Agachamentos
  'Agachamento com apoio (cadeira)': 'U3HlEF_whyU',
  'Agachamento livre (sem apoio)': 'aclHkVaku9U',
  'Agachamento sumo com haltere': 'Fk9PVcBbJPY',
  'Agachamento goblet (haltere)': 'MxsFDhcyFyE',
  'Agachamento sem peso (ritmo lento)': 'aclHkVaku9U',

  // Glúteos / pélvicos
  'Elevacao pelvica — gluteo bridge': 'OUgsJ8-Vi0E',
  'Elevacao pelvica com haltere no colo': 'OUgsJ8-Vi0E',
  'Elevacao pelvica unipodal': 'OUgsJ8-Vi0E',
  'Clamshell — abertura lateral': 'JpE7e1ODFGI',
  'Clamshell com resistencia leve': 'JpE7e1ODFGI',

  // Flexões / peito
  'Flexao de bracos inclinada': 'cfns6OEKNsQ',
  'Flexao de bracos no chao (joelhos)': 'cfns6OEKNsQ',
  'Flexao de bracos (pes ou joelhos)': 'cfns6OEKNsQ',
  'Fly de peito com halteres (deitada)': '4iHSRFUeH9Q',
  'Superset: Remada + Fly de peito': '4iHSRFUeH9Q',

  // Remadas / costas
  'Remada com halteres (inclinada)': 'roCP6wCXPqo',
  'Remada inclinada com halteres (bilateral)': 'roCP6wCXPqo',
  'Remada unilateral com haltere': 'pYcpY20QaE8',
  'Superset: Remada + Fly de peito ': 'roCP6wCXPqo',

  // Ombros
  'Press de ombros com halteres (sentada)': 'qEwKCR5JCog',
  'Press de ombros em pe': 'qEwKCR5JCog',
  'Elevacao lateral de halteres': '3VcKaXpzqRo',
  'Superset: Curl biceps + Press ombros': 'qEwKCR5JCog',

  // Braços
  'Curl de biceps com halteres': 'ykJmrZ5v0Oo',
  'Extensao de triceps (haltere sobre a cabeca)': 'nRiJVZDpdL0',
  'Extensao de triceps (haltere)': 'nRiJVZDpdL0',

  // Core / abdominais
  'Prancha modificada (joelhos)': 'pSHjTRCQxIw',
  'Prancha lateral (joelhos)': 'pSHjTRCQxIw',
  'Prancha dinamica — shoulder taps': '_l3ySVKYVJ8',
  'Plank com extensao de braco alternada': '_l3ySVKYVJ8',
  'Abdominal crunch basico': 'Xyd_fa5zoEU',
  'Russian twist (pes no chao)': 'wkD8rjkodUI',
  'Dead bug': 'g_BYB0R-4Ws',
  'Superman — extensao dorsal': 'z6PJMT2y8GQ',
  'Abdominal reverse crunch': 'HiqV0SvenP4',

  // Cardio / mobilidade
  'Bird-dog (quadrupedia)': 'wiFNA3sqjCA',
  'Step lateral (degrau baixo)': 'buROgnEsA4g',
  'Jumping jacks modificados (sem salto)': 'iSSAk4XCsRA',
  'Avanco estatico (lunge)': '3XDriUn0udo',
  'Avanco com halteres (alternado)': '3XDriUn0udo',
  'Extensao de perna sentada (amplitude parcial)': 'YyvSfVjQeL0',
  'Elevacao de panturrilha (sentada)': 'gwLzBIzon6E',
};

String? videoIdFor(String exerciseName) {
  // Exact match first
  if (exerciseVideoIds.containsKey(exerciseName)) {
    return exerciseVideoIds[exerciseName];
  }
  // Partial match
  final lower = exerciseName.toLowerCase();
  for (final entry in exerciseVideoIds.entries) {
    if (lower.contains(entry.key.toLowerCase().split(' ').first)) {
      return entry.value;
    }
  }
  return null;
}
