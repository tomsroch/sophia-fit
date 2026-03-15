class Exercise {
  final String name, sets, repsOrTime, rest, notes;
  const Exercise(this.name, this.sets, this.repsOrTime, this.rest, this.notes);
}

class WarmupExercise {
  final String name, duration, notes;
  const WarmupExercise(this.name, this.duration, this.notes);
}

class CooldownExercise {
  final String name, duration, notes;
  const CooldownExercise(this.name, this.duration, this.notes);
}

class Session {
  final String title, subtitle, emoji;
  final List<WarmupExercise> warmup;
  final List<Exercise> exercises;
  final List<CooldownExercise> cooldown;
  const Session({required this.title, required this.subtitle, required this.emoji,
    required this.warmup, required this.exercises, required this.cooldown});
}

class Phase {
  final int number;
  final String title, months, objective;
  final List<Session> sessions;
  const Phase({required this.number, required this.title, required this.months,
    required this.objective, required this.sessions});
}

class TipItem {
  final String title, body, emoji;
  const TipItem(this.title, this.body, this.emoji);
}

const _warmupGeneral = [
  WarmupExercise('Marcha no lugar', '2 min', 'Bracos a balancar, joelhos suaves'),
  WarmupExercise('Rotacoes de ombros e pescoco', '30 seg cada', 'Movimentos lentos e controlados'),
  WarmupExercise('Agachamento sem peso — 1/2 amplitude', '10 reps', 'Preparar joelhos gradualmente'),
  WarmupExercise('Hip circles — rotacao de ancas', '10 cada lado', 'Manter pes no chao'),
];

const _cooldownGeneral = [
  CooldownExercise('Alongamento isquiotibiais (sentada)', '30 seg cada perna', 'Sem forcar o joelho'),
  CooldownExercise('Alongamento quadriceps (de pe, apoio)', '30 seg cada perna', 'Segurar numa parede se necessario'),
  CooldownExercise('Stretch gluteos — figura 4', '30 seg cada lado', 'Deitada ou sentada'),
  CooldownExercise('Respiracao profunda', '1 min', 'Inspirar 4s, expirar 6s'),
];

const _cooldownCardio = [
  CooldownExercise('Caminhada lenta', '3 min', 'Recuperacao ativa'),
  CooldownExercise('Stretch panturrilha (parede)', '30 seg cada perna', 'Joelho ligeiramente dobrado'),
  CooldownExercise('Stretch quadriceps', '30 seg cada perna', 'Apoio numa parede'),
  CooldownExercise('Respiracao diafragmatica', '2 min', 'Deitada, maos na barriga'),
];

final phases = [
  const Phase(number: 1, title: 'Adaptacao e Base', months: 'Meses 1 e 2',
    objective: 'Aprender a tecnica, fortalecer as articulacoes e criar o habito. Pesos leves, foco na forma.',
    sessions: [
      Session(title: 'Forca Corpo Inteiro', subtitle: 'Baixo Impacto', emoji: '💪',
        warmup: _warmupGeneral,
        exercises: [
          Exercise('Agachamento com apoio (cadeira)', '3', '10–12 reps', '60 seg', 'Descer devagar, joelhos nao passam os pes'),
          Exercise('Flexao de bracos inclinada', '3', '8–10 reps', '60 seg', 'Corpo reto, cotovelos a 45 graus'),
          Exercise('Elevacao pelvica — gluteo bridge', '3', '12–15 reps', '45 seg', 'Apertar gluteos no topo, sem arquear lombar'),
          Exercise('Remada com halteres (inclinada)', '3', '10–12 reps', '60 seg', 'Costas neutras, puxar cotovelos para tras'),
          Exercise('Prancha modificada (joelhos)', '3', '20–30 seg', '45 seg', 'Linha reta da cabeca ao joelho'),
          Exercise('Elevacao de panturrilha (sentada)', '3', '15 reps', '45 seg', 'Sem pressao no joelho, ritmo lento'),
        ],
        cooldown: _cooldownGeneral),
      Session(title: 'Cardio Suave', subtitle: 'e Mobilidade', emoji: '🚶',
        warmup: [WarmupExercise('Caminhada lenta no lugar', '3 min', 'Ritmo muito suave')],
        exercises: [
          Exercise('Caminhada (exterior ou passadeira)', '1', '20–25 min', '—', 'Ritmo confortavel, terreno plano'),
          Exercise('Bird-dog (quadrupedia)', '2', '8 cada lado', '45 seg', 'Coluna neutra, sem rodar ancas'),
          Exercise('Dead bug', '2', '6 cada lado', '45 seg', 'Lombar sempre no chao'),
          Exercise('Clamshell — abertura lateral', '2', '12 cada lado', '45 seg', 'Banda elastica opcional'),
        ],
        cooldown: _cooldownCardio),
      Session(title: 'Forca Parte Superior', subtitle: 'e Core', emoji: '🏋️',
        warmup: _warmupGeneral,
        exercises: [
          Exercise('Press de ombros com halteres (sentada)', '3', '10–12 reps', '60 seg', 'Costas apoiadas, nao arquear'),
          Exercise('Curl de biceps com halteres', '3', '10–12 reps', '60 seg', 'Cotovelos junto ao corpo'),
          Exercise('Extensao de triceps (haltere sobre a cabeca)', '3', '10–12 reps', '60 seg', 'Manter cotovelos fixos'),
          Exercise('Superman — extensao dorsal', '3', '10–12 reps', '45 seg', 'Levantar devagar, 2 seg no topo'),
          Exercise('Abdominal crunch basico', '3', '12–15 reps', '45 seg', 'Pescoco neutro'),
          Exercise('Elevacao lateral de halteres', '3', '10–12 reps', '60 seg', 'Halteres leves, cotovelos dobrados'),
        ],
        cooldown: _cooldownGeneral),
    ]),
  const Phase(number: 2, title: 'Progressao', months: 'Meses 3 e 4',
    objective: 'Aumentar o desafio progressivamente — mais peso, mais volume, exercicios mais exigentes.',
    sessions: [
      Session(title: 'Forca Inferior', subtitle: 'e Core — Progressao', emoji: '🦵',
        warmup: _warmupGeneral,
        exercises: [
          Exercise('Agachamento livre (sem apoio)', '3', '12–15 reps', '60 seg', 'Controlo excentrico — 3s a descer'),
          Exercise('Avanco estatico (lunge)', '3', '8–10 cada perna', '60 seg', 'Joelho da frente alinhado com 2. dedo do pe'),
          Exercise('Elevacao pelvica com haltere no colo', '3', '15 reps', '45 seg', 'Peso ligeiro a medio'),
          Exercise('Agachamento sumo com haltere', '3', '12 reps', '60 seg', 'Pes a 45 graus'),
          Exercise('Prancha lateral (joelhos)', '3', '25 seg cada lado', '45 seg', 'Anca no ar, linha reta'),
          Exercise('Extensao de perna sentada (amplitude parcial)', '3', '12–15 reps', '45 seg', 'Parar se doer o joelho'),
        ],
        cooldown: _cooldownGeneral),
      Session(title: 'Cardio Moderado', subtitle: '', emoji: '🚴',
        warmup: [WarmupExercise('Caminhada 3 min', '—', 'Aquecimento suave')],
        exercises: [
          Exercise('Caminhada rapida ou Bicicleta estatica', '1', '25–30 min', '—', 'Ritmo onde ainda consegues falar'),
          Exercise('Jumping jacks modificados (sem salto)', '3', '30 seg', '30 seg', 'Passo lateral em vez de salto'),
          Exercise('Step lateral (degrau baixo)', '2', '12 cada lado', '45 seg', 'Subir e descer de forma controlada'),
          Exercise('Clamshell com resistencia leve', '2', '15 cada lado', '45 seg', 'Focar na ativacao dos gluteos medios'),
        ],
        cooldown: _cooldownCardio),
      Session(title: 'Forca Superior', subtitle: 'Completa', emoji: '💪',
        warmup: _warmupGeneral,
        exercises: [
          Exercise('Flexao de bracos no chao (joelhos)', '3', '10–12 reps', '60 seg', 'Progredir para pes se conseguir'),
          Exercise('Remada inclinada com halteres (bilateral)', '3', '12 reps', '60 seg', 'Comprimir omoplatas no topo'),
          Exercise('Press de ombros em pe', '3', '10–12 reps', '60 seg', 'Core ativado, nao arquear lombar'),
          Exercise('Fly de peito com halteres (deitada)', '3', '12 reps', '60 seg', 'Arco ligeiro nos cotovelos'),
          Exercise('Russian twist (pes no chao)', '3', '15 rotacoes', '45 seg', 'Peso leve, foco na rotacao'),
          Exercise('Extensao de triceps (haltere)', '3', '12 reps', '60 seg', 'Manter cotovelos fixos'),
        ],
        cooldown: _cooldownGeneral),
    ]),
  const Phase(number: 3, title: 'Consolidacao', months: 'Mes 5',
    objective: 'Consolidar os ganhos, introduzir supersets e circuitos para maximizar a queima de gordura.',
    sessions: [
      Session(title: 'Forca Total Corpo', subtitle: 'Circuito', emoji: '🔥',
        warmup: _warmupGeneral,
        exercises: [
          Exercise('Agachamento goblet (haltere)', '4', '12 reps', '60 seg', 'Peito erguido, profundidade confortavel'),
          Exercise('Flexao de bracos (pes ou joelhos)', '4', '10–12 reps', '60 seg', 'Escolher variante desafiante'),
          Exercise('Avanco com halteres (alternado)', '3', '10 cada perna', '60 seg', 'Passada controlada'),
          Exercise('Remada unilateral com haltere', '3', '12 cada lado', '60 seg', 'Apoiar na mesa ou joelho'),
          Exercise('Elevacao pelvica unipodal', '3', '10 cada perna', '45 seg', 'Progressao do gluteo bridge'),
          Exercise('Prancha dinamica — shoulder taps', '3', '20 toques', '45 seg', 'Ancas estabilizadas'),
        ],
        cooldown: _cooldownGeneral),
      Session(title: 'Cardio + Forca Leve', subtitle: 'HIIT Suave', emoji: '⚡',
        warmup: [WarmupExercise('Caminhada 3 min', '—', 'Ritmo crescente')],
        exercises: [
          Exercise('Caminhada rapida ou Bicicleta', '1', '15 min', '—', 'Base do cardio'),
          Exercise('Circuito: step + clamshell + gluteo bridge', '3 rondas', '30 seg cada', '30 seg', 'Sem parar entre exercicios'),
          Exercise('Agachamento sem peso (ritmo lento)', '2', '15 reps', '45 seg', '4 seg a descer'),
          Exercise('Dead bug', '2', '8 cada lado', '45 seg', 'Lombar no chao durante todo o exercicio'),
        ],
        cooldown: _cooldownCardio),
      Session(title: 'Forca Superior', subtitle: 'e Abdominais', emoji: '🏋️',
        warmup: _warmupGeneral,
        exercises: [
          Exercise('Superset: Curl biceps + Press ombros', '3', '12 + 10 reps', '75 seg', 'Executar seguidos, descansar depois'),
          Exercise('Superset: Remada + Fly de peito', '3', '12 + 12 reps', '75 seg', 'Halteres adequados a cada exercicio'),
          Exercise('Flexao de bracos inclinada (mais dificil)', '3', '10 reps', '60 seg', 'Pes elevados num degrau'),
          Exercise('Plank com extensao de braco alternada', '3', '10 cada lado', '45 seg', 'Core muito ativado'),
          Exercise('Abdominal reverse crunch', '3', '12–15 reps', '45 seg', 'Levantar ancas com controlo'),
        ],
        cooldown: _cooldownGeneral),
    ]),
];

final progressionTips = [
  const TipItem('Regra dos 2+2', 'Quando conseguires fazer 2 series a mais das reps indicadas, durante 2 treinos consecutivos, aumenta o peso em 0.5–1 kg.', '📈'),
  const TipItem('Peso', 'Aumentar 0.5–1 kg de cada vez. Nunca sacrifiques a tecnica por mais carga.', '🏋️'),
  const TipItem('Repeticoes', 'Aumentar 1–2 reps por serie, mantendo o controlo em todas.', '🔢'),
  const TipItem('Series', 'Adicionar 1 serie depois de 3 semanas estaveis. Maximo +1 serie por exercicio.', '➕'),
  const TipItem('Cardio', 'Aumentar 5 minutos por semana, mantendo dentro da zona confortavel.', '🚶'),
];

final kneeCareTips = [
  const TipItem('Dor aguda = parar', 'Se sentires dor aguda no joelho durante qualquer exercicio, para imediatamente.', '🛑'),
  const TipItem('Escala de dor', 'Dor ligeira (1–3 em 10) e toleravel. Dor que persiste apos o treino — reduz a carga.', '⚖️'),
  const TipItem('Aquecimento obrigatorio', 'Articulacoes frias lesionam-se muito mais facilmente. Nunca saltes o aquecimento.', '🔥'),
  const TipItem('Gluteos sao teus aliados', 'Elevacao pelvica e clamshell fortalecem sem pressionar o joelho. Prioriza-os.', '💚'),
  const TipItem('Considera fisioterapia', 'Uma avaliacao especifica do teu joelho pode acelerar muito a recuperacao.', '🏥'),
];

final lifestyleTips = [
  const TipItem('Nutricao', 'Foca-te em comer mais proteina (frango, ovos, iogurte grego, leguminosas) e menos ultraprocessados.', '🍗'),
  const TipItem('Hidratacao', '1.5–2 litros de agua por dia, especialmente nos dias de treino.', '💧'),
  const TipItem('Sono', '8–9 horas por noite — e durante o sono que o musculo cresce e a gordura e metabolizada.', '😴'),
  const TipItem('Dias de descanso', 'Nos dias de folga, uma caminhada de 20–30 min e suficiente.', '🌿'),
  const TipItem('Registo de progresso', 'Fotografa-te mensalmente nas mesmas condicoes — a balanca nao conta tudo.', '📸'),
  const TipItem('Fala com o Tomas', 'Se tens duvidas em alguma coisa, ou nao te sentires bem, fala com o Tomas (ele ama-te)!', '💬'),
];
