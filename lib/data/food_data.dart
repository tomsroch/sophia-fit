// Base de dados de alimentos comuns em Portugal
// Calorias por porção pré-definida — sem necessidade de pesar

class FoodPortion {
  final String label; // "1 prato médio", "1 fatia"
  final int calories;
  final double protein; // g
  final double carbs;   // g
  final double fat;     // g
  const FoodPortion(this.label, this.calories, this.protein, this.carbs, this.fat);
}

class Food {
  final String name;
  final String emoji;
  final String category;
  final List<FoodPortion> portions;
  const Food({required this.name, required this.emoji,
    required this.category, required this.portions});

  FoodPortion get defaultPortion => portions[0];
}

final _p = FoodPortion.new;

final foods = [
  // ── Proteínas ──────────────────────────────────────────────────────────────
  Food(name: 'Frango grelhado', emoji: '🍗', category: 'Proteína', portions: [
    _p('1 peito médio', 165, 31, 0, 3.6),
    _p('1 peito grande', 220, 41, 0, 4.8),
    _p('1/2 peito', 82, 15, 0, 1.8),
  ]),
  Food(name: 'Atum em lata', emoji: '🐟', category: 'Proteína', portions: [
    _p('1 lata (120g)', 130, 28, 0, 1),
    _p('1/2 lata', 65, 14, 0, 0.5),
  ]),
  Food(name: 'Ovo cozido', emoji: '🥚', category: 'Proteína', portions: [
    _p('1 ovo', 78, 6, 0.6, 5),
    _p('2 ovos', 156, 12, 1.2, 10),
    _p('3 ovos', 234, 18, 1.8, 15),
  ]),
  Food(name: 'Salmão grelhado', emoji: '🐠', category: 'Proteína', portions: [
    _p('1 posta média', 208, 28, 0, 10),
    _p('1 posta grande', 280, 38, 0, 14),
  ]),
  Food(name: 'Carne picada (magra)', emoji: '🥩', category: 'Proteína', portions: [
    _p('1 prato médio', 218, 26, 0, 12),
    _p('1 hambúrguer médio', 250, 21, 5, 15),
  ]),
  Food(name: 'Iogurte grego', emoji: '🥛', category: 'Proteína', portions: [
    _p('1 copo (200g)', 130, 12, 8, 5),
    _p('1 embalagem pequena (150g)', 98, 9, 6, 4),
  ]),
  Food(name: 'Queijo flamengo', emoji: '🧀', category: 'Proteína', portions: [
    _p('1 fatia', 70, 5, 0.5, 5.5),
    _p('2 fatias', 140, 10, 1, 11),
  ]),
  Food(name: 'Fiambre', emoji: '🥓', category: 'Proteína', portions: [
    _p('2 fatias', 60, 8, 1, 2),
    _p('4 fatias', 120, 16, 2, 4),
  ]),

  // ── Hidratos ───────────────────────────────────────────────────────────────
  Food(name: 'Arroz cozido', emoji: '🍚', category: 'Hidratos', portions: [
    _p('1 escumadeira (100g)', 130, 2.7, 28, 0.3),
    _p('1 prato pequeno', 195, 4, 42, 0.4),
    _p('1 prato médio', 260, 5.4, 56, 0.6),
  ]),
  Food(name: 'Massa cozida', emoji: '🍝', category: 'Hidratos', portions: [
    _p('1 prato pequeno', 180, 6, 36, 1),
    _p('1 prato médio', 260, 9, 52, 1.5),
    _p('1 prato grande', 360, 12, 72, 2),
  ]),
  Food(name: 'Batata cozida', emoji: '🥔', category: 'Hidratos', portions: [
    _p('1 batata média', 130, 3, 30, 0.1),
    _p('2 batatas médias', 260, 6, 60, 0.2),
  ]),
  Food(name: 'Pão de forma', emoji: '🍞', category: 'Hidratos', portions: [
    _p('1 fatia', 80, 3, 15, 1),
    _p('2 fatias', 160, 6, 30, 2),
  ]),
  Food(name: 'Pão de mistura', emoji: '🥖', category: 'Hidratos', portions: [
    _p('1 fatia', 95, 3, 18, 1.2),
    _p('1 pão (papo-seco)', 145, 5, 28, 1.5),
  ]),
  Food(name: 'Aveia', emoji: '🥣', category: 'Hidratos', portions: [
    _p('1 chávena cozida (250ml)', 150, 5, 27, 2.5),
    _p('4 colheres de sopa', 140, 5, 25, 2.5),
  ]),
  Food(name: 'Batata-doce assada', emoji: '🍠', category: 'Hidratos', portions: [
    _p('1 unidade média', 115, 2, 27, 0.1),
    _p('1 unidade grande', 170, 3, 40, 0.1),
  ]),

  // ── Vegetais ───────────────────────────────────────────────────────────────
  Food(name: 'Salada mista', emoji: '🥗', category: 'Vegetais', portions: [
    _p('1 prato', 35, 2, 6, 0.3),
    _p('1 taça grande', 50, 3, 9, 0.4),
  ]),
  Food(name: 'Brócolos cozidos', emoji: '🥦', category: 'Vegetais', portions: [
    _p('1 porção (150g)', 50, 4, 8, 0.5),
    _p('1 prato', 80, 6, 13, 0.8),
  ]),
  Food(name: 'Cenoura', emoji: '🥕', category: 'Vegetais', portions: [
    _p('1 cenoura média', 30, 0.7, 7, 0.1),
    _p('2 cenouras', 60, 1.4, 14, 0.2),
  ]),
  Food(name: 'Sopa de legumes', emoji: '🍲', category: 'Vegetais', portions: [
    _p('1 prato/tigela', 80, 3, 15, 1),
    _p('1 prato grande', 120, 4, 22, 1.5),
  ]),
  Food(name: 'Tomate', emoji: '🍅', category: 'Vegetais', portions: [
    _p('1 tomate médio', 22, 1, 5, 0.2),
    _p('2 tomates', 44, 2, 10, 0.4),
  ]),

  // ── Frutas ─────────────────────────────────────────────────────────────────
  Food(name: 'Banana', emoji: '🍌', category: 'Fruta', portions: [
    _p('1 banana pequena', 90, 1.1, 23, 0.3),
    _p('1 banana média', 110, 1.3, 28, 0.4),
    _p('1 banana grande', 135, 1.6, 35, 0.5),
  ]),
  Food(name: 'Maçã', emoji: '🍎', category: 'Fruta', portions: [
    _p('1 maçã pequena', 72, 0.4, 19, 0.2),
    _p('1 maçã média', 95, 0.5, 25, 0.3),
  ]),
  Food(name: 'Laranja', emoji: '🍊', category: 'Fruta', portions: [
    _p('1 laranja média', 62, 1.2, 15, 0.2),
  ]),
  Food(name: 'Morangos', emoji: '🍓', category: 'Fruta', portions: [
    _p('1 chávena (150g)', 48, 1, 12, 0.5),
    _p('punhado (100g)', 32, 0.7, 8, 0.3),
  ]),

  // ── Gorduras / outros ──────────────────────────────────────────────────────
  Food(name: 'Azeite', emoji: '🫒', category: 'Gorduras', portions: [
    _p('1 colher de sopa', 120, 0, 0, 14),
    _p('1 fio (1 colher de chá)', 40, 0, 0, 4.7),
  ]),
  Food(name: 'Manteiga de amendoim', emoji: '🥜', category: 'Gorduras', portions: [
    _p('1 colher de sopa', 95, 4, 3, 8),
    _p('2 colheres de sopa', 190, 8, 6, 16),
  ]),
  Food(name: 'Abacate', emoji: '🥑', category: 'Gorduras', portions: [
    _p('1/2 abacate', 120, 1.5, 6, 11),
    _p('1 abacate inteiro', 240, 3, 12, 22),
  ]),

  // ── Bebidas ────────────────────────────────────────────────────────────────
  Food(name: 'Leite meio-gordo', emoji: '🥛', category: 'Bebidas', portions: [
    _p('1 copo (250ml)', 120, 8, 12, 4.5),
    _p('1 chávena (200ml)', 96, 6.4, 9.6, 3.6),
  ]),
  Food(name: 'Sumo de laranja natural', emoji: '🍹', category: 'Bebidas', portions: [
    _p('1 copo (200ml)', 90, 1.4, 21, 0.5),
  ]),
  Food(name: 'Café com leite', emoji: '☕', category: 'Bebidas', portions: [
    _p('1 meia de leite', 55, 3, 5, 2),
    _p('1 galão', 90, 5, 9, 3.5),
  ]),

  // ── Snacks ─────────────────────────────────────────────────────────────────
  Food(name: 'Bolacha Maria', emoji: '🍪', category: 'Snacks', portions: [
    _p('2 bolachas', 70, 1, 12, 2),
    _p('4 bolachas', 140, 2, 24, 4),
  ]),
  Food(name: 'Chocolate negro (70%)', emoji: '🍫', category: 'Snacks', portions: [
    _p('2 quadrados', 90, 1.5, 8, 6),
    _p('4 quadrados', 180, 3, 16, 12),
  ]),
  Food(name: 'Frutos secos (mix)', emoji: '🌰', category: 'Snacks', portions: [
    _p('punhado (30g)', 170, 4, 6, 15),
    _p('2 punhados (60g)', 340, 8, 12, 30),
  ]),
];

const categories = ['Todos', 'Proteína', 'Hidratos', 'Vegetais', 'Fruta', 'Gorduras', 'Bebidas', 'Snacks'];

const mealNames = ['Pequeno-almoço', 'Lanche da manhã', 'Almoço', 'Lanche', 'Jantar', 'Ceia'];
const mealEmojis = ['🌅', '🍎', '☀️', '🍫', '🌙', '⭐'];